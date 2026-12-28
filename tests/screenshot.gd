extends Node

# Captura el viewport del juego a un PNG (solo el juego, no el escritorio).
# Ejecutar sin --headless: godot --path . res://tests/screenshot.tscn


func _ready() -> void:
	GameState.save_enabled = false
	var main = load("res://torre/main.tscn").instantiate()
	add_child(main)
	await get_tree().create_timer(1.2).timeout
	await RenderingServer.frame_post_draw
	var image := get_viewport().get_texture().get_image()
	var out_path := "C:/Users/My Pc/AppData/Local/Temp/opencode/godot-preview.png"
	var error := image.save_png(out_path)
	print("SCREENSHOT: ", error, " -> ", out_path, " (", image.get_width(), "x", image.get_height(), ")")
	get_tree().quit()
