extends Node

# Comprueba que enemigos anchos (jabali) y slimes suben la rampa sin trabarse.
# Ejecutar: godot --headless --path . res://tests/stair_check.tscn


func _ready() -> void:
	GameState.save_enabled = false
	var main = load("res://main.tscn").instantiate()
	add_child(main)
	await get_tree().process_frame
	await get_tree().process_frame

	for e in get_tree().get_nodes_in_group("enemies"):
		e.queue_free()
	await get_tree().process_frame
	await get_tree().process_frame

	var player = get_tree().get_first_node_in_group("player")
	player.global_position = Vector2(1100, 490)
	await get_tree().create_timer(0.2).timeout

	var boar = main._spawn_enemy("boar", 860.0)
	await get_tree().create_timer(4.0).timeout
	print("JABALI en rampa: x=%.1f y=%.1f suelo=%s" % [
		boar.global_position.x, boar.global_position.y, boar.is_on_floor()
	])
	var boar_ok: bool = boar.global_position.x > 1000.0 and boar.global_position.y < 545.0
	boar.queue_free()
	await get_tree().process_frame

	var slime = main._spawn_enemy("slime", 860.0)
	await get_tree().create_timer(5.0).timeout
	print("SLIME en rampa: x=%.1f y=%.1f suelo=%s" % [
		slime.global_position.x, slime.global_position.y, slime.is_on_floor()
	])
	var slime_ok: bool = slime.global_position.x > 1000.0 and slime.global_position.y < 545.0

	print("STAIR TEST ", "OK" if boar_ok and slime_ok else "FAIL")
	get_tree().quit()
