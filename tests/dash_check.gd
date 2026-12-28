extends Node

# Prueba el dash: Shift, direccion, recarga, estela, cajas y mando (L3).
# Ejecutar: godot --headless --path . res://tests/dash_check.tscn

const START := Vector2(500, 360)

var _player = null


func _ready() -> void:
	GameState.save_enabled = false
	_watchdog()
	var main = load("res://torre/main.tscn").instantiate()
	add_child(main)
	main._clear_crates()  # sin cajas al azar: la prueba usa posiciones fijas
	await get_tree().process_frame
	await get_tree().process_frame
	for e in get_tree().get_nodes_in_group("enemies"):
		e.queue_free()
	_player = get_tree().get_first_node_in_group("player")

	# 1) Caminando en diagonal, Shift impulsa en diagonal y deja estela.
	await _place()
	await _key(KEY_D, true)
	await _key(KEY_W, true)
	await _key(KEY_SHIFT, true)
	await _wait(0.12)
	var ghosts := get_tree().get_nodes_in_group("dash_ghosts")
	print("DASH copias en la estela: ", ghosts.size())
	assert(ghosts.size() >= 3)
	await _wait(0.1)
	await _key(KEY_D, false)
	await _key(KEY_W, false)
	var moved: Vector2 = _player.global_position - START
	print("DASH diagonal: ", moved)
	assert(moved.x > 100.0 and absf(moved.x + moved.y) < 10.0)  # las teclas no caen en el mismo fotograma

	# 2) Durante la recarga no se repite.
	var pos: Vector2 = _player.global_position
	await _key(KEY_SHIFT, false)
	await _key(KEY_SHIFT, true)
	await _wait(0.15)
	await _key(KEY_SHIFT, false)
	assert(_player.global_position == pos)

	# 3) La estela desaparece sola.
	await _wait(0.5)
	assert(get_tree().get_nodes_in_group("dash_ghosts").is_empty())

	# 4) Quieto, sale hacia donde mira; con el mando, con L3.
	await _place()
	_player._facing = "side"
	_player._side_sign = -1.0
	var ev := InputEventJoypadButton.new()
	ev.button_index = JOY_BUTTON_LEFT_STICK
	ev.pressed = true
	Input.parse_input_event(ev)
	await _wait(0.3)
	moved = _player.global_position - START
	print("DASH L3 quieto mirando a la izquierda: ", moved)
	assert(moved.x < -100.0 and absf(moved.y) < 1.0)

	# 5) No atraviesa un obstaculo.
	var wall := StaticBody2D.new()
	wall.collision_layer = 4
	var shape := CollisionShape2D.new()
	shape.shape = RectangleShape2D.new()
	shape.shape.size = Vector2(20, 200)
	wall.add_child(shape)
	wall.position = START + Vector2(70, 0)
	main.add_child(wall)
	await _place()
	_player._facing = "side"
	_player._side_sign = 1.0
	_player.dash()
	await _wait(0.3)
	print("DASH contra un muro a 60 px: ", _player.global_position - START)
	assert(_player.global_position.x < START.x + 60.0)

	print("DASH CHECK OK")
	get_tree().quit()


func _place() -> void:
	_player.global_position = START
	_player._dash_cd = 0.0
	await get_tree().physics_frame


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout


func _key(code: Key, pressed: bool) -> void:
	var ev := InputEventKey.new()
	ev.keycode = code
	ev.physical_keycode = code
	ev.pressed = pressed
	Input.parse_input_event(ev)
	await get_tree().process_frame


func _watchdog() -> void:
	await get_tree().create_timer(30.0).timeout
	push_error("DASH CHECK TIMEOUT")
	get_tree().quit(1)
