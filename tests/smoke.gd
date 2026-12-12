extends Node

# Prueba automatica del bucle principal: combate, puerta, subida de piso por
# la puerta, jefes variados y muerte/renacimiento. Ejecutar con:
# godot --headless --path . res://tests/smoke.tscn


func _ready() -> void:
	GameState.save_enabled = false
	var main = load("res://main.tscn").instantiate()
	add_child(main)
	await get_tree().process_frame
	await get_tree().process_frame

	var enemies := get_tree().get_nodes_in_group("enemies")
	print("TEST enemigos piso 1: ", enemies.size())
	assert(enemies.size() == 4)

	var player = get_tree().get_first_node_in_group("player")
	var victim = enemies[0]
	victim.global_position = player.global_position + Vector2(60, 0)
	player.target = victim
	var hp_before: int = victim.health
	player._attack()
	await get_tree().process_frame
	print("TEST espadazo: ", hp_before, " -> ", victim.health)
	assert(victim.health < hp_before)

	for e in get_tree().get_nodes_in_group("enemies"):
		if e.alive:
			e.take_damage(9999, Vector2.ZERO)
	await get_tree().process_frame
	await get_tree().process_frame
	print("TEST puerta abierta: ", main.door_open, " | monedas: ", main.coins)
	assert(main.door_open)

	# Entrar caminando en la puerta (Area2D) en vez de pulsar R
	player.global_position = Vector2(1145, 490)
	await get_tree().create_timer(1.0).timeout
	print("TEST piso tras cruzar la puerta: ", main.floor_number)
	assert(main.floor_number == 2)

	# Jefes distintos segun el piso
	var expected := {5: "golem", 10: "boar", 15: "snail", 20: "bee"}
	for floor_num in expected.keys():
		main.floor_number = floor_num
		main._build_floor()
		await get_tree().process_frame
		var b = main.boss_enemy
		print("TEST boss piso %d: %s (%s) vida %d" % [floor_num, b.boss_kind, b.display_name, b.max_health])
		assert(b != null)
		assert(b.boss_kind == expected[floor_num])
		assert(b.max_health > 200)
		assert(b.is_boss)

	# El golem debe acercarse mirando al jugador y atacar
	main.floor_number = 5
	main._build_floor()
	await get_tree().process_frame
	var golem = main.boss_enemy
	for e in get_tree().get_nodes_in_group("enemies"):
		if e != golem:
			e.queue_free()
	golem.global_position = player.global_position + Vector2(100, 0)
	player.health = 100
	player._invuln = 0.0
	await get_tree().create_timer(2.6).timeout
	print("TEST golem ataca: vida jugador=", player.health, " flip_h=", golem.sprite.flip_h)
	assert(player.health < 100)

	# La reina abeja debe picar en picado
	main.floor_number = 20
	main._build_floor()
	await get_tree().process_frame
	var bee = main.boss_enemy
	for e in get_tree().get_nodes_in_group("enemies"):
		if e != bee:
			e.queue_free()
	bee.global_position = player.global_position + Vector2(120, -80)
	player.health = 100
	player._invuln = 0.0
	await get_tree().create_timer(2.8).timeout
	print("TEST abeja ataca: vida jugador=", player.health, " estado=", bee._bstate)
	assert(player.health < 100)

	for e in get_tree().get_nodes_in_group("enemies"):
		if e.alive:
			e.take_damage(99999, Vector2.ZERO)
	await get_tree().process_frame
	await get_tree().process_frame
	assert(main.door_open)

	var coins_before: int = main.coins
	player.health = 10
	player._invuln = 0.0
	player.take_damage(999, player.global_position + Vector2(10, 0))
	await get_tree().create_timer(2.2).timeout
	print("TEST revivido: ", not player.dead, " | vida: ", player.health, " | monedas: ", coins_before, " -> ", main.coins)
	assert(not player.dead)
	assert(player.health == player.max_health)

	print("SMOKE TEST OK")
	get_tree().quit()
