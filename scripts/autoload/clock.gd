extends Node
## Drives game time and the star clock.
##
## - Exploring: time runs in real time (default 1 real second = 1 game minute).
## - Menus, dialogue, cutscenes: call pause("reason") and resume("reason").
##   Several things can pause at once; time only runs when every reason is cleared.
## - Tasks, sleep, multi-day projects and blackouts: jump ahead with the advance_* functions.
##   Jumps still fire every hour_passed and day_started signal, so vitals, power and
##   events stay correct however time was skipped.

const MINUTES_PER_DAY := 1440
const WAKE_HOUR := 6
const BEDTIME_HOUR := 22

@export var minutes_per_real_second: float = 1.0

var running: bool = false
var is_sleeping: bool = false
var _pause_reasons: Dictionary = {}
var _accumulator: float = 0.0


func _process(delta: float) -> void:
	if not running or is_paused():
		return
	_accumulator += delta * minutes_per_real_second
	var whole := int(_accumulator)
	if whole > 0:
		_accumulator -= whole
		advance_minutes(whole)


func start() -> void:
	running = true


func stop() -> void:
	running = false


func pause(reason: String) -> void:
	_pause_reasons[reason] = true


func resume(reason: String) -> void:
	_pause_reasons.erase(reason)


func is_paused() -> bool:
	return not _pause_reasons.is_empty()


func hour() -> int:
	return int(GameState.minute_of_day / 60.0)


func minute() -> int:
	return GameState.minute_of_day % 60


func time_string() -> String:
	return "Day %d, %02d:%02d" % [GameState.day, hour(), minute()]


# --- Moving time forward ---

func advance_minutes(minutes: int) -> void:
	for i in minutes:
		if GameState.star_days_remaining <= 0:
			break
		GameState.minute_of_day += 1
		if GameState.minute_of_day >= MINUTES_PER_DAY:
			GameState.minute_of_day = 0
			_roll_over_day()
		if GameState.minute_of_day % 60 == 0:
			EventBus.hour_passed.emit(GameState.day, hour())
	EventBus.time_changed.emit(GameState.day, GameState.minute_of_day)


## Spend time on a task, e.g. advance_hours(4) for a four-hour repair.
func advance_hours(hours: float) -> void:
	advance_minutes(roundi(hours * 60.0))


func advance_days(days: int) -> void:
	advance_minutes(days * MINUTES_PER_DAY)


## Jump to a specific day and hour. Does nothing if that moment has already passed.
func advance_to(target_day: int, target_hour: int) -> void:
	var target := target_day * MINUTES_PER_DAY + target_hour * 60
	var now := GameState.day * MINUTES_PER_DAY + GameState.minute_of_day
	if target > now:
		advance_minutes(target - now)


func sleep_until_morning() -> void:
	is_sleeping = true
	EventBus.sleep_started.emit(GameState.day)
	var wake_day := GameState.day if hour() < WAKE_HOUR else GameState.day + 1
	advance_to(wake_day, WAKE_HOUR)
	is_sleeping = false
	EventBus.woke_up.emit(GameState.day)


# --- Star clock ---

## Positive delta buys days (a thruster burn). Negative delta loses them (hull damage).
func modify_star_clock(delta: int, reason: String = "") -> void:
	if GameState.star_days_remaining <= 0:
		return
	GameState.star_days_remaining = maxi(0, GameState.star_days_remaining + delta)
	EventBus.star_clock_changed.emit(GameState.star_days_remaining, delta, reason)
	if GameState.star_days_remaining == 0:
		_impact()


func _roll_over_day() -> void:
	EventBus.day_ended.emit(GameState.day)
	GameState.day += 1
	modify_star_clock(-1, "orbital decay")
	if GameState.star_days_remaining > 0:
		EventBus.day_started.emit(GameState.day)


func _impact() -> void:
	running = false
	EventBus.star_impact.emit()
	EventBus.game_over.emit("The ship fell into the star.")
