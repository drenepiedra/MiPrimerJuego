extends Node

# Capturas de la tienda y de los poderes en la carpeta de datos del juego (user://).
# Ejecutar sin --headless: godot --path . res://tests/shop_shot.tscn


func _ready() -> void:
	GameState.save_enabled = false
	var main = load("res://torre/main.tscn").instantiate()
	add_child(main)
	await get_tree().create_timer(0.8).timeout

	var player = get_tree().get_first_node_in_group("player")
	await _shot("bar_empty")
	main.coins = 24
	main.hud.set_coins(24)
	player.health = 45
	player.apply_upgrades({"nova": 3, "ice": 1, "shield": 1, "damage": 2, "range": 3})
	player.items = {"potion": 2}
	main.open_shop("ice")
	await get_tree().create_timer(0.2).timeout
	await _shot("shop")
	get_tree().paused = false
	main.get_children()[-1].close()

	player.apply_upgrades({"nova": 3, "ice": 1, "shield": 1, "bolt": 3})
	player.global_position = Vector2(640, 360)
	for e in get_tree().get_nodes_in_group("enemies"):
		e.queue_free()
	for offset in [Vector2(110, 20), Vector2(-120, -60), Vector2(40, -150), Vector2(-60, 130)]:
		main._spawn_enemy("goblin", player.global_position + offset)
	for id in ["ice", "shield", "bolt", "nova"]:
		player.powers.cast(id)
		await get_tree().create_timer(0.12).timeout
		await _shot("power_" + id)
	get_tree().quit()


func _shot(shot_name: String) -> void:
	await RenderingServer.frame_post_draw
	var path := "user://%s.png" % shot_name
	get_viewport().get_texture().get_image().save_png(path)
	print("CAPTURA ", ProjectSettings.globalize_path(path))
