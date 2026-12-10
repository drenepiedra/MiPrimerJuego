extends SceneTree

# Captura el viewport del juego a un PNG (solo el juego, no el escritorio).
# Ejecutar sin --headless: godot --path . --script res://tests/screenshot.gd


func _initialize() -> void:
	var main = load("res://main.tscn").instantiate()
	root.add_child(main)
	await create_timer(1.2).timeout
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	var out_path := "C:/Users/My Pc/AppData/Local/Temp/opencode/godot-preview.png"
	var error := image.save_png(out_path)
	print("SCREENSHOT: ", error, " -> ", out_path, " (", image.get_width(), "x", image.get_height(), ")")
	quit(0)
