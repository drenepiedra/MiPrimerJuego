extends Node

# Prueba del soporte de mando: bindings, stick/D-pad, botones A/B/X/LB/Y y tienda.
# Ejecutar: godot --headless --path . res://tests/pad_check.tscn

func _ready() -> void:
	GameState.save_enabled = false
	_watchdog()
	var main = load("res://torre/main.tscn").instantiate()
	add_child(main)
	main._clear_crates()  # sin cajas al azar: la prueba usa posiciones fijas
	await get_tree().process_frame
	await get_tree().process_frame
	var player = get_tree().get_first_node_in_group("player")

	# 1) Las acciones de movimiento tienen eventos de mando ademas de teclado.
	for act in ["move_left", "move_right", "move_up", "move_down"]:
		var has_joy := false
		for ev in InputMap.action_get_events(act):
			if ev is InputEventJoypadMotion or ev is InputEventJoypadButton:
				has_joy = true
		assert(has_joy)
	print("PAD bindings OK")

	for e in get_tree().get_nodes_in_group("enemies"):
		e.queue_free()
	await get_tree().process_frame

	# 2) Stick izquierdo hacia la derecha mueve al jugador.
	player.global_position = Vector2(500, 360)
	_joy_axis(JOY_AXIS_LEFT_X, 1.0)
	await get_tree().create_timer(0.35).timeout
	var moved_x: float = player.global_position.x
	print("PAD stick derecha: x 500 -> %.1f" % moved_x)
	assert(moved_x > 530.0 and player._using_pad)
	_joy_axis(JOY_AXIS_LEFT_X, 0.0)
	await get_tree().create_timer(0.1).timeout

	# 3) Cruceta hacia arriba mueve al jugador.
	var y0: float = player.global_position.y
	await _joy_button(JOY_BUTTON_DPAD_UP, true)
	await get_tree().create_timer(0.3).timeout
	await _joy_button(JOY_BUTTON_DPAD_UP, false)
	print("PAD dpad arriba: y %.1f -> %.1f" % [y0, player.global_position.y])
	assert(player.global_position.y < y0 - 18.0)

	# 4) Boton A ataca con la espada.
	player.global_position = Vector2(500, 360)
	player._attack_cd = 0.0
	player.target = null
	player.set_weapon("sword")
	await _joy_button(JOY_BUTTON_DPAD_RIGHT, true)
	await get_tree().create_timer(0.12).timeout
	await _joy_button(JOY_BUTTON_DPAD_RIGHT, false)
	var enemy = main._spawn_enemy("goblin", player.global_position + Vector2(56, 0))
	enemy.set_physics_process(false)
	await get_tree().process_frame
	var hp0: int = enemy.health
	player._attack_cd = 0.0
	await _joy_button(JOY_BUTTON_A, true)
	await get_tree().process_frame
	await _joy_button(JOY_BUTTON_A, false)
	await get_tree().create_timer(0.1).timeout
	print("PAD boton A ataca: vida goblin %d -> %d" % [hp0, enemy.health])
	assert(enemy.health < hp0)

	# 5) Boton X cambia de arma.
	var w0: String = player.weapon
	await _joy_button(JOY_BUTTON_X, true)
	await get_tree().process_frame
	await _joy_button(JOY_BUTTON_X, false)
	print("PAD boton X arma: %s -> %s" % [w0, player.weapon])
	assert(player.weapon != w0)
	player.set_weapon("sword")

	# 6) LB fija el objetivo mas cercano.
	player.target = null
	await _joy_button(JOY_BUTTON_LEFT_SHOULDER, true)
	await get_tree().process_frame
	await _joy_button(JOY_BUTTON_LEFT_SHOULDER, false)
	print("PAD LB objetivo: ", player.target != null)
	assert(player.target == enemy)

	# 7) Y abre la tienda en cualquier sitio y B la cierra.
	await get_tree().process_frame
	await _joy_button(JOY_BUTTON_Y, true)
	await get_tree().process_frame
	await _joy_button(JOY_BUTTON_Y, false)
	await get_tree().process_frame
	await get_tree().process_frame
	print("PAD Y tienda abierta: ", main.shop_open)
	assert(main.shop_open)
	var fo = get_viewport().gui_get_focus_owner()
	print("PAD foco en tienda: ", fo != null and fo is Button)
	assert(fo != null and fo is Button)
	await _joy_button(JOY_BUTTON_B, true)
	await get_tree().process_frame
	await _joy_button(JOY_BUTTON_B, false)
	await get_tree().process_frame
	await get_tree().process_frame
	print("PAD B cierra tienda: abierta=", main.shop_open)
	assert(not main.shop_open)

	# 8) LT elige poder, RT lo usa una sola vez por pulsacion y R3 bebe pocion.
	player.apply_upgrades({"nova": 1, "shield": 1})
	_joy_axis(JOY_AXIS_TRIGGER_LEFT, 1.0)
	await get_tree().process_frame
	assert(player.powers.selected == 2)
	_joy_axis(JOY_AXIS_TRIGGER_RIGHT, 0.8)
	_joy_axis(JOY_AXIS_TRIGGER_RIGHT, 1.0)
	await get_tree().process_frame
	print("PAD RT escudo: ", player.powers.shield_left)
	assert(player.powers.shield_left > 0.0)
	player.add_item("potion")
	player.health = 30
	await _joy_button(JOY_BUTTON_RIGHT_STICK, true)
	print("PAD R3 pocion: vida=", player.health)
	assert(player.health == 70)

	print("PAD CHECK OK")
	get_tree().quit()


func _joy_button(button: int, pressed: bool) -> void:
	var ev := InputEventJoypadButton.new()
	ev.device = 0
	ev.button_index = button
	ev.pressed = pressed
	Input.parse_input_event(ev)
	await get_tree().process_frame


func _joy_axis(axis: int, value: float) -> void:
	var ev := InputEventJoypadMotion.new()
	ev.device = 0
	ev.axis = axis
	ev.axis_value = value
	Input.parse_input_event(ev)


func _watchdog() -> void:
	await get_tree().create_timer(30.0).timeout
	push_error("PAD CHECK TIMEOUT")
	get_tree().quit(1)
