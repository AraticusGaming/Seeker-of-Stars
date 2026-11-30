extends Node
## Saves and loads GameState.
##
## Saves use Godot's binary Variant format with objects disabled, so a tampered
## save file can't run code. Slot 0 is the autosave, written each time the kids wake.

const SAVE_DIR := "user://saves"
const SAVE_VERSION := 1
const AUTOSAVE_SLOT := 0

@export var autosave_enabled: bool = true


func _ready() -> void:
	EventBus.woke_up.connect(_on_woke_up)


func slot_path(slot: int) -> String:
	return "%s/slot_%d.sav" % [SAVE_DIR, slot]


func has_save(slot: int) -> bool:
	return FileAccess.file_exists(slot_path(slot))


func save_game(slot: int) -> Error:
	DirAccess.make_dir_recursive_absolute(SAVE_DIR)
	var file := FileAccess.open(slot_path(slot), FileAccess.WRITE)
	if file == null:
		return FileAccess.get_open_error()
	file.store_var({
		"version": SAVE_VERSION,
		"saved_at": Time.get_datetime_string_from_system(),
		"state": GameState.to_dict(),
	}, false)
	file.close()
	EventBus.game_saved.emit(slot)
	return OK


func load_game(slot: int) -> Error:
	if not has_save(slot):
		return ERR_FILE_NOT_FOUND
	var file := FileAccess.open(slot_path(slot), FileAccess.READ)
	if file == null:
		return FileAccess.get_open_error()
	var data: Variant = file.get_var(false)
	file.close()
	if typeof(data) != TYPE_DICTIONARY or not data.has("state"):
		return ERR_FILE_CORRUPT
	if int(data.get("version", 0)) > SAVE_VERSION:
		return ERR_INVALID_DATA
	GameState.from_dict(data["state"])
	EventBus.game_loaded.emit(slot)
	return OK


func delete_save(slot: int) -> void:
	if has_save(slot):
		DirAccess.remove_absolute(slot_path(slot))


func _on_woke_up(_day: int) -> void:
	if autosave_enabled:
		save_game(AUTOSAVE_SLOT)
