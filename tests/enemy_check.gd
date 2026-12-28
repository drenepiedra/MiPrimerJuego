extends Node

# Prueba de los enemigos normales nuevos: ataques, dano y parpadeo del cultista.
# Ejecutar: godot --headless --path . res://tests/enemy_check.tscn

const CASES := [
	{"kind": "slime", "dist": 120.0, "state": "leap"},
	{"kind": "goblin", "dist": 88.0, "state": "slash"},
	{"kind": "mage", "dist": 280.0, "state": "cast"},
	{"kind": "bat", "dist": 190.0, "state": "dive"},
]


func _ready() -> void:
	GameState.save_enabled = false
	_watchdog()
	var main = load("res://torre/main.tscn").instantiate()
	add_child(main)
	main._clear_crates()  # sin cajas al azar: la prueba usa posiciones fijas
	await get_tree().process_frame
	await get_tree().process_frame
	var player = get_tree().get_first_node_in_group("player")

	for c in CASES:
		for e in get_tree().get_nodes_in_group("enemies"):
			e.queue_free()
		for hz in get_tree().get_nodes_in_group("hazards"):
			hz.queue_free()
		for pr in get_tree().get_nodes_in_group("projectiles"):
			pr.queue_free()
		await get_tree().process_frame
		await get_tree().process_frame
		player.global_position = Vector2(640, 400)
		player.health = 100
		player._invuln = 0.0
		var enemy = main._spawn_enemy(c["kind"], player.global_position + Vector2(c["dist"], 0))
		enemy._attack_cd = 0.25
		var saw_dmg := false
		var seen := {}
		var t := 0.0
		while t < 4.5:
			await get_tree().create_timer(0.05).timeout
			t += 0.05
			if not is_instance_valid(enemy) or not enemy.alive:
				break
			seen[enemy._bstate] = true
			if player.health < 100:
				saw_dmg = true
				player.health = 100
		var states: Array = seen.keys()
		print("ENEMIGO %s: daño=%s estados=%s" % [c["kind"], str(saw_dmg), str(states)])
		assert(saw_dmg)
		assert(seen.has(c["state"]))
		if c["kind"] == "mage":
			# Al acercarse demasiado, el cultista se teletransporta por un portal.
			await get_tree().create_timer(0.7).timeout
			player.global_position = enemy.global_position + Vector2(55, 0)
			enemy._extra_cd = 0.0
			var pos0: Vector2 = enemy.global_position
			var blinked := false
			for i in 25:
				await get_tree().create_timer(0.05).timeout
				if player.health < 100:
					player.health = 100
				if enemy.global_position.distance_to(pos0) > 120.0:
					blinked = true
					break
			print("ENEMIGO mage: parpadeo=%s dist=%.0f" % [str(blinked), enemy.global_position.distance_to(pos0)])
			assert(blinked)
		enemy.take_damage(99999, Vector2.ZERO)
		await get_tree().create_timer(0.9).timeout
		assert(not is_instance_valid(enemy) or not enemy.alive)

	# Los 6 jefes siguen teniendo sus hurt_radius (para el hitbox de la espada).
	for floor_num in [5, 10, 15, 20, 25, 30]:
		main.floor_number = floor_num
		main._build_floor()
		main._clear_crates()
		await get_tree().process_frame
		assert(main.boss_enemy != null and main.boss_enemy.hurt_radius > 0.0)
	print("ENEMY CHECK OK")
	get_tree().quit()


func _watchdog() -> void:
	await get_tree().create_timer(60.0).timeout
	push_error("ENEMY CHECK TIMEOUT")
	get_tree().quit(1)
