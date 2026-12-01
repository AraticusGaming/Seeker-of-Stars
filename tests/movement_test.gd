extends Node
## Headless movement test: loads the test room, presses inputs, checks results.
## Run from the project folder:
##   godot --headless --path . res://tests/movement_test.tscn

const ROOM := preload("res://scenes/test/movement_test_room.tscn")

var _checks := 0
var _failures := 0
var troy: CrewMember
var allie: CrewMember


func _ready() -> void:
	SaveManager.autosave_enabled = false
	EventDirector.nightly_chance = 0.0
	GameState.new_game(1)
	var room := ROOM.instantiate()
	add_child(room)
	troy = room.get_node("Troy")
	allie = room.get_node("Allie")
	await _frames(2)

	await _test_walk()
	await _test_sneak()
	await _test_sprint_and_winded()
	await _test_dodge()
	await _test_walls()
	await _test_control_handoff()
	await _test_tired_stamina()
	await _test_blackout_freezes()

	print("\n%d checks, %d failed" % [_checks, _failures])
	get_tree().quit(1 if _failures > 0 else 0)


func check(condition: bool, label: String) -> void:
	_checks += 1
	print("  %s  %s" % ["PASS" if condition else "FAIL", label])
	if not condition:
		_failures += 1


func _frames(n: int) -> void:
	for i in n:
		await get_tree().physics_frame


func _hold(actions: Array, frames: int) -> void:
	for a in actions:
		_send(a, true)
	await _frames(frames)
	for a in actions:
		_send(a, false)


## Sends input the way a real keypress arrives, so "just pressed" checks work.
func _send(action: String, pressed: bool) -> void:
	var event := InputEventAction.new()
	event.action = action
	event.pressed = pressed
	Input.parse_input_event(event)


func _reset_troy() -> void:
	troy.velocity = Vector2.ZERO
	troy.global_position = Vector2(96, 64)
	troy.stamina = troy.effective_max_stamina()
	troy.is_winded = false
	await _frames(10)


func _test_walk() -> void:
	print("Walk")
	await _reset_troy()
	var start := troy.global_position
	await _hold(["move_right"], 60)
	var moved := troy.global_position.x - start.x
	check(moved > 50.0 and moved < 75.0, "walks ~70 px in a second (moved %.0f)" % moved)
	check(is_equal_approx(troy.facing.x, 1.0), "faces the direction of travel")


func _test_sneak() -> void:
	print("Sneak")
	await _reset_troy()
	var start := troy.global_position
	Input.action_press("sneak")
	Input.action_press("move_down")
	await _frames(30)
	check(troy.move_state == CrewMember.MoveState.SNEAK, "sneak state while holding sneak")
	check(troy.noise_radius == troy.noise_sneak, "sneaking is quiet (noise %.0f)" % troy.noise_radius)
	Input.action_release("move_down")
	Input.action_release("sneak")
	check(troy.global_position.distance_to(start) < 20.0, "sneaking is slow")


func _test_sprint_and_winded() -> void:
	print("Sprint")
	await _reset_troy()
	troy.global_position = Vector2(40, 96)
	Input.action_press("sprint")
	Input.action_press("move_right")
	await _frames(20)
	check(troy.move_state == CrewMember.MoveState.SPRINT, "sprint state")
	check(troy.noise_radius == troy.noise_sprint, "sprinting is loud")
	check(troy.stamina < troy.effective_max_stamina(), "sprinting drains stamina")
	troy.stamina = 1.0
	await _frames(10)
	check(troy.is_winded, "running dry leaves you winded")
	check(troy.move_state == CrewMember.MoveState.WALK, "winded: sprint drops to a walk")
	Input.action_release("move_right")
	Input.action_release("sprint")
	await _frames(150)
	check(not troy.is_winded, "winded clears after recovering")


func _test_dodge() -> void:
	print("Dodge")
	await _reset_troy()
	troy.global_position = Vector2(40, 96)
	var start := troy.global_position
	var before := troy.stamina
	_send("move_right", true)
	_send("dodge", true)
	await _frames(2)
	_send("dodge", false)
	check(troy.move_state == CrewMember.MoveState.DODGE and troy.is_invulnerable, "dodge starts with invulnerability")
	check(is_equal_approx(troy.stamina, before - troy.dodge_cost), "dodge costs stamina")
	await _frames(12)
	_send("move_right", false)
	check(not troy.is_invulnerable, "invulnerability ends")
	check(troy.global_position.x - start.x > 35.0, "dodge covers ground (%.0f px)" % (troy.global_position.x - start.x))


func _test_walls() -> void:
	print("Walls")
	await _reset_troy()
	troy.global_position = Vector2(40, 64)
	await _hold(["move_up"], 90)
	check(troy.global_position.y >= 16.0, "wall stops movement (y=%.0f)" % troy.global_position.y)


func _test_control_handoff() -> void:
	print("Control hand-off")
	await _reset_troy()
	check(troy.is_controlled() and not allie.is_controlled(), "Troy starts in control")
	allie.global_position = Vector2(96, 96)
	troy.global_position = Vector2(300, 96)
	await _frames(5)
	var allie_spot := allie.global_position
	await _hold(["move_left"], 90)
	check(allie.global_position.distance_to(allie_spot) < 1.0, "the other kid stays put (no following)")
	check(not InputMap.has_action("swap_character"), "no free swap action in the game")
	check(Crew.set_active("allie"), "the story can hand control to Allie")
	await _frames(2)
	check(allie.is_controlled() and not troy.is_controlled(), "Allie now takes input")
	var troy_spot := troy.global_position
	await _hold(["move_right"], 30)
	check(troy.global_position.distance_to(troy_spot) < 1.0, "Troy stays put while Allie moves")
	check(allie.global_position.x > allie_spot.x + 10.0, "Allie moves")
	Crew.set_active("troy")
	await _frames(2)
	check(troy.is_controlled(), "control hands back to Troy")


func _test_tired_stamina() -> void:
	print("Tiredness")
	Crew.set_vital("troy", "energy", 0.0)
	check(is_equal_approx(troy.effective_max_stamina(), 50.0), "exhausted kid has half the stamina")
	Crew.set_vital("troy", "energy", 100.0)


func _test_blackout_freezes() -> void:
	print("Blackout")
	await _reset_troy()
	Crew.blackout("troy", 2, "test")
	await _frames(3)
	check(troy.move_state == CrewMember.MoveState.DOWN, "knocked-out kid goes DOWN")
	check(allie.is_controlled(), "control passes to Allie")
	var pos := troy.global_position
	await _frames(30)
	check(troy.global_position == pos, "knocked-out kid doesn't move")
