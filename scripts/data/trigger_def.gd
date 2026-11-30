class_name TriggerDef
extends Resource
## Shared base for anything that fires when its conditions are met:
## story beats (StoryBeat) and random events (GameEventDef).

@export var id: String = ""

@export_group("Conditions")
## 0 = no limit.
@export var min_day: int = 0
## 0 = no limit.
@export var max_day: int = 0
## Every one of these flags must be set.
@export var required_flags: PackedStringArray = []
## None of these flags may be set.
@export var blocked_flags: PackedStringArray = []
## Fire at most once per playthrough.
@export var once: bool = true

@export_group("Effects")
## What happens when this fires. See Effects.apply() for the supported keys.
@export var effects: Dictionary = {}


func conditions_met() -> bool:
	if once and GameState.has_fired(id):
		return false
	if min_day > 0 and GameState.day < min_day:
		return false
	if max_day > 0 and GameState.day > max_day:
		return false
	for flag in required_flags:
		if not GameState.get_flag(flag):
			return false
	for flag in blocked_flags:
		if GameState.get_flag(flag):
			return false
	return true
