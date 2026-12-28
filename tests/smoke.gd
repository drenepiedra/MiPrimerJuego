extends Node

# Prueba del modo cenital: movimiento 8 direcciones, muros, espada, shuriken,
# enemigo a distancia, 6 jefes, puerta arriba, drops y muerte.
# Ejecutar: godot --headless --path . res://tests/smoke.tscn


func _ready() -> void:
	GameState.save_enabled = false
	var main = load("res://torre/main.tscn").instantiate()
	add_child(main)
	main._clear_crates()  # sin cajas al azar: la prueba usa posiciones fijas
	await get_tree().process_frame
	await get_tree().process_frame

	var player = get_tree().get_first_node_in_group("player")
	var enemies := get_tree().get_nodes_in_group("enemies")
	print("TEST enemigos piso 1: ", enemies.size())
	assert(enemies.size() == 4)

	# Movimiento en X e Y
	var start: Vector2 = player.global_position
	Input.action_press("move_right")
	await get_tree().create_timer(0.4).timeout
	Input.action_release("move_right")
	print("TEST mover derecha: x %.1f -> %.1f" % [start.x, player.global_position.x])
	assert(player.global_position.x > start.x + 20.0)

	var mid_y: float = player.global_position.y
	Input.action_press("move_up")
	await get_tree().create_timer(0.4).timeout
	Input.action_release("move_up")
	print("TEST mover arriba: y %.1f -> %.1f" % [mid_y, player.global_position.y])
	assert(player.global_position.y < mid_y - 20.0)

	# Muro izquierdo
	player.global_position = Vector2(70, 400)
	Input.action_press("move_left")
	await get_tree().create_timer(0.6).timeout
	Input.action_release("move_left")
	print("TEST muro izquierdo: x=", player.global_position.x)
	assert(player.global_position.x >= 60.0)

	# Espada
	var slime = main._spawn_enemy("slime", player.global_position + Vector2(62, 0))
	await get_tree().process_frame
	player.target = slime
	player.set_weapon("sword")
	var hp0: int = slime.health
	player._attack()
	await get_tree().create_timer(0.3).timeout
	print("TEST espada: ", hp0, " -> ", slime.health)
	assert(slime.health < hp0)
	slime.take_damage(9999, Vector2.ZERO)
	await get_tree().process_frame

	# Shuriken
	for e in get_tree().get_nodes_in_group("enemies"):
		e.queue_free()
	await get_tree().process_frame
	var victim = main._spawn_enemy("slime", player.global_position + Vector2(190, 0))
	await get_tree().process_frame
	player.target = victim
	player.set_weapon("shuriken")
	player._attack_cd = 0.0
	var hp1: int = victim.health
	player._attack()
	await get_tree().create_timer(0.7).timeout
	print("TEST shuriken: ", hp1, " -> ", victim.health)
	assert(victim.health < hp1)
	victim.take_damage(9999, Vector2.ZERO)
	await get_tree().process_frame

	# Enemigo a distancia (mago)
	for e in get_tree().get_nodes_in_group("enemies"):
		e.queue_free()
	await get_tree().process_frame
	var mage = main._spawn_enemy("mage", player.global_position + Vector2(280, 0))
	player.health = 100
	player._invuln = 0.0
	await get_tree().create_timer(3.0).timeout
	print("TEST mago a distancia: vida jugador=", player.health)
	assert(player.health < 100)
	mage.take_damage(9999, Vector2.ZERO)
	await get_tree().process_frame

	# Jefes
	var expected := {5: "espectro", 10: "bestia", 15: "luna", 20: "esqueleto", 25: "angel", 30: "golem"}
	for floor_num in expected.keys():
		main.floor_number = floor_num
		main._build_floor()
		main._clear_crates()
		await get_tree().process_frame
		var b = main.boss_enemy
		var living_bosses := 0
		for e in get_tree().get_nodes_in_group("enemies"):
			if e.alive:
				living_bosses += 1
		print("TEST boss piso %d: %s (%s) vida %d enemigos %d" % [floor_num, b.boss_kind, b.display_name, b.max_health, living_bosses])
		assert(b != null)
		assert(b.boss_kind == expected[floor_num])
		assert(b.is_boss)
		assert(living_bosses == 1)

	# Puerta arriba
	main.floor_number = 1
	main._build_floor()
	main._clear_crates()
	await get_tree().process_frame
	for e in get_tree().get_nodes_in_group("enemies"):
		if e.alive:
			e.take_damage(99999, Vector2.ZERO)
	await get_tree().process_frame
	await get_tree().process_frame
	print("TEST puerta abierta: ", main.door_open)
	assert(main.door_open)
	player.global_position = Vector2(640, 90)
	await get_tree().create_timer(1.2).timeout
	print("TEST piso tras cruzar la puerta: ", main.floor_number)
	assert(main.floor_number == 2)

	# Drops
	main.floor_number = 1
	main._build_floor()
	main._clear_crates()
	await get_tree().process_frame
	for e in get_tree().get_nodes_in_group("enemies"):
		e.queue_free()
	await get_tree().process_frame
	player.global_position = Vector2(600, 360)
	await get_tree().create_timer(0.3).timeout
	var coins0: int = main.coins
	main._spawn_pickup("coin", 5, player.global_position)
	await get_tree().create_timer(0.8).timeout
	print("TEST drop moneda: ", coins0, " -> ", main.coins)
	assert(main.coins == coins0 + 5)

	player.health = 50
	main._spawn_pickup("potion", 25, player.global_position)
	await get_tree().create_timer(0.8).timeout
	print("TEST drop poción: vida=", player.health)
	assert(player.health > 50)

	# Muerte / renacimiento
	player.health = 10
	player._invuln = 0.0
	player.take_damage(999, player.global_position + Vector2(10, 0))
	await get_tree().create_timer(2.2).timeout
	print("TEST revivido: ", not player.dead, " vida=", player.health)
	assert(not player.dead)
	assert(player.health == player.max_health)

	print("SMOKE TEST OK")
	get_tree().quit()
