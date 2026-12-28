extends Node

# Capturas del modo cenital: arena, muros, puerta, enemigos y 6 jefes.
# Ejecutar sin --headless: godot --path . res://tests/verify_fix.tscn

const OUT := "C:/Users/My Pc/AppData/Local/Temp/opencode/"


func _ready() -> void:
	GameState.save_enabled = false
	var main = load("res://torre/main.tscn").instantiate()
	add_child(main)
	await get_tree().create_timer(1.0).timeout

	var player = get_tree().get_first_node_in_group("player")
	print("JUGADOR pos=", player.global_position, " anim=", player.sprite.animation)
	main._spawn_enemy("slime", Vector2(780, 430))
	main._spawn_enemy("mage", Vector2(930, 340))
	main._spawn_pickup("coin", 3, Vector2(520, 430))
	main._spawn_pickup("potion", 25, Vector2(580, 430))
	await get_tree().create_timer(0.6).timeout
	await _shot("td_piso1.png")
	print("CAPTURA piso 1")

	for f in [5, 10, 15, 20, 25, 30]:
		main.floor_number = f
		main._build_floor()
		await get_tree().create_timer(0.7).timeout
		var boss = main.boss_enemy
		print("BOSS piso %d: %s (%s)" % [f, boss.boss_kind, boss.display_name])
		await _shot("td_boss_%d.png" % f)

	main.floor_number = 1
	main._build_floor()
	await get_tree().create_timer(0.3).timeout
	for e in get_tree().get_nodes_in_group("enemies"):
		if e.alive:
			e.take_damage(9999, Vector2.ZERO)
	await get_tree().create_timer(0.7).timeout
	player.global_position = Vector2(640, 130)
	await get_tree().create_timer(0.3).timeout
	print("PUERTA abierta=", main.door_open)
	await _shot("td_puerta.png")
	get_tree().quit()


func _shot(file_name: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(OUT + file_name)
