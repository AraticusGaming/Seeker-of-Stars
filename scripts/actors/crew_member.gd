class_name CrewMember
extends CharacterBody2D
## Troy or Allie in the world: movement, sneaking, sprinting, dodging and stamina.
##
## Exactly one CrewMember is controlled by the player at a time (Crew.active()).
## The other one follows as a companion. Press swap_character to switch.
##
## Art is a placeholder rectangle drawn in code. When real sprites arrive, add an
## AnimatedSprite2D child, set `draw_placeholder = false`, and drive animations from
## `move_state` and `facing`.

signal stamina_changed(value: float, maximum: float)
signal move_state_changed(state: MoveState)

enum MoveState { IDLE, WALK, SNEAK, SPRINT, DODGE, DOWN }

@export var character_id: String = "troy"

@export_group("Speed (pixels per second)")
@export var walk_speed: float = 70.0
@export var sneak_speed: float = 32.0
@export var sprint_speed: float = 120.0
@export var acceleration: float = 900.0
@export var friction: float = 1200.0

@export_group("Stamina")
@export var max_stamina: float = 100.0
## Per second while sprinting.
@export var sprint_drain: float = 22.0
@export var dodge_cost: float = 25.0
## Per second, after `regen_delay` seconds without spending any.
@export var stamina_regen: float = 30.0
@export var regen_delay: float = 0.7
## After running dry you're winded: no sprint or dodge until stamina is back to this fraction.
@export_range(0.0, 1.0) var winded_recovery: float = 0.35
## Low energy (tiredness) shrinks max stamina down to this fraction.
@export_range(0.0, 1.0) var exhausted_stamina_fraction: float = 0.5

@export_group("Dodge")
@export var dodge_speed: float = 230.0
@export var dodge_duration: float = 0.18
@export var dodge_cooldown: float = 0.35

@export_group("Noise (pixel radius aliens can hear)")
@export var noise_sneak: float = 12.0
@export var noise_walk: float = 48.0
@export var noise_sprint: float = 128.0
@export var noise_dodge: float = 80.0

@export_group("Companion")
## Stop following when this close to the controlled kid.
@export var follow_distance: float = 22.0
## Sprint to catch up when farther than this.
@export var catch_up_distance: float = 110.0

@export_group("Placeholder art")
@export var draw_placeholder: bool = true
@export var placeholder_color: Color = Color("4a7bd1")

var stamina: float
var move_state: MoveState = MoveState.IDLE
var facing: Vector2 = Vector2.DOWN
var noise_radius: float = 0.0
## True during a dodge. Combat will skip damage while this is set.
var is_invulnerable: bool = false
var is_winded: bool = false

static var _last_swap_frame: int = -1

var _regen_timer: float = 0.0
var _dodge_timer: float = 0.0
var _dodge_cooldown_timer: float = 0.0
var _dodge_direction: Vector2 = Vector2.ZERO


func _ready() -> void:
	add_to_group("crew")
	stamina = effective_max_stamina()
	EventBus.active_character_changed.connect(func(_id: String): queue_redraw())
	EventBus.character_blacked_out.connect(func(_id, _d, _r): queue_redraw())
	EventBus.character_woke.connect(func(_id: String): queue_redraw())


func is_controlled() -> bool:
	return Crew.active() == character_id


## Max stamina shrinks as the kid gets tired (the Energy vital).
func effective_max_stamina() -> float:
	var energy := Crew.get_vital(character_id, "energy") / 100.0
	return max_stamina * lerpf(exhausted_stamina_fraction, 1.0, energy)


func _physics_process(delta: float) -> void:
	if not Crew.can_act(character_id):
		_set_state(MoveState.DOWN)
		velocity = Vector2.ZERO
		noise_radius = 0.0
		return

	_dodge_cooldown_timer = maxf(0.0, _dodge_cooldown_timer - delta)

	if move_state == MoveState.DODGE:
		_process_dodge(delta)
	elif is_controlled():
		_process_player(delta)
	else:
		_process_companion(delta)

	_process_stamina(delta)
	move_and_slide()


# --- Player control ---

func _process_player(delta: float) -> void:
	# Both kids run this in the same frame, so remember when we swapped; otherwise
	# the kid who just received control would see the same keypress and swap back.
	if Input.is_action_just_pressed("swap_character") and _last_swap_frame != Engine.get_physics_frames():
		_last_swap_frame = Engine.get_physics_frames()
		if Crew.switch_character():
			return

	var input := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if Input.is_action_just_pressed("dodge") and _try_dodge(input):
		return

	var sneaking := Input.is_action_pressed("sneak")
	var sprinting := Input.is_action_pressed("sprint") and not sneaking and _can_sprint()
	_move(input, sneaking, sprinting, delta)


