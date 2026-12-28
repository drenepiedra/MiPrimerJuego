extends Node

# Prueba de los ataques de los 6 jefes nuevos:
# Espectro (portales + teletransporte + abanico), Bestia (grietas de fuego y
# bolas de fuego caóticas), Luna (muchos charcos tóxicos), Esqueleto (giros y
# embestidas con guadaña), Ángel (vuelo + lluvia de espadas de luz) y Gólem
# (erupción de cristales más grande y rápida).
# Ejecutar: godot --headless --path . res://tests/boss_check.tscn

const CASES := {5: "espectro", 10: "bestia", 15: "luna", 20: "esqueleto", 25: "angel", 30: "golem"}


func _ready() -> void:
	GameState.save_enabled = false
	_watchdog()
	var main = load("res://torre/main.tscn").instantiate()
	add_child(main)
	main._clear_crates()  # sin cajas al azar: la prueba usa posiciones fijas
	await get_tree().process_frame
	await get_tree().process_frame
	var player = get_tree().get_first_node_in_group("player")

	for floor_num in CASES.keys():
		var key: String = CASES[floor_num]
		main.floor_number = floor_num
		main._build_floor()
		main._clear_crates()
		await get_tree().process_frame
		await get_tree().process_frame
		var boss = main.boss_enemy
		assert(boss != null and boss.boss_kind == key)

		player.health = 100
		player._invuln = 0.0
		player.global_position = Vector2(640, 320)
		boss.global_position = Vector2(640, 190)
		boss._attack_cd = 0.35
		var start_boss: Vector2 = boss.global_position

		var saw_damage := false
		var saw_proj := false
		var saw_hazard := false
		var max_hazards := 0
		var max_proj := 0
		var max_move := 0.0
		var bestia_recovered := false
		var seen := {}
		var t := 0.0
		while t < 7.0:
			await get_tree().create_timer(0.05).timeout
			t += 0.05
			if not is_instance_valid(boss) or not boss.alive:
				break
			seen[boss._bstate] = true
			if seen.has("fissure") and (boss._bstate == "recover" or boss._bstate == "chase"):
				bestia_recovered = true
			var pn: int = get_tree().get_nodes_in_group("projectiles").size()
			var hn: int = get_tree().get_nodes_in_group("hazards").size()
			if pn > 0:
				saw_proj = true
			if hn > 0:
				saw_hazard = true
			max_proj = maxi(max_proj, pn)
			max_hazards = maxi(max_hazards, hn)
			max_move = maxf(max_move, boss.global_position.distance_to(start_boss))
			if key == "esqueleto" and not seen.has("dash") and boss._bstate == "chase":
				if player.global_position.distance_to(boss.global_position) < 155.0:
					var away: Vector2 = (boss.global_position + Vector2(0, 218)).clamp(Vector2(120, 120), Vector2(1160, 620))
					player.global_position = away
			if player.health < 100:
				saw_damage = true
				player.health = 100
		var states: Array = seen.keys()
		print("BOSS %s (piso %d): daño=%s proj=%d hazards=%d mov=%.0f estados=%s" % [key, floor_num, str(saw_damage), max_proj, max_hazards, max_move, str(states)])
		assert(saw_damage)
		match key:
			"espectro":
				assert(seen.has("portal_in") and seen.has("vanished") and seen.has("burst"))
				assert(saw_proj)
			"bestia":
				assert(seen.has("slam_windup") and seen.has("fissure") and seen.has("recover"))
				assert(bestia_recovered)
				assert(saw_hazard and saw_proj and max_proj >= 10)
			"luna":
				assert(max_hazards >= 9)
			"esqueleto":
				assert(seen.has("spin") or seen.has("dash"))
				assert(seen.has("spin") and seen.has("dash"))
			"angel":
				assert(seen.has("cast"))
				assert(saw_hazard)
				assert(not saw_proj)
				assert(max_move > 120.0)
			"golem":
				assert(saw_hazard and max_hazards >= 5)
		boss.take_damage(99999, Vector2.ZERO)
		await get_tree().create_timer(1.3).timeout
		assert(get_tree().get_nodes_in_group("hazards").size() == 0)
		assert(get_tree().get_nodes_in_group("projectiles").size() == 0)

	print("BOSS CHECK OK")
	get_tree().quit()


func _watchdog() -> void:
	await get_tree().create_timer(95.0).timeout
	push_error("BOSS CHECK TIMEOUT")
	get_tree().quit(1)
