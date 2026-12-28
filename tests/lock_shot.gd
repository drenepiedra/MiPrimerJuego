extends Node

# Capturas de las salas cerradas, los trozos, el armado de la bandera y los
# Recuerdos, en user://cierre_*.png.
# Ejecutar sin --headless: godot --path . res://tests/lock_shot.tscn

const BannerPuzzle := preload("res://mundo/objetos/banner_puzzle.gd")

var main


func _ready() -> void:
	GameState.save_enabled = false
	main = load("res://mundo/overworld.tscn").instantiate()
	add_child(main)
	await wait(0.3)
	for d in main.get_children():
		if d.has_method("advance"):
			get_tree().paused = false
			d.queue_free()
	main.camera.position_smoothing_enabled = false

	await _room("puerta", Vector2(260, 330))
	await _shot("sala_cerrada")
	await _room("trincheras", Vector2(230, 330))
	await _shot("trozo")
	var foes := get_tree().get_nodes_in_group("enemies")
	for i in foes.size() - 2:
		foes[i].take_damage(99999, Vector2.ZERO)
	await wait(0.8)
	main.player.target = null
	main.hud.hide_message()
	await _shot("flecha")
	main.set_flag("trozo_trincheras")
	main.set_flag("trozo_carros")
	await _memories("recuerdos_a_medias")
	main.set_flag("trozo_colina")
	await _room("santuario", Vector2(400, 470))
	await _shot("mastil")
	var puzzle := BannerPuzzle.new()
	main.add_child(puzzle)
	await wait(0.2)
	await _shot("armar")
	puzzle.order = [0, 1, 2]
	puzzle.turned = [false, false, false]
	puzzle._check()
	await wait(1.6)
	await _shot("armada")
	await wait(0.8)
	main.set_flag("bandera")
	await _room("santuario", Vector2(400, 470))
	await _shot("mastil_con_bandera")
	await _memories("recuerdos")
	print("LOCK SHOT OK")
	get_tree().quit()


func wait(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout


func _room(id: String, at: Vector2) -> void:
	main._enter_room(id, at)
	for e in get_tree().get_nodes_in_group("enemies"):
		e.set_physics_process(false)
	await wait(0.3)
	main.hud.hide_message()


func _memories(file: String) -> void:
	main.open_map()
	var map = main.get_child(-1)
	map.toggle_memories()
	await wait(0.2)
	await _shot(file)
	map.close()
	await get_tree().process_frame


func _shot(file: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("user://cierre_%s.png" % file)
