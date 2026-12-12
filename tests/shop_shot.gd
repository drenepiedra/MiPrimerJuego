extends Node

# Captura la tienda. Ejecutar sin --headless:
# godot --path . res://tests/shop_shot.tscn


func _ready() -> void:
	GameState.save_enabled = false
	var main = load("res://main.tscn").instantiate()
	add_child(main)
	await get_tree().process_frame
	await get_tree().process_frame

	var player = get_tree().get_first_node_in_group("player")
	main.coins = 60
	main.hud.set_coins(60)
	player.health = 45
	player.global_position = Vector2(320, 560)
	await get_tree().process_frame

	main._try_open_shop()
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("C:/Users/My Pc/AppData/Local/Temp/opencode/shop.png")
	print("SHOP SHOT OK")
	get_tree().paused = false
	get_tree().quit()
