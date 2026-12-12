extends Node

# Verificacion visual: altura de personajes, pared, slime, drops y jefes.
# Ejecutar sin --headless: godot --path . res://tests/verify_fix.tscn

const OUT := "C:/Users/My Pc/AppData/Local/Temp/opencode/"


func _ready() -> void:
	GameState.save_enabled = false
	var main = load("res://main.tscn").instantiate()
	add_child(main)
	await get_tree().create_timer(1.0).timeout

	var player = get_tree().get_first_node_in_group("player")
	print("JUGADOR y=", player.global_position.y, " sprite.y=", player.sprite.position.y,
		" suelo=", player.is_on_floor(), " anim=", player.sprite.animation)
	var slime = main._spawn_enemy("slime", 620.0)
	await get_tree().create_timer(0.6).timeout
	print("SLIME y=", slime.global_position.y, " sprite.y=", slime.sprite.position.y,
		" suelo=", slime.is_on_floor(), " anim=", slime.sprite.animation,
		" frames=", slime.sprite.sprite_frames.get_frame_count("walk"))

	# Drops de ejemplo
	main._spawn_pickup("coin", 3, Vector2(500, 560))
	main._spawn_pickup("potion", 25, Vector2(560, 560))
	await _shot("fix_piso1.png")
	print("CAPTURA piso 1")

	slime.take_damage(10, Vector2(-1, 0))
	await get_tree().create_timer(0.12).timeout
	print("SLIME anim tras golpe=", slime.sprite.animation, " frame=", slime.sprite.frame)
	await _shot("fix_slime_hit.png")

	slime.take_damage(999, Vector2(-1, 0))
	await get_tree().create_timer(0.25).timeout
	print("SLIME anim muerte=", slime.sprite.animation, " frame=", slime.sprite.frame)
	await _shot("fix_slime_dead.png")

	# Jefes variados por piso
	var floors := [5, 10, 15, 20]
	for f in floors:
		main.floor_number = f
		main._build_floor()
		await get_tree().create_timer(0.8).timeout
		var boss = main.boss_enemy
		print("BOSS piso %d: %s (%s) y=%0.1f suelo=%s" % [
			f, boss.boss_kind, boss.display_name, boss.global_position.y, boss.is_on_floor()
		])
		await _shot("fix_boss_piso%d.png" % f)

	# Ataque del jabali (piso 10): capturar la embestida
	main.floor_number = 10
	main._build_floor()
	await get_tree().create_timer(0.8).timeout
	var boar = main.boss_enemy
	boar.global_position = player.global_position + Vector2(200, 0)
	await get_tree().create_timer(1.6).timeout
	print("BOAR estado=", boar._bstate)
	await _shot("fix_boar_charge.png")

	# Salida abierta en el piso 1
	main.floor_number = 1
	main._build_floor()
	await get_tree().create_timer(0.3).timeout
	for e in get_tree().get_nodes_in_group("enemies"):
		if e.alive:
			e.take_damage(9999, Vector2.ZERO)
	await get_tree().create_timer(0.7).timeout
	player.global_position = Vector2(1040, 490)
	await get_tree().create_timer(0.2).timeout
	print("PUERTA abierta=", main.door_open)
	await _shot("fix_salida_abierta.png")
	get_tree().quit()


func _shot(file_name: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(OUT + file_name)
