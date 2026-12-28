extends Node

# Capturas de los 6 jefes nuevos y de sus ataques.
# Ejecutar sin --headless: godot --path . res://tests/boss_shot.tscn

const OUT := "C:/Users/My Pc/AppData/Local/Temp/opencode/"
const KEYS := ["espectro", "bestia", "luna", "esqueleto", "angel", "golem"]
const SPOTS := [Vector2(230, 260), Vector2(500, 250), Vector2(760, 260), Vector2(1000, 260), Vector2(340, 480), Vector2(920, 480)]


func _ready() -> void:
	GameState.save_enabled = false
	var main = load("res://torre/main.tscn").instantiate()
	add_child(main)
	await get_tree().create_timer(0.8).timeout
	var player = get_tree().get_first_node_in_group("player")

	# 1) Formación con los 6 jefes.
	main.floor_number = 1
	main._build_floor()
	await get_tree().process_frame
	await get_tree().process_frame
	for e in get_tree().get_nodes_in_group("enemies"):
		e.queue_free()
	await get_tree().process_frame
	await get_tree().process_frame
	for i in KEYS.size():
		var b = main._spawn_enemy("boss", SPOTS[i], KEYS[i], 0)
		b._attack_cd = 99.0
	player.global_position = Vector2(640, 610)
	await get_tree().create_timer(0.4).timeout
	await _shot("boss_roster.png")
	print("SHOT roster")

	for f in [5, 10, 15, 20, 25, 30]:
		main.floor_number = f
		main._build_floor()
		await get_tree().create_timer(0.45).timeout
		var boss = main.boss_enemy
		var key: String = boss.boss_kind
		player.health = 100
		player._invuln = 0.0
		player.global_position = Vector2(640, 330)
		boss.global_position = Vector2(640, 190)
		boss._attack_cd = 0.2
		await _capture_boss(key, boss, player)
		player.health = 100
		await _shot("boss_shot_%s.png" % key)
		print("SHOT %s state=%s hazards=%d proj=%d" % [key, boss._bstate, get_tree().get_nodes_in_group("hazards").size(), get_tree().get_nodes_in_group("projectiles").size()])
	get_tree().quit()


func _capture_boss(key: String, boss, player) -> void:
	match key:
		"espectro":
			# Momento del portal de entrada.
			if await _wait_for(func() -> bool: return boss._bstate == "portal_in" and boss._btimer <= 0.24, 4.0):
				await _shot("boss_shot_espectro_portal.png")
			if await _wait_for(func() -> bool: return boss._bstate == "burst" and boss._btimer <= 0.36, 4.0):
				await _shot("boss_shot_espectro_burst.png")
		"bestia":
			await _wait_for(func() -> bool: return get_tree().get_nodes_in_group("hazards").size() >= 4 or boss._bstate == "fissure", 4.0)
			await get_tree().create_timer(0.35).timeout
			await _shot("boss_shot_bestia_telegraph.png")
			await get_tree().create_timer(0.36).timeout
			await _shot("boss_shot_bestia_fire.png")
			await get_tree().create_timer(0.42).timeout
		"luna":
			await _wait_for(func() -> bool: return get_tree().get_nodes_in_group("hazards").size() >= 12, 5.0)
			await get_tree().create_timer(0.2).timeout
		"esqueleto":
			if await _wait_for(func() -> bool: return boss._bstate == "spin" and boss._btimer <= 0.42, 4.0):
				await _shot("boss_shot_esqueleto_spin.png")
			var td := 0.0
			while td < 4.5:
				await get_tree().create_timer(0.03).timeout
				td += 0.03
				if not is_instance_valid(boss) or not boss.alive:
					break
				if boss._bstate == "chase" or boss._bstate == "dash_windup":
					player.global_position = (boss.global_position + Vector2(0, 215)).clamp(Vector2(140, 140), Vector2(1140, 590))
				if boss._bstate == "dash" and boss._btimer <= 0.22:
					break
			await _shot("boss_shot_esqueleto_dash.png")
		"angel":
			await _wait_for(func() -> bool: return get_tree().get_nodes_in_group("hazards").size() >= 5, 4.0)
			await get_tree().create_timer(0.3).timeout
			await _shot("boss_shot_angel_first.png")
			await get_tree().create_timer(0.42).timeout
		"golem":
			await _wait_for(func() -> bool: return get_tree().get_nodes_in_group("hazards").size() > 0, 4.0)
			await get_tree().create_timer(0.2).timeout
			await _shot("boss_shot_golem_telegraph.png")
			await get_tree().create_timer(0.72).timeout


func _wait_for(cond: Callable, timeout: float) -> bool:
	var t := 0.0
	while t < timeout:
		if cond.call():
			return true
		await get_tree().create_timer(0.03).timeout
		t += 0.03
		var player = get_tree().get_first_node_in_group("player")
		if is_instance_valid(player) and player.health < 55:
			player.health = 100
	return false


func _shot(file_name: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(OUT + file_name)
