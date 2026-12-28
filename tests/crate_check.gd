extends Node

# Prueba de las cajas: reparto al azar, zonas libres y colisiones pegadas al dibujo.
# Ejecutar: godot --headless --path . res://tests/crate_check.tscn


func _ready() -> void:
	GameState.save_enabled = false
	_watchdog()
	var main = load("res://torre/main.tscn").instantiate()
	add_child(main)
	await get_tree().process_frame
	var player = get_tree().get_first_node_in_group("player")

	# 1) 300 repartos: distintos, sin tapar zonas clave y con paso entre grupos.
	var seen := {}
	var fewest := 99
	for i in 300:
		main._place_crates()
		var rects: Array[Rect2] = main._obstacles
		seen[str(rects)] = true
		fewest = mini(fewest, rects.size())
		for a in rects.size():
			assert(main.CRATE_AREA.encloses(rects[a]))
			for zone in main.CRATE_FREE_ZONES:
				assert(not rects[a].intersects(zone))
			for b in range(a + 1, rects.size()):
				assert(not rects[a].intersects(rects[b].grow(main.CRATE_GAP)))
	print("CAJAS repartos distintos=%d/300, minimo de grupos=%d" % [seen.size(), fewest])
	assert(seen.size() == 300)
	assert(fewest >= main.MIN_CRATE_GROUPS)

	# 2) La union de los dibujos coincide exactamente con el cuerpo fisico.
	var bodies: Array[Rect2] = []
	var drawn := 0.0
	for node in main._crates.get_children():
		if node is StaticBody2D:
			var size: Vector2 = node.get_child(0).shape.size
			bodies.append(Rect2(node.position - size * 0.5, size))
	for node in main._crates.get_children():
		if node is Sprite2D:
			var art := Rect2(node.position, node.region_rect.size)
			drawn += art.get_area()
			assert(bodies.any(func(b: Rect2) -> bool: return b.encloses(art)))
	var solid := 0.0
	for b in bodies:
		solid += b.get_area()
	print("CAJAS area dibujada=%.0f area solida=%.0f" % [drawn, solid])
	assert(is_equal_approx(drawn, solid))

	# 3) El jugador choca justo en el borde por los cuatro lados.
	await _clear_enemies()
	main._clear_crates()
	var crate := Rect2(600, 330, 60, 60)
	main._add_crate_group(crate)
	var mid := crate.get_center()
	var cases := {
		"move_right": Vector2(mid.x - 90, mid.y), "move_left": Vector2(mid.x + 90, mid.y),
		"move_down": Vector2(mid.x, mid.y - 90), "move_up": Vector2(mid.x, mid.y + 90),
	}
	for action in cases:
		player.global_position = cases[action]
		Input.action_press(action)
		await get_tree().create_timer(0.6).timeout
		Input.action_release(action)
		var foot: Vector2 = player.collision.global_position
		var gap: float = foot.distance_to(foot.clamp(crate.position, crate.end)) - 12.0
		print("CAJA frena %s: separacion %.2f px" % [action, gap])
		assert(absf(gap) < 1.0)

	# 4) Los enemigos rodean la caja en lugar de quedarse atascados.
	for kind in ["slime", "goblin"]:
		player.global_position = Vector2(mid.x, mid.y + 110)
		var enemy = main._spawn_enemy(kind, Vector2(mid.x, mid.y - 110))
		var closest := 999.0
		for i in 100:
			await get_tree().create_timer(0.05).timeout
			player.health = 100
			closest = minf(closest, enemy.global_position.distance_to(player.global_position))
		print("CAJA rodeada por %s: distancia minima %.0f" % [kind, closest])
		assert(closest < 70.0)
		await _clear_enemies()

	# 4b) El jefe mas ancho rodea una caja pegada al limite lateral del reparto.
	for x in [main.CRATE_AREA.position.x, main.CRATE_AREA.end.x - 60.0]:
		main._clear_crates()
		main._add_crate_group(Rect2(x, 330, 60, 60))
		# Empieza del lado de la pared para que elija esa esquina.
		var side := -8.0 if x < 640.0 else 8.0
		player.global_position = Vector2(x + 30.0 + side, 500)
		var bestia = main._spawn_enemy("boss", Vector2(x + 30.0 + side, 220), "bestia")
		var lowest := 0.0
		for i in 120:
			await get_tree().create_timer(0.05).timeout
			player.health = 100
			bestia._attack_cd = 9.0
			bestia._extra_cd = 9.0
			lowest = maxf(lowest, bestia.global_position.y)
		print("CAJA junto a la pared x=%.0f: la Bestia llega a y=%.0f" % [x, lowest])
		assert(lowest > 390.0)
		await _clear_enemies()
	main._clear_crates()
	main._add_crate_group(crate)

	# 4c) Las cajas paran los disparos del jugador y de los enemigos.
	const SHOT := preload("res://efectos/projectile.tscn")
	for dir in [Vector2.RIGHT, Vector2.LEFT, Vector2.DOWN, Vector2.UP]:
		for friendly in [true, false]:
			for covered in [true, false]:
				main._clear_crates()
				if covered:
					main._add_crate_group(crate)
				var goal: Vector2 = mid + dir * 75.0
				var victim = player
				if friendly:
					player.global_position = Vector2(640, 600)
					victim = main._spawn_enemy("goblin", goal)
					victim.set_physics_process(false)
				else:
					player.global_position = goal
					player._invuln = 0.0
					player.health = player.max_health
				var before: int = victim.health
				await get_tree().physics_frame
				await get_tree().physics_frame
				var shot = SHOT.instantiate()
				shot.friendly = friendly
				shot.velocity = dir * (720.0 if friendly else 300.0)
				shot.position = mid - dir * 90.0
				main.world.add_child(shot)
				await get_tree().create_timer(0.35 if friendly else 0.7).timeout
				assert((victim.health == before) == covered)
				assert(not is_instance_valid(shot))
				await _clear_enemies()
	print("CAJA para los disparos por los cuatro lados")
	main._clear_crates()
	main._add_crate_group(crate)

	# 5) Un drop que cae sobre la caja sale a un lado.
	main._spawn_pickup("coin", 1, mid)
	var coin = get_tree().get_nodes_in_group("pickups")[-1]
	assert(not crate.has_point(coin.position))

	print("CRATE CHECK OK")
	get_tree().quit()


func _clear_enemies() -> void:
	for e in get_tree().get_nodes_in_group("enemies"):
		e.queue_free()
	await get_tree().process_frame


func _watchdog() -> void:
	await get_tree().create_timer(60.0).timeout
	push_error("CRATE CHECK TIMEOUT")
	get_tree().quit(1)
