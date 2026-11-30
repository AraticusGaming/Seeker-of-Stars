class_name CrewCamera
extends Camera2D
## Follows whichever kid the player is controlling, and glides over on a swap.

@export var follow_offset: Vector2 = Vector2(0, -14)


func _ready() -> void:
	position_smoothing_enabled = true
	position_smoothing_speed = 8.0
	make_current()


func _physics_process(_delta: float) -> void:
	for node in get_tree().get_nodes_in_group("crew"):
		var member := node as CrewMember
		if member and member.is_controlled():
			global_position = member.global_position + follow_offset
			return
