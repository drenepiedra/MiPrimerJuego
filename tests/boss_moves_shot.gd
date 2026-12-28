extends Node

# Capturas de los ataques del jefe del Campo, en user://jefe_<ataque>.png.
# Ejecutar sin --headless: godot --path . res://tests/boss_moves_shot.tscn


func _ready() -> void:
	GameState.save_enabled = false
	var main = load("res://mundo/overworld.tscn").instantiate()
	add_child(main)
	await get_tree().create_timer(0.3).timeout
	for d in main.get_children():
		if d.has_method("advance"):
			get_tree().paused = false
			d.queue_free()
	main.set_flag("jefe_visto")
	main._enter_room("estandarte", Vector2(860, 420))
	await get_tree().create_timer(0.3).timeout
	var boss = main.boss_enemy
	var player = main.player
	player.max_health = 100000
	player.health = 100000
	# estado -> [espera hasta la captura, distancia del jugador]
	for shot in [["slash", 0.1, 110], ["spin", 0.12, 100], ["duel", 0.5, 190], ["dash", 0.12, 260], ["scar", 0.6, 150], ["cross", 1.0, 200], ["wave", 0.45, 300], ["raise", 1.6, 220]]:
		get_tree().call_group("hazards", "queue_free")
		boss.global_position = Vector2(620, 430)
		boss._dash_dir = Vector2.RIGHT
		boss._face_towards(Vector2.RIGHT)
		player.global_position = boss.global_position + Vector2(shot[2], 10)
		match shot[0]:
			"dash":
				boss._dashes_left = 1
				boss._start_sheathe(0.05)
			"scar":
				boss._bstate = "rest"
				boss._btimer = 2.0
				boss._leave_scar(Vector2(500, 430), Vector2.RIGHT, 480.0, 0.5)
			_:
				boss._enter(shot[0])
		await get_tree().create_timer(shot[1]).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("user://jefe_%s.png" % shot[0])
	print("BOSS MOVES SHOT OK")
	get_tree().quit()
