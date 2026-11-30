extends Node
## Troy and Allie: vitals, meals, blackouts, death, and which kid the player controls.
##
## Vitals run 0-100 and tick once per in-game hour. All tuning numbers are the
## constants below, so balancing never means digging through logic.

const VITALS: Array[String] = ["health", "oxygen", "warmth", "satiety", "hydration", "energy", "morale"]

# --- Hourly rates ---
const SATIETY_DRAIN := 1.5
const HYDRATION_DRAIN := 2.5
const ENERGY_DRAIN_AWAKE := 5.0
const ENERGY_GAIN_RESTING := 11.0
const OXYGEN_DRAIN_NO_LIFE_SUPPORT := 8.0
const WARMTH_DRAIN_NO_LIFE_SUPPORT := 4.0
const LIFE_SUPPORT_RECOVERY := 20.0
const HEALTH_REGEN := 0.5
const HEALTH_REGEN_RESTING := 1.0
## Health lost per hour while a vital sits at zero.
const EMPTY_VITAL_DAMAGE := {"oxygen": 15.0, "warmth": 1.5, "satiety": 0.5, "hydration": 2.0}
## Health only regenerates while every need is above this.
const NEEDS_MET_THRESHOLD := 30.0

# --- Meals (eaten automatically if supplies allow) ---
const MEAL_HOURS: Array[int] = [7, 19]
const FOOD_PER_MEAL := 1
const WATER_PER_MEAL := 1
const MEAL_SATIETY := 30.0
const MEAL_HYDRATION := 50.0


func _ready() -> void:
	EventBus.hour_passed.connect(_on_hour_passed)


# --- Queries ---

func get_character(id: String) -> Dictionary:
	return GameState.characters[id]


func get_vital(id: String, vital: String) -> float:
	return get_character(id)["vitals"][vital]


func is_alive(id: String) -> bool:
	return get_character(id)["alive"]


func is_conscious(id: String) -> bool:
	return get_character(id)["conscious"]


## Alive and awake: able to be controlled and to do things.
func can_act(id: String) -> bool:
	return is_alive(id) and is_conscious(id)


func other(id: String) -> String:
	return "allie" if id == "troy" else "troy"


func active() -> String:
	return GameState.active_character


# --- Changes ---

func set_vital(id: String, vital: String, value: float) -> void:
	var vitals: Dictionary = get_character(id)["vitals"]
	var clamped := clampf(value, 0.0, 100.0)
	if is_equal_approx(vitals[vital], clamped):
		return
	vitals[vital] = clamped
	EventBus.vital_changed.emit(id, vital, clamped)


func change_vital(id: String, vital: String, delta: float) -> void:
	set_vital(id, vital, get_vital(id, vital) + delta)


func switch_character() -> bool:
	return set_active(other(active()))


func set_active(id: String) -> bool:
	if not can_act(id):
		return false
	if id != GameState.active_character:
		GameState.active_character = id
		EventBus.active_character_changed.emit(id)
	return true


## Knock a kid out. They wake at WAKE_HOUR on the day `days` from now.
func blackout(id: String, days: int, reason: String) -> void:
	if not is_alive(id):
		return
	var c := get_character(id)
	c["conscious"] = false
	c["blackout_until_day"] = maxi(c["blackout_until_day"], GameState.day + days)
	c["blackout_reason"] = reason
	EventBus.character_blacked_out.emit(id, days, reason)
	GameState.add_journal("%s blacked out: %s." % [id.capitalize(), reason])
	_after_crew_change(id)


func wake(id: String) -> void:
	if not is_alive(id) or is_conscious(id):
		return
	var c := get_character(id)
	c["conscious"] = true
	c["blackout_reason"] = ""
	EventBus.character_woke.emit(id)
	GameState.add_journal("%s woke up." % id.capitalize())
	if not can_act(active()):
		set_active(id)


