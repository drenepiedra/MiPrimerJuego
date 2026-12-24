extends Node

# Recorre las salas del mundo y guarda una captura de cada una en user://.
# Ejecutar sin --headless: godot --path . res://tests/world_shot.tscn


func _ready() -> void:
	GameState.save_enabled = false
	var main = load("res://overworld.tscn").instantiate()
	add_child(main)
	await get_tree().create_timer(0.4).timeout
	for d in main.get_children():
		if d.has_method("advance"):
			d.get_tree().paused = false
			d.queue_free()
	for id in main.Rooms.ROOMS:
		var size: Vector2 = main.Rooms.ROOMS[id]["size"]
		main._enter_room(id, size * 0.5)
		main.boss_enemy = null  # que el jefe no empiece a hablar
		main.player.powers.shield_left = 99.0
		# Toda la sala en una captura.
		main.camera.position_smoothing_enabled = false
		var zoom := minf(1280.0 / size.x, 720.0 / size.y)
		main.camera.limit_right = int(1280 / zoom) + 1
		main.camera.limit_bottom = int(720 / zoom) + 1
		main.camera.zoom = Vector2(zoom, zoom)
		for e in get_tree().get_nodes_in_group("enemies"):
			e.set_physics_process(false)
		await get_tree().create_timer(0.3).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("user://sala_%s.png" % id)
	print("WORLD SHOT OK")
	get_tree().quit()
