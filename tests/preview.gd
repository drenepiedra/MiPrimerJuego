extends SceneTree

# Genera capturas de combate y de un piso de boss.
# Ejecutar: godot --path . --script res://tests/preview.gd


func _initialize() -> void:
	var main = load("res://main.tscn").instantiate()
	root.add_child(main)
	await create_timer(0.8).timeout

	var player = get_first_node_in_group("player")
	var enemy = get_nodes_in_group("enemies")[0]
	enemy.global_position = player.global_position + Vector2(80, 0)
	enemy.velocity = Vector2.ZERO
	player.target = enemy
	await create_timer(0.2).timeout
	player._attack()
	await create_timer(0.06).timeout
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("C:/Users/My Pc/AppData/Local/Temp/opencode/godot-combat.png")
	print("CAPTURA combate")

	main.floor_number = 5
	main._build_floor()
	await create_timer(0.8).timeout
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("C:/Users/My Pc/AppData/Local/Temp/opencode/godot-boss.png")
	print("CAPTURA boss")
	quit(0)
