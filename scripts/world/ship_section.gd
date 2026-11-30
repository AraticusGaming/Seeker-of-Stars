class_name ShipSection
extends Node2D
## Base script for the root node of every ship section scene.
##
## Gives the section a persistent `state` dictionary stored in GameState, so the
## section remembers what happened (doors forced, loot taken, corpses, damage)
## even if the player leaves for months. Objects in the section use
## remember()/recall() with their own unique keys.

@export var section_id: String = ""
@export var deck: int = 1
@export var display_name: String = ""

var state: Dictionary


func _ready() -> void:
	assert(section_id != "", "ShipSection needs a section_id")
	state = GameState.get_section(section_id)
	if not state["visited"]:
		state["visited"] = true
		state["first_visit_day"] = GameState.day
	EventBus.section_entered.emit(section_id)


func remember(key: String, value: Variant) -> void:
	state["data"][key] = value


func recall(key: String, default: Variant = null) -> Variant:
	return state["data"].get(key, default)
