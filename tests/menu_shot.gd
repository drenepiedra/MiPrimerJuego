extends Node

# Captura la pantalla de inicio. Ejecutar sin --headless:
# godot --path . res://tests/menu_shot.tscn


func _ready() -> void:
	var menu = load("res://inicio/start_menu.tscn").instantiate()
	add_child(menu)
	await get_tree().create_timer(1.2).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("C:/Users/My Pc/AppData/Local/Temp/opencode/menu.png")
	print("MENU SHOT OK")
	get_tree().quit()
