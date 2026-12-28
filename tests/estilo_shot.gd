extends Node

# Una captura de juego de cada sala y de la torre, en user://estilo_*.png, para
# comparar de un vistazo el aspecto de las zonas. Ejecutar sin --headless:
# godot --path . res://tests/estilo_shot.tscn  (con "-- aldea telar torre" solo esas;
# con "enteras" se aleja la camara y se ve la sala completa)

const Rooms := preload("res://mundo/datos/rooms.gd")


func _ready() -> void:
	GameState.save_enabled = false
	var only := Array(OS.get_cmdline_user_args())
	var whole := "enteras" in only
	only.erase("enteras")
	seed(3)
	if only.is_empty() or "torre" in only:
		await _tower()
	var ids: Array = Rooms.ids().filter(func(id: String) -> bool: return only.is_empty() or id in only)
	if not ids.is_empty():
		await _world(ids, whole)
	print("ESTILO OK")
	get_tree().quit()


func _tower() -> void:
	for number in [2, 5, 7, 12, 17, 22, 27]:  # uno por cada juego de colores, y un jefe
		GameState.travel = {"floor": number}
		var tower = load("res://torre/main.tscn").instantiate()
		add_child(tower)
		await get_tree().create_timer(0.7).timeout
		tower.hud.hide_message()
		await _shot("torre_%d" % number)
		tower.queue_free()
		await get_tree().process_frame


func _world(ids: Array, whole: bool) -> void:
	var main = load("res://mundo/overworld.tscn").instantiate()
	add_child(main)
	await get_tree().process_frame
	for d in main.get_children():
		if d.has_method("advance"):
			get_tree().paused = false
			d.queue_free()
	await get_tree().create_timer(0.6).timeout
	main.camera.position_smoothing_enabled = false
	for boss in main.BOSSES:
		main.set_flag(main.BOSSES[boss]["seen"])
	for id in ids:
		var room: Dictionary = Rooms.ROOMS[id]
		var foes: Array = room.get("enemies", [])
		var at: Vector2 = room["size"] * 0.5
		if room.has("shrine"):
			at = room["shrine"] + Vector2(60, 60)
		elif room.has("boss"):
			at = room["boss"] - Vector2(260, -30)
		elif not foes.is_empty():
			at = Vector2(foes[0][1], foes[0][2]) + Vector2(110, 20)
		main._enter_room(id, main._outside_crates(at))
		main.player._invuln = 9.0
		if whole:
			main.player.hide()
			main.hud.hide()
			main.camera.top_level = true
			main.camera.limit_enabled = false
			main.camera.global_position = main.Arena.size * 0.5
			main.camera.zoom = Vector2.ONE * minf(1280.0 / main.Arena.size.x, 720.0 / main.Arena.size.y)
		await get_tree().create_timer(0.25).timeout
		main.hud.hide_message()
		await _shot(id)


func _shot(file: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("user://estilo_%s.png" % file)
