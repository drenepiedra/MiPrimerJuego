extends Node

# Capturas de los enemigos normales nuevos (reposo, accion y ataques).
# Ejecutar sin --headless: godot --path . res://tests/enemy_shot.tscn

const OUT := "C:/Users/My Pc/AppData/Local/Temp/opencode/"


func _ready() -> void:
	GameState.save_enabled = false
	var main = load("res://torre/main.tscn").instantiate()
	add_child(main)
	await get_tree().create_timer(0.7).timeout
	var player = get_tree().get_first_node_in_group("player")
	main.floor_number = 1
	main._build_floor()
	await get_tree().process_frame
	await get_tree().process_frame
	for e in get_tree().get_nodes_in_group("enemies"):
		e.queue_free()
	await get_tree().process_frame
	await get_tree().process_frame

	# 1) Formacion de reposo.
	var spots := {"slime": Vector2(470, 330), "goblin": Vector2(580, 280), "mage": Vector2(720, 280), "bat": Vector2(830, 340)}
	player.global_position = Vector2(640, 520)
	for key in spots.keys():
		var e = main._spawn_enemy(key, spots[key])
		e.set_physics_process(false)
	await get_tree().create_timer(0.3).timeout
	await _shot("enemy_roster.png")
	print("SHOT enemy_roster")

	# 2) Accion con IA real.
	for e in get_tree().get_nodes_in_group("enemies"):
		e.queue_free()
	await get_tree().process_frame
	await get_tree().process_frame
	player.global_position = Vector2(640, 470)
	player.health = 100
	main._spawn_enemy("slime", Vector2(520, 380))
	main._spawn_enemy("goblin", Vector2(740, 360))
	main._spawn_enemy("mage", Vector2(880, 250))
	main._spawn_enemy("bat", Vector2(360, 260))
	main._spawn_enemy("slime", Vector2(770, 520))
	var t := 0.0
	while t < 2.2:
		await get_tree().create_timer(0.05).timeout
		t += 0.05
		if player.health < 55:
			player.health = 100
	player.health = 100
	await _shot("enemy_action.png")
	print("SHOT enemy_action")

	# 3) Ataque de cada enemigo.
	for key in ["slime", "goblin", "mage", "bat"]:
		for e in get_tree().get_nodes_in_group("enemies"):
			e.queue_free()
		await get_tree().process_frame
		await get_tree().process_frame
		player.global_position = Vector2(640, 400)
		player.health = 100
		player._invuln = 0.0
		var e = main._spawn_enemy(key, Vector2(640, 290))
		e._attack_cd = 0.15
		var waited := 0.0
		while waited < 3.0:
			await get_tree().create_timer(0.03).timeout
			waited += 0.03
			if not is_instance_valid(e) or not e.alive:
				break
			if player.health < 55:
				player.health = 100
			if key == "slime" and e._bstate == "leap" and e._btimer <= 0.26:
				break
			if key == "goblin" and e._bstate == "slash" and e._btimer <= 0.15:
				break
			if key == "mage" and e._bstate == "cast" and e._btimer <= 0.3:
				break
			if key == "bat" and e._bstate == "dive" and e._btimer <= 0.22:
				break
		await _shot("enemy_attack_%s.png" % key)
		print("SHOT enemy_attack_%s state=%s" % [key, e._bstate])
	get_tree().quit()


func _shot(file_name: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(OUT + file_name)
