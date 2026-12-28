extends Node

# Autoload "GameState": partida guardada y modo de arranque.

const SAVE_PATH := "user://savegame.json"
const TOWER_SCENE := "res://torre/main.tscn"
const WORLD_SCENE := "res://mundo/overworld.tscn"

var save_path := SAVE_PATH
var start_mode := "new"   # "new" | "continue"
var save_enabled := true  # las pruebas lo desactivan
var trial := false        # modo de prueba de zonas (ver overworld.gd): no toca la partida guardada
var trial_room := ""      # sala que se prueba sola con F6 (ver mundo/piezas/sala.gd)
var travel := {}          # partida que pasa de la torre al mundo, o al reves


func _ready() -> void:
	_ensure_input_actions()


func _ensure_input_actions() -> void:
	# Teclado + mando (stick izquierdo y cruceta) para moverse.
	_add_action("move_left", [KEY_A, KEY_LEFT], [JOY_BUTTON_DPAD_LEFT], [[JOY_AXIS_LEFT_X, -1.0]])
	_add_action("move_right", [KEY_D, KEY_RIGHT], [JOY_BUTTON_DPAD_RIGHT], [[JOY_AXIS_LEFT_X, 1.0]])
	_add_action("move_up", [KEY_W, KEY_UP], [JOY_BUTTON_DPAD_UP], [[JOY_AXIS_LEFT_Y, -1.0]])
	_add_action("move_down", [KEY_S, KEY_DOWN], [JOY_BUTTON_DPAD_DOWN], [[JOY_AXIS_LEFT_Y, 1.0]])
	_add_action("jump", [KEY_SPACE], [JOY_BUTTON_A])
	# Navegacion de menus/tienda con mando: A acepta/compra, B cancela/cierra.
	# (ui_left/right/up/down ya traen D-pad y stick izquierdo por defecto.)
	_add_joy_only("ui_accept", [JOY_BUTTON_A])
	_add_joy_only("ui_cancel", [JOY_BUTTON_B])


func _add_joy_only(action: String, joy_buttons: Array) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action)
	for button in joy_buttons:
		var jb := InputEventJoypadButton.new()
		jb.button_index = int(button)
		InputMap.action_add_event(action, jb)


func _add_action(action: String, keys: Array, joy_buttons: Array = [], joy_axes: Array = []) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action, 0.3)
	InputMap.action_set_deadzone(action, 0.3)
	for key in keys:
		var ev := InputEventKey.new()
		ev.physical_keycode = key
		InputMap.action_add_event(action, ev)
	for button in joy_buttons:
		var jb := InputEventJoypadButton.new()
		jb.button_index = int(button)
		InputMap.action_add_event(action, jb)
	for axis in joy_axes:
		var jm := InputEventJoypadMotion.new()
		jm.axis = int(axis[0])
		jm.axis_value = float(axis[1])
		InputMap.action_add_event(action, jm)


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
	if not save_enabled or trial:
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


# La torre y el mundo son dos escenas; la partida guardada dice en cual estabas.
# Las partidas de antes del mundo no lo dicen: esas empiezan en la aldea.
func start_scene() -> String:
	if start_mode == "continue" and read_save().get("place", "world") == "tower":
		return TOWER_SCENE
	return WORLD_SCENE


func travel_to(scene: String, data: Dictionary) -> void:
	travel = data
	get_tree().change_scene_to_file(scene)


func take_start_data() -> Dictionary:
	if not travel.is_empty():
		var data := travel
		travel = {}
		return data
	if start_mode == "continue":
		return read_save()
	return {}
