extends Node

# Autoload "GameState": partida guardada y modo de arranque.

const SAVE_PATH := "user://savegame.json"

var save_path := SAVE_PATH
var start_mode := "new"   # "new" | "continue"
var save_enabled := true  # las pruebas lo desactivan


func _ready() -> void:
	_ensure_input_actions()


func _ensure_input_actions() -> void:
	_add_action("move_left", [KEY_A, KEY_LEFT])
	_add_action("move_right", [KEY_D, KEY_RIGHT])
	_add_action("move_up", [KEY_W, KEY_UP])
	_add_action("move_down", [KEY_S, KEY_DOWN])
	_add_action("jump", [KEY_SPACE])


func _add_action(action: String, keys: Array) -> void:
	if InputMap.has_action(action):
		return
	InputMap.add_action(action)
	for key in keys:
		var ev := InputEventKey.new()
		ev.physical_keycode = key
		InputMap.action_add_event(action, ev)


func has_save() -> bool:
	return FileAccess.file_exists(save_path)


func read_save() -> Dictionary:
	if not has_save():
		return {}
	var f := FileAccess.open(save_path, FileAccess.READ)
	if f == null:
		return {}
	var text := f.get_as_text()
	f.close()
	var parsed = JSON.parse_string(text)
	if parsed is Dictionary:
		return parsed
	return {}


func write_save(data: Dictionary) -> void:
	if not save_enabled:
		return
	var payload := data.duplicate()
	payload["saved_at"] = Time.get_datetime_string_from_system()
	var f := FileAccess.open(save_path, FileAccess.WRITE)
	if f == null:
		return
	f.store_string(JSON.stringify(payload, "\t"))
	f.close()


func delete_save() -> void:
	if FileAccess.file_exists(save_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save_path))


func take_start_data() -> Dictionary:
	if start_mode == "continue":
		return read_save()
	return {}
