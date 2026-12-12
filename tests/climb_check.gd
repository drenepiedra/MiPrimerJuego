extends Node

# Comprueba que el jugador puede subir la rampa caminando (sin teletransporte)
# y que la puerta se abre al matar a todos. Ejecutar:
# godot --headless --path . res://tests/climb_check.tscn


func _ready() -> void:
	GameState.save_enabled = false
	var main = load("res://main.tscn").instantiate()
	add_child(main)
	await get_tree().process_frame
	await get_tree().process_frame

	var player = get_tree().get_first_node_in_group("player")

	# Quitar enemigos sin emitir "died" para que la puerta siga cerrada.
	for e in get_tree().get_nodes_in_group("enemies"):
		e.queue_free()
	await get_tree().process_frame
	await get_tree().process_frame
	print("Puerta cerrada: ", not main.door_open)

	player.global_position = Vector2(860, 560)
	await get_tree().create_timer(0.2).timeout
	var start_y: float = player.global_position.y

	Input.action_press("move_right")
	await get_tree().create_timer(1.6).timeout
	Input.action_release("move_right")

	print("SUBIDA: x=%.1f y=%.1f (inicio y=%.1f) suelo=%s" % [
		player.global_position.x, player.global_position.y, start_y, player.is_on_floor()
	])
	var ok: bool = player.global_position.x > 1010.0 and player.global_position.y < 540.0
	print("RAMPA OK: ", ok)

	main._check_floor_clear()
	await get_tree().process_frame
	print("Puerta abierta tras limpiar: ", main.door_open)
	print("CLIMB TEST ", "OK" if ok and bool(main.door_open) else "FAIL")
	get_tree().quit()
