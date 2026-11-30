extends Node
## Rolls for random overnight events and fires them.
##
## Events are data: one GameEventDef .tres per event anywhere under res://data/events/.
## Each night there's a `nightly_chance` that one eligible event fires, picked by weight.
## Set the flag "events.disabled" to hold them off (e.g. during the opening).

const EVENTS_DIR := "res://data/events"

@export_range(0.0, 1.0) var nightly_chance: float = 0.35

var events: Array[GameEventDef] = []


func _ready() -> void:
	for res in DataLoader.load_all(EVENTS_DIR):
		if res is GameEventDef:
			events.append(res)
	EventBus.day_started.connect(_on_day_started)


func _on_day_started(_day: int) -> void:
	if GameState.get_flag("events.disabled"):
		return
	if GameState.rng.randf() >= nightly_chance:
		return
	var event := pick_event()
	if event:
		fire(event)


## Weighted random pick among events whose conditions and cooldowns allow it.
func pick_event() -> GameEventDef:
	var eligible: Array[GameEventDef] = []
	var total_weight := 0.0
	for event in events:
		if event.is_eligible():
			eligible.append(event)
			total_weight += event.weight
	if eligible.is_empty() or total_weight <= 0.0:
		return null
	var roll := GameState.rng.randf() * total_weight
	for event in eligible:
		roll -= event.weight
		if roll <= 0.0:
			return event
	return eligible.back()


func fire(event: GameEventDef) -> void:
	GameState.mark_fired(event.id)
	Effects.apply(event.effects)
	if event.journal_text != "":
		GameState.add_journal(event.journal_text)
	EventBus.game_event_triggered.emit(event)


func fire_by_id(event_id: String) -> bool:
	for event in events:
		if event.id == event_id:
			fire(event)
			return true
	push_warning("EventDirector: no event with id '%s'" % event_id)
	return false
