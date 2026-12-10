extends SceneTree

# Prueba automática del bucle principal: combate, puerta, subida de piso,
# aparición de boss y muerte/renacimiento. Ejecutar con:
# godot --headless --path . --script res://tests/smoke.gd


func _initialize() -> void:
	var main = load("res://main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	await process_frame

	var enemies := get_nodes_in_group("enemies")
	print("TEST enemigos piso 1: ", enemies.size())
	assert(enemies.size() == 4)

	var player = get_first_node_in_group("player")
	var victim = enemies[0]
	victim.global_position = player.global_position + Vector2(60, 0)
	player.target = victim
	var hp_before: int = victim.health
	player._attack()
	await process_frame
	print("TEST espadazo: ", hp_before, " -> ", victim.health)
	assert(victim.health < hp_before)

	for e in get_nodes_in_group("enemies"):
		if e.alive:
			e.take_damage(9999, Vector2.ZERO)
	await process_frame
	await process_frame
	print("TEST puerta abierta: ", main.door_open, " | monedas: ", main.coins)
	assert(main.door_open)

	main._try_ascend()
	await create_timer(0.9).timeout
	print("TEST piso tras subir: ", main.floor_number)
	assert(main.floor_number == 2)

	main.floor_number = 5
	main._build_floor()
	await process_frame
	print("TEST boss presente: ", main.boss_enemy != null, " | vida: ", main.boss_enemy.max_health)
	assert(main.boss_enemy != null)
	assert(main.boss_enemy.max_health > 200)

	for e in get_nodes_in_group("enemies"):
		if e.alive:
			e.take_damage(99999, Vector2.ZERO)
	await process_frame
	await process_frame
	assert(main.door_open)

	var coins_before: int = main.coins
	player.health = 10
	player._invuln = 0.0
	player.take_damage(999, player.global_position + Vector2(10, 0))
	await create_timer(2.2).timeout
	print("TEST revivido: ", not player.dead, " | vida: ", player.health, " | monedas: ", coins_before, " -> ", main.coins)
	assert(not player.dead)
	assert(player.health == player.max_health)

	print("SMOKE TEST OK")
	quit(0)
