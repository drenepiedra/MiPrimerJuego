extends Node

# Juega sola un rato en una sala, para verla en video. Sin nada mas, Las Trincheras.
# godot --path . --write-movie muestra.avi --fixed-fps 60 res://tests/muestra_shot.tscn
# Con "-- sala=escoria" juega en esa sala, con "-- piso=7" en ese piso de la torre y
# con "segundos=8" cambia lo que dura.
# Con "-- fotos" guarda en su lugar unas capturas en user://.

const Rooms := preload("res://mundo/datos/rooms.gd")

var seconds := 20.0
var main
var player
var _time := 0.0
var _shot := 0
var _photos := false
var _held := {}
var _stuck := 0.0


func _ready() -> void:
	GameState.save_enabled = false
	seed(7)
	_photos = "fotos" in OS.get_cmdline_user_args()
	var options := {"sala": "trincheras", "piso": "", "segundos": "20"}
	for arg in OS.get_cmdline_user_args():
		var parts := arg.split("=")
		if parts.size() == 2:
			options[parts[0]] = parts[1]
	seconds = float(options["segundos"])
	var tower: bool = options["piso"] != ""
	if tower:
		GameState.travel = {"floor": int(options["piso"])}
	main = load("res://torre/main.tscn" if tower else "res://mundo/overworld.tscn").instantiate()
	add_child(main)
	await get_tree().process_frame
	for d in main.get_children():
		if d.has_method("advance"):
			get_tree().paused = false
			d.queue_free()
	player = main.player
	main.coins = 48
	player.items = {"potion": 2}
	player.powers.shield_left = 0.0
	if not tower:
		var room: String = options["sala"]
		var foes: Array = Rooms.ROOMS[room].get("enemies", [])
		var at := Vector2(1880, 455)
		if room != "trincheras" and not foes.is_empty():
			at = Vector2(foes[0][1], foes[0][2]) + Vector2(150, 20)
		main._enter_room(room, main._outside_crates(at))
	player.max_health = 160
	player.health = 160


func _hold(action: String, on: bool) -> void:
	if _held.get(action, false) == on:
		return
	_held[action] = on
	if on:
		Input.action_press(action)
	else:
		Input.action_release(action)


func _process(delta: float) -> void:
	if player == null:
		return
	_time += delta
	if _photos:
		# Solo se dibuja justo antes de cada foto (necesita --fixed-fps 60 y nada de GPUParticles).
		RenderingServer.render_loop_enabled = _time > 0.8 + _shot * 0.8
	if _photos and _time > 1.0 + _shot * 0.8 and _shot < 16:
		get_viewport().get_texture().get_image().save_png("user://muestra_%02d.png" % _shot)
		_shot += 1
	if _time > (14.0 if _photos else seconds):
		print("MUESTRA OK")
		get_tree().quit()
		return
	if player.dead or _time < 0.6:
		return
	var goal := Vector2(300, 450)
	var near = null
	for e in get_tree().get_nodes_in_group("enemies"):
		if e.alive and (near == null or e.global_position.distance_to(player.global_position) < near.global_position.distance_to(player.global_position)):
			near = e
	if near:
		goal = near.global_position
	var to: Vector2 = goal - player.global_position
	player.target = near
	var dist := to.length()
	var move := to.normalized() if dist > 52.0 else Vector2.ZERO
	if near and dist < 130.0 and near.get("_bstate") in ["windup", "thrust", "bite", "slash"]:
		move = to.orthogonal().normalized()
		if player._dash_cd <= 0.0 and randf() < 0.12:
			player.dash()
	# Si algo le corta el paso, lo rodea.
	if move != Vector2.ZERO and player.get_real_velocity().length() < 60.0:
		_stuck += delta
	else:
		_stuck = maxf(0.0, _stuck - delta * 0.5)
	if _stuck > 0.15:
		move = to.orthogonal().normalized() * (1.0 if int(_time / 1.2) % 2 == 0 else -1.0)
	_hold("move_left", move.x < -0.35)
	_hold("move_right", move.x > 0.35)
	_hold("move_up", move.y < -0.35)
	_hold("move_down", move.y > 0.35)
	if near and dist < 80.0:
		player._attack()
	elif dist > 260.0 and player._dash_cd <= 0.0:
		player.dash()
