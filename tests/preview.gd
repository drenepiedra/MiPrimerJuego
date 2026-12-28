extends Node

# Genera capturas de combate y de un piso de boss.
# Ejecutar: godot --path . res://tests/preview.tscn


func _ready() -> void:
	GameState.save_enabled = false
	var main = load("res://torre/main.tscn").instantiate()
	add_child(main)
	await get_tree().create_timer(0.8).timeout

	var player = get_tree().get_first_node_in_group("player")
	var enemy = get_tree().get_nodes_in_group("enemies")[0]
	enemy.global_position = player.global_position + Vector2(80, 0)
	enemy.velocity = Vector2.ZERO
	player.target = enemy
	await get_tree().create_timer(0.2).timeout
	player._attack()
	await get_tree().create_timer(0.14).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("C:/Users/My Pc/AppData/Local/Temp/opencode/godot-combat.png")
	print("CAPTURA combate")

	main.floor_number = 5
	main._build_floor()
	await get_tree().create_timer(0.8).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("C:/Users/My Pc/AppData/Local/Temp/opencode/godot-boss.png")
	print("CAPTURA boss")
	get_tree().quit()
