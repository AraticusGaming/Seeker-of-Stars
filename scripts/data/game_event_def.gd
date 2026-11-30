class_name GameEventDef
extends TriggerDef
## A random event the EventDirector can roll overnight.
## Unlike story beats, events can repeat (once = false by default) after a cooldown.

enum Severity { MINOR, MAJOR, CATASTROPHIC }

@export var severity: Severity = Severity.MINOR
## Relative chance of being picked among eligible events.
@export var weight: float = 1.0
## Days before this event can fire again.
@export var cooldown_days: int = 10
@export_multiline var journal_text: String = ""


func _init() -> void:
	once = false


func is_eligible() -> bool:
	return conditions_met() and GameState.days_since_fired(id) >= cooldown_days
