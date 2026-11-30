extends Node
## Ship power: generation capacity, the battery reserve, and which subsystems are on.
##
## - Capacity: power generated continuously. Powered subsystems draw from it.
## - Reserve: stored charge. Spare capacity tops it up every hour. One-off actions
##   (slamming a blast door, an emergency burn) spend it.
## Subsystems are data: one SubsystemDef .tres file each in res://data/subsystems/.

const DEFS_DIR := "res://data/subsystems"

## subsystem id -> SubsystemDef
var defs: Dictionary = {}


func _ready() -> void:
	for res in DataLoader.load_all(DEFS_DIR):
		if res is SubsystemDef:
			defs[res.id] = res
	EventBus.hour_passed.connect(_on_hour_passed)


func capacity() -> int:
	return GameState.power["capacity"]


func reserve() -> float:
	return GameState.power["reserve"]


func used() -> int:
	var total := 0
	var on: Dictionary = GameState.power["on"]
	for id in on:
		if on[id] and defs.has(id):
			total += defs[id].draw
	return total


func available() -> int:
	return capacity() - used()


func is_powered(subsystem_id: String) -> bool:
	return GameState.power["on"].get(subsystem_id, false)


## Returns false if there isn't enough spare capacity to turn it on.
func set_powered(subsystem_id: String, on: bool) -> bool:
	if not defs.has(subsystem_id):
		push_warning("PowerGrid: unknown subsystem '%s'" % subsystem_id)
		return false
	if is_powered(subsystem_id) == on:
		return true
	if on and defs[subsystem_id].draw > available():
		return false
	GameState.power["on"][subsystem_id] = on
	EventBus.subsystem_toggled.emit(subsystem_id, on)
	_emit_changed()
	return true


## Repairs raise capacity; damage lowers it. If capacity drops below demand,
## the lowest-priority subsystems shut off first.
func change_capacity(delta: int) -> void:
	GameState.power["capacity"] = maxi(0, capacity() + delta)
	_shed_load()
	_emit_changed()


## Returns false (and spends nothing) if the reserve is too low.
func spend_reserve(amount: float) -> bool:
	if reserve() < amount:
		return false
	GameState.power["reserve"] = reserve() - amount
	_emit_changed()
	return true


func add_reserve(amount: float) -> void:
	GameState.power["reserve"] = clampf(reserve() + amount, 0.0, GameState.power["reserve_max"])
	_emit_changed()


func _shed_load() -> void:
	if used() <= capacity():
		return
	var powered: Array = []
	for id in GameState.power["on"]:
		if GameState.power["on"][id] and defs.has(id):
			powered.append(id)
	powered.sort_custom(func(a, b): return defs[a].priority < defs[b].priority)
	for id in powered:
		if used() <= capacity():
			break
		GameState.power["on"][id] = false
		EventBus.subsystem_toggled.emit(id, false)
		GameState.add_journal("%s lost power." % defs[id].display_name)


func _on_hour_passed(_day: int, _hour: int) -> void:
	var surplus := available()
	if surplus > 0:
		add_reserve(surplus)


func _emit_changed() -> void:
	EventBus.power_changed.emit(capacity(), used(), reserve())