func kill(id: String, cause: String) -> void:
	if not is_alive(id):
		return
	var c := get_character(id)
	c["alive"] = false
	c["conscious"] = false
	set_vital(id, "health", 0.0)
	EventBus.character_died.emit(id, cause)
	GameState.add_journal("%s died: %s." % [id.capitalize(), cause])
	if not is_alive(other(id)):
		Clock.stop()
		EventBus.game_over.emit("Troy and Allie are dead.")
		return
	_after_crew_change(id)


func _after_crew_change(id: String) -> void:
	if active() == id and can_act(other(id)):
		set_active(other(id))
	elif not can_act(other(id)):
		EventBus.all_crew_down.emit()
		# Deferred so we never jump time while another system is mid-update.
		_skip_until_someone_wakes.call_deferred()


func _skip_until_someone_wakes() -> void:
	var earliest := -1
	for id in GameState.CHARACTER_IDS:
		if is_alive(id) and not is_conscious(id):
			var wake_day: int = get_character(id)["blackout_until_day"]
			if earliest == -1 or wake_day < earliest:
				earliest = wake_day
	if earliest != -1:
		Clock.advance_to(earliest, Clock.WAKE_HOUR)


# --- Hourly simulation ---

func _on_hour_passed(_day: int, hour: int) -> void:
	if hour == Clock.WAKE_HOUR:
		_wake_due()
	if hour in MEAL_HOURS:
		_serve_meals()
	for id in GameState.CHARACTER_IDS:
		if is_alive(id):
			_tick_vitals(id)


func _wake_due() -> void:
	for id in GameState.CHARACTER_IDS:
		if is_alive(id) and not is_conscious(id) and GameState.day >= get_character(id)["blackout_until_day"]:
			wake(id)


func _serve_meals() -> void:
	for id in GameState.CHARACTER_IDS:
		if not is_alive(id):
			continue
		# An unconscious kid only eats if the other one is awake to feed them.
		if not (is_conscious(id) or can_act(other(id))):
			continue
		if Supplies.spend({"food": FOOD_PER_MEAL}):
			change_vital(id, "satiety", MEAL_SATIETY)
		if Supplies.spend({"water": WATER_PER_MEAL}):
			change_vital(id, "hydration", MEAL_HYDRATION)


func _tick_vitals(id: String) -> void:
	var resting := Clock.is_sleeping or not is_conscious(id)
	change_vital(id, "satiety", -SATIETY_DRAIN)
	change_vital(id, "hydration", -HYDRATION_DRAIN)
	change_vital(id, "energy", ENERGY_GAIN_RESTING if resting else -ENERGY_DRAIN_AWAKE)

	if PowerGrid.is_powered("life_support"):
		change_vital(id, "oxygen", LIFE_SUPPORT_RECOVERY)
		change_vital(id, "warmth", LIFE_SUPPORT_RECOVERY)
	else:
		change_vital(id, "oxygen", -OXYGEN_DRAIN_NO_LIFE_SUPPORT)
		change_vital(id, "warmth", -WARMTH_DRAIN_NO_LIFE_SUPPORT)

	var damage := 0.0
	for vital in EMPTY_VITAL_DAMAGE:
		if get_vital(id, vital) <= 0.0:
			damage += EMPTY_VITAL_DAMAGE[vital]
	if damage > 0.0:
		change_vital(id, "health", -damage)
	elif _needs_met(id):
		change_vital(id, "health", HEALTH_REGEN_RESTING if resting else HEALTH_REGEN)

	if get_vital(id, "health") <= 0.0:
		kill(id, _cause_of_death(id))


func _needs_met(id: String) -> bool:
	for vital in EMPTY_VITAL_DAMAGE:
		if get_vital(id, vital) < NEEDS_MET_THRESHOLD:
			return false
	return true


func _cause_of_death(id: String) -> String:
	if get_vital(id, "oxygen") <= 0.0:
		return "suffocated"
	if get_vital(id, "hydration") <= 0.0:
		return "dehydration"
	if get_vital(id, "warmth") <= 0.0:
		return "hypothermia"
	if get_vital(id, "satiety") <= 0.0:
		return "starvation"
	return "injuries"