# --- Companion AI (simple follow; pathfinding comes with real levels) ---

func _process_companion(delta: float) -> void:
	var leader := _find_leader()
	if leader == null:
		_move(Vector2.ZERO, false, false, delta)
		return
	var to_leader := leader.global_position - global_position
	var distance := to_leader.length()
	if distance <= follow_distance:
		_move(Vector2.ZERO, false, false, delta)
		return
	var sneaking := leader.move_state == MoveState.SNEAK
	var sprinting := distance > catch_up_distance and not sneaking and _can_sprint()
	_move(to_leader / distance, sneaking, sprinting, delta)


func _find_leader() -> CrewMember:
	for node in get_tree().get_nodes_in_group("crew"):
		var member := node as CrewMember
		if member and member != self and member.is_controlled():
			return member
	return null


# --- Movement ---

func _move(direction: Vector2, sneaking: bool, sprinting: bool, delta: float) -> void:
	if direction == Vector2.ZERO:
		velocity = velocity.move_toward(Vector2.ZERO, friction * delta)
		_set_state(MoveState.SNEAK if sneaking and velocity != Vector2.ZERO else MoveState.IDLE)
		noise_radius = 0.0
		return

	facing = direction.normalized()
	var speed := walk_speed
	var state := MoveState.WALK
	noise_radius = noise_walk
	if sneaking:
		speed = sneak_speed
		state = MoveState.SNEAK
		noise_radius = noise_sneak
	elif sprinting:
		speed = sprint_speed
		state = MoveState.SPRINT
		noise_radius = noise_sprint
		_spend_stamina(sprint_drain * delta)
	velocity = velocity.move_toward(direction * speed, acceleration * delta)
	_set_state(state)


func _can_sprint() -> bool:
	return not is_winded and stamina > 0.0


func _try_dodge(input: Vector2) -> bool:
	if is_winded or _dodge_cooldown_timer > 0.0 or stamina < dodge_cost:
		return false
	_spend_stamina(dodge_cost)
	_dodge_direction = input.normalized() if input != Vector2.ZERO else facing
	facing = _dodge_direction
	_dodge_timer = dodge_duration
	is_invulnerable = true
	noise_radius = noise_dodge
	velocity = _dodge_direction * dodge_speed
	_set_state(MoveState.DODGE)
	return true


func _process_dodge(delta: float) -> void:
	_dodge_timer -= delta
	velocity = _dodge_direction * dodge_speed
	if _dodge_timer <= 0.0:
		is_invulnerable = false
		_dodge_cooldown_timer = dodge_cooldown
		velocity = _dodge_direction * walk_speed
		_set_state(MoveState.IDLE)


# --- Stamina ---

func _spend_stamina(amount: float) -> void:
	stamina = maxf(0.0, stamina - amount)
	_regen_timer = regen_delay
	if stamina <= 0.0:
		is_winded = true
	stamina_changed.emit(stamina, effective_max_stamina())


func _process_stamina(delta: float) -> void:
	var maximum := effective_max_stamina()
	if stamina > maximum:
		stamina = maximum
		stamina_changed.emit(stamina, maximum)
	if _regen_timer > 0.0:
		_regen_timer -= delta
		return
	if stamina < maximum:
		stamina = minf(maximum, stamina + stamina_regen * delta)
		if is_winded and stamina >= maximum * winded_recovery:
			is_winded = false
		stamina_changed.emit(stamina, maximum)


func _set_state(state: MoveState) -> void:
	if state != move_state:
		move_state = state
		move_state_changed.emit(state)
		queue_redraw()


# --- Placeholder art: a 12x28 block standing on its feet, with a facing marker ---

func _process(_delta: float) -> void:
	if draw_placeholder:
		queue_redraw()


func _draw() -> void:
	if not draw_placeholder:
		return
	var color := placeholder_color
	match move_state:
		MoveState.SNEAK:
			color = color.darkened(0.35)
		MoveState.DODGE:
			color = color.lightened(0.5)
		MoveState.DOWN:
			color = Color(0.3, 0.3, 0.3)
	draw_rect(Rect2(-6, -28, 12, 28), color)
	draw_rect(Rect2(-6, -28, 12, 28), Color.BLACK, false, 1.0)
	draw_line(Vector2(0, -14), Vector2(0, -14) + facing * 8.0, Color.WHITE, 1.0)
	if is_controlled():
		draw_colored_polygon(PackedVector2Array([Vector2(-3, -34), Vector2(3, -34), Vector2(0, -30)]), Color.YELLOW)
