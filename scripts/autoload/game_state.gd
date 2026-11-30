extends Node
## The single source of truth for everything that gets saved.
##
## Systems (Clock, PowerGrid, Crew...) hold the LOGIC and read/write data here.
## GameState holds only DATA. If a value isn't stored in here, it won't survive
## a save and load.

# --- Starting values (tune here) ---
const STARTING_STAR_DAYS := 730
const START_MINUTE := 6 * 60
const CHARACTER_IDS: Array[String] = ["troy", "allie"]
const STARTING_POWER_CAPACITY := 6
const STARTING_POWER_RESERVE := 40.0
const POWER_RESERVE_MAX := 100.0
const STARTING_SUPPLIES := {"scrap": 10, "components": 1, "food": 12, "water": 12, "medical": 2}
const JOURNAL_MAX := 300

# --- Saved data ---
var day: int
var minute_of_day: int
var star_days_remaining: int
var active_character: String
## character id -> {alive, conscious, blackout_until_day, blackout_reason, vitals{}, injuries[]}
var characters: Dictionary
## supply id -> int
var supplies: Dictionary
## {capacity: int, reserve: float, reserve_max: float, on: {subsystem id -> bool}}
var power: Dictionary
## Story and world flags, e.g. "opening.blast_door_closed" -> true
var flags: Dictionary
## section id -> {visited, first_visit_day, alien_population, data{}}
var sections: Dictionary
## trigger id (story beat or event) -> the day it last fired
var fired_triggers: Dictionary
## [{day, text}]: what happened, shown in the morning briefing
var journal: Array
## Shared random generator. Its state is saved, so reloading can't re-roll outcomes.
var rng := RandomNumberGenerator.new()


func _ready() -> void:
	new_game()


func new_game(seed_value: int = 0) -> void:
	day = 1
	minute_of_day = START_MINUTE
	star_days_remaining = STARTING_STAR_DAYS
	active_character = "troy"
	characters = {}
	for id in CHARACTER_IDS:
		characters[id] = _new_character()
	supplies = STARTING_SUPPLIES.duplicate()
	power = {
		"capacity": STARTING_POWER_CAPACITY,
		"reserve": STARTING_POWER_RESERVE,
		"reserve_max": POWER_RESERVE_MAX,
		"on": {},
	}
	flags = {}
	sections = {}
	fired_triggers = {}
	journal = []
	if seed_value == 0:
		rng.randomize()
	else:
		rng.seed = seed_value


static func _new_character() -> Dictionary:
	return {
		"alive": true,
		"conscious": true,
		"blackout_until_day": 0,
		"blackout_reason": "",
		"vitals": {
			"health": 100.0,
			"oxygen": 100.0,
			"warmth": 100.0,
			"satiety": 80.0,
			"hydration": 80.0,
			"energy": 100.0,
			"morale": 60.0,
		},
		"injuries": [],
	}


# --- Flags ---

func get_flag(flag: String, default: Variant = false) -> Variant:
	return flags.get(flag, default)


func set_flag(flag: String, value: Variant = true) -> void:
	if flags.has(flag) and typeof(flags[flag]) == typeof(value) and flags[flag] == value:
		return
	flags[flag] = value
	EventBus.flag_changed.emit(flag, value)


# --- Sections ---

## Returns the saved state for a ship section, creating it on first use.
## The returned Dictionary is live: changes to it are saved.
func get_section(section_id: String) -> Dictionary:
	if not sections.has(section_id):
		sections[section_id] = {
			"visited": false,
			"first_visit_day": 0,
			"alien_population": 0,
			"data": {},
		}
	return sections[section_id]


# --- Triggers (story beats and events) ---

func mark_fired(trigger_id: String) -> void:
	fired_triggers[trigger_id] = day


func has_fired(trigger_id: String) -> bool:
	return fired_triggers.has(trigger_id)


func days_since_fired(trigger_id: String) -> int:
	if not fired_triggers.has(trigger_id):
		return 1_000_000
	return day - int(fired_triggers[trigger_id])


# --- Journal ---

func add_journal(text: String) -> void:
	journal.append({"day": day, "text": text})
	if journal.size() > JOURNAL_MAX:
		journal.pop_front()
	EventBus.journal_entry_added.emit(day, text)


func journal_for_day(for_day: int) -> Array[String]:
	var entries: Array[String] = []
	for entry in journal:
		if entry["day"] == for_day:
			entries.append(entry["text"])
	return entries


# --- Save / load ---

func to_dict() -> Dictionary:
	return {
		"day": day,
		"minute_of_day": minute_of_day,
		"star_days_remaining": star_days_remaining,
		"active_character": active_character,
		"characters": characters.duplicate(true),
		"supplies": supplies.duplicate(true),
		"power": power.duplicate(true),
		"flags": flags.duplicate(true),
		"sections": sections.duplicate(true),
		"fired_triggers": fired_triggers.duplicate(true),
		"journal": journal.duplicate(true),
		"rng_seed": rng.seed,
		"rng_state": rng.state,
	}


func from_dict(data: Dictionary) -> void:
	new_game()
	day = data.get("day", day)
	minute_of_day = data.get("minute_of_day", minute_of_day)
	star_days_remaining = data.get("star_days_remaining", star_days_remaining)
	active_character = data.get("active_character", active_character)
	characters = data.get("characters", characters)
	supplies = data.get("supplies", supplies)
	power = data.get("power", power)
	flags = data.get("flags", flags)
	sections = data.get("sections", sections)
	fired_triggers = data.get("fired_triggers", fired_triggers)
	journal = data.get("journal", journal)
	rng.seed = data.get("rng_seed", rng.seed)
	rng.state = data.get("rng_state", rng.state)
