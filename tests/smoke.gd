extends Node

# Prueba automatica del bucle principal: combate, puerta, subida de piso por
# la puerta, jefes variados, drops y muerte/renacimiento. Ejecutar con:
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
	var expected := {5: "slime_king", 10: "boar", 15: "knight", 20: "bee"}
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

	# El rey slime debe saltar y golpear
	main.floor_number = 5
	main._build_floor()
	await get_tree().process_frame
	var king = main.boss_enemy
	_isolate(main, king)
	king.global_position = player.global_position + Vector2(80, 0)
	player.health = 100
	player._invuln = 0.0
	await get_tree().create_timer(3.6).timeout
	print("TEST rey slime ataca: vida jugador=", player.health, " estado=", king._bstate)
	assert(player.health < 100)

	# El caballero oscuro debe atacar cuerpo a cuerpo
	main.floor_number = 15
	main._build_floor()
	await get_tree().process_frame
	var knight = main.boss_enemy
	_isolate(main, knight)
	knight.global_position = player.global_position + Vector2(72, 0)
	player.health = 100
	player._invuln = 0.0
	await get_tree().create_timer(2.4).timeout
	print("TEST caballero ataca: vida jugador=", player.health)
	assert(player.health < 100)

	# La reina abeja debe picar en picado
	main.floor_number = 20
	main._build_floor()
	await get_tree().process_frame
	var bee = main.boss_enemy
	_isolate(main, bee)
	bee.global_position = player.global_position + Vector2(120, -80)
	player.health = 100
	player._invuln = 0.0
	await get_tree().create_timer(2.8).timeout
	print("TEST abeja ataca: vida jugador=", player.health, " estado=", bee._bstate)
	assert(player.health < 100)

	# Drops: moneda y poción
	main.floor_number = 1
	main._build_floor()
	await get_tree().process_frame
	for e in get_tree().get_nodes_in_group("enemies"):
		e.queue_free()
	await get_tree().process_frame

	player.global_position = Vector2(300, 560)
	await get_tree().create_timer(0.4).timeout
	var coins_before_drop: int = main.coins
	main._spawn_pickup("coin", 5, player.global_position)
	await get_tree().create_timer(0.9).timeout
	print("TEST drop moneda: ", coins_before_drop, " -> ", main.coins)
	assert(main.coins == coins_before_drop + 5)

	player.health = 50
	main._spawn_pickup("potion", 25, player.global_position)
	await get_tree().create_timer(0.9).timeout
	print("TEST drop poción: vida=", player.health)
	assert(player.health > 50)

	for e in get_tree().get_nodes_in_group("enemies"):
		if e.alive:
			e.take_damage(99999, Vector2.ZERO)
	await get_tree().process_frame
	await get_tree().process_frame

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


func _isolate(main, keep) -> void:
	for e in get_tree().get_nodes_in_group("enemies"):
		if e != keep:
			e.queue_free()
