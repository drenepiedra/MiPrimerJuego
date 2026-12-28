extends Node

# Prueba del hitbox de la espada y de las colisiones sin empuje.
# Ejecutar: godot --headless --path . res://tests/combat_check.tscn

func _ready() -> void:
	GameState.save_enabled = false
	_watchdog()
	var main = load("res://torre/main.tscn").instantiate()
	add_child(main)
	main._clear_crates()  # sin cajas al azar: la prueba usa posiciones fijas
	await get_tree().process_frame
	await get_tree().process_frame
	var player = get_tree().get_first_node_in_group("player")
	for e in get_tree().get_nodes_in_group("enemies"):
		e.queue_free()
	await get_tree().process_frame

	player.global_position = Vector2(640, 360)
	player._using_pad = true
	player._facing = "side"
	player._side_sign = 1.0
	player.set_weapon("sword")
	player.target = null

	# 1) Enemigo lejano (120 px) fuera del alcance real de la espada.
	var far = main._spawn_enemy("goblin", player.global_position + Vector2(120, 0))
	far.set_physics_process(false)
	await get_tree().process_frame
	var hp_far: int = far.health
	player._attack_cd = 0.0
	player._attack()
	await get_tree().create_timer(0.05).timeout
	print("HITBOX lejano 120px: vida %d -> %d" % [hp_far, far.health])
	assert(far.health == hp_far)
	far.queue_free()
	await get_tree().process_frame

	# 2) Enemigo detras (60 px) no recibe el tajo.
	var back = main._spawn_enemy("goblin", player.global_position + Vector2(-60, 0))
	back.set_physics_process(false)
	await get_tree().process_frame
	var hp_back: int = back.health
	player._attack_cd = 0.0
	player._attack()
	await get_tree().create_timer(0.05).timeout
	print("HITBOX detras 60px: vida %d -> %d" % [hp_back, back.health])
	assert(back.health == hp_back)
	back.queue_free()
	await get_tree().process_frame

	# 3) Enemigo cerca al frente (64 px) si recibe y NO es empujado.
	var near = main._spawn_enemy("slime", player.global_position + Vector2(64, 0))
	near.set_physics_process(false)
	await get_tree().process_frame
	var near_pos: Vector2 = near.global_position
	var hp_near: int = near.health
	player._attack_cd = 0.0
	player._attack()
	await get_tree().create_timer(0.05).timeout
	print("HITBOX frente 64px: vida %d -> %d" % [hp_near, near.health])
	assert(near.health < hp_near)
	assert(near.global_position.distance_to(near_pos) < 0.5)
	near.queue_free()
	await get_tree().process_frame

	# 4) Capas fisicas: el mundo (muros) en capa 4; jugador y enemigos no chocan entre si.
	assert(player.collision_mask == 4)
	var test_enemy = main._spawn_enemy("slime", Vector2(700, 360))
	test_enemy.set_physics_process(false)
	await get_tree().process_frame
	assert(test_enemy.collision_mask == 4)
	for c in main.world.get_children():
		if c is StaticBody2D:
			assert(c.collision_layer == 4)
	print("COLISIONES mundo capa 4, jugador mask=%d, enemigo mask=%d" % [player.collision_mask, test_enemy.collision_mask])

	# 5) El jugador atraviesa al enemigo (no lo empuja ni se bloquea).
	player.global_position = Vector2(640, 360)
	Input.action_press("move_right")
	await get_tree().create_timer(0.45).timeout
	Input.action_release("move_right")
	print("PASO a traves del enemigo: x 640 -> %.1f (enemigo en 700)" % player.global_position.x)
	assert(player.global_position.x > 720.0)
	test_enemy.queue_free()
	await get_tree().process_frame

	# 6) Los muros siguen bloqueando.
	player.global_position = Vector2(70, 360)
	Input.action_press("move_left")
	await get_tree().create_timer(0.4).timeout
	Input.action_release("move_left")
	print("MURO bloquea: x=%.1f" % player.global_position.x)
	assert(player.global_position.x >= 60.0)

	print("COMBAT CHECK OK")
	get_tree().quit()


func _watchdog() -> void:
	await get_tree().create_timer(30.0).timeout
	push_error("COMBAT CHECK TIMEOUT")
	get_tree().quit(1)
