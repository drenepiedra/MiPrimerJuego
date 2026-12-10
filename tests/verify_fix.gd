extends SceneTree

# Verificacion visual de los arreglos: altura de personajes, pared, y
# animaciones de caracol (esconderse/morir) y boss (ataque).
# Ejecutar sin --headless:
# godot --path . --script res://tests/verify_fix.gd

const OUT := "C:/Users/My Pc/AppData/Local/Temp/opencode/"


func _initialize() -> void:
	var main = load("res://main.tscn").instantiate()
	root.add_child(main)
	await create_timer(1.0).timeout

	var player = get_first_node_in_group("player")
	print("JUGADOR y=", player.global_position.y, " sprite.y=", player.sprite.position.y,
		" suelo=", player.is_on_floor(), " anim=", player.sprite.animation)
	var snail = main._spawn_enemy("snail", 620.0)
	await create_timer(0.6).timeout
	print("CARACOL y=", snail.global_position.y, " sprite.y=", snail.sprite.position.y,
		" suelo=", snail.is_on_floor(), " anim=", snail.sprite.animation,
		" frames=", snail.sprite.sprite_frames.get_frame_count("walk"))

	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(OUT + "fix_piso1.png")
	print("CAPTURA piso 1")

	# Caracol escondiendose tras recibir un golpe
	snail.take_damage(10, Vector2(-1, 0))
	await create_timer(0.12).timeout
	print("CARACOL anim tras golpe=", snail.sprite.animation, " frame=", snail.sprite.frame)
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(OUT + "fix_caracol_hide.png")

	# Caracol muriendo (queda como concha)
	snail.take_damage(999, Vector2(-1, 0))
	await create_timer(0.35).timeout
	print("CARACOL anim muerte=", snail.sprite.animation, " frame=", snail.sprite.frame)
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(OUT + "fix_caracol_dead.png")

	main.floor_number = 5
	main._build_floor()
	await create_timer(1.0).timeout
	var boss = main.boss_enemy
	print("BOSS y=", boss.global_position.y, " sprite.y=", boss.sprite.position.y,
		" suelo=", boss.is_on_floor(), " anim=", boss.sprite.animation,
		" frames move=", boss.sprite.sprite_frames.get_frame_count("move"),
		" frames attack=", boss.sprite.sprite_frames.get_frame_count("attack"))
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(OUT + "fix_boss.png")
	print("CAPTURA boss")

	# Ataque del boss en plena animacion
	boss._play_locked("attack", 1.0)
	await create_timer(0.35).timeout
	print("BOSS anim ataque=", boss.sprite.animation, " frame=", boss.sprite.frame)
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(OUT + "fix_boss_attack.png")
	print("CAPTURA boss ataque")
	quit(0)
