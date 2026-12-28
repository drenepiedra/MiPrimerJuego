extends Node

# Capturas de los jefes, las salas, el mapa de las zonas nuevas en plena pelea, en
# user://pelea_*, paseo_* y hoja_*.png. Ejecutar sin --headless: godot --path . res://tests/zone_shot.tscn
# (con "-- madre_seda" al final, solo ese jefe; "paseo", "mapa" y "salas" para lo demas)

const Rooms := preload("res://mundo/datos/rooms.gd")
# jefe -> [sala, sitio del jefe, sitio del jugador, [estado, animacion, segundos, cuando se retrata]...]
const FIGHTS := {
	"madre_seda": ["telar", Vector2(980, 460), Vector2(700, 520), [["windup", 0.46, 0.62], ["webs", 0.55, 0.75], ["threads", 0.85, 1.5], ["crouch", 0.5, 0.86]]],
	"maestro_yunque": ["yunque", Vector2(980, 460), Vector2(700, 520), [["windup", 0.6, 0.98], ["pull", 0.5, 0.64], ["rain", 1.0, 1.35], ["spit", 0.8, 1.1]]],
	"dama_nieve": ["nevada", Vector2(900, 460), Vector2(600, 540), [["spikes", 1.4, 1.75], ["inhale", 0.55, 1.3], ["draw_back", 0.38, 0.5], ["appear", 0.36, 0.72]]],
}
# sala -> sitio del jugador y segundos que se deja correr
const WALKS := {"linde": [Vector2(840, 480), 1.1], "capullos": [Vector2(860, 460), 1.0], "hilandera": [Vector2(640, 460), 0.4],
	"escoria": [Vector2(960, 420), 1.2], "fundicion": [Vector2(1000, 500), 1.2], "paso": [Vector2(850, 470), 1.0],
	"lago": [Vector2(940, 540), 1.2], "campana": [Vector2(640, 520), 0.4]}
const ANIMS := {"windup": "windup", "webs": "throw", "threads": "raise", "crouch": "crouch", "pull": "pull", "rain": "roar", "spit": "roar",
	"spikes": "raise", "inhale": "blow", "draw_back": "raise", "appear": "appear"}


func _ready() -> void:
	GameState.save_enabled = false
	var main = load("res://mundo/overworld.tscn").instantiate()
	add_child(main)
	await get_tree().create_timer(0.3).timeout
	for d in main.get_children():
		if d.has_method("advance"):
			get_tree().paused = false
			d.queue_free()
	main.camera.position_smoothing_enabled = false
	var only := OS.get_cmdline_user_args()
	for id in WALKS:
		if not only.is_empty() and not "paseo" in only:
			break
		main._enter_room(id, WALKS[id][0])
		main.hud.hide_message()
		main.player.max_health = 100
		main.player.health = 100
		await get_tree().create_timer(WALKS[id][1]).timeout
		main.hud.hide_message()
		await _shot("paseo_%s" % id)
	if "salas" in only:  # cada sala entera, para revisar el escenario
		for boss in FIGHTS:
			main.set_flag(main.BOSSES[boss]["seen"])
		for id in Rooms.ROOMS.keys().filter(func(id: String) -> bool: return Rooms.ROOMS[id].has("zone")):
			main._enter_room(id, WALKS.get(id, [Vector2(420, 480)])[0])
			main.player.hide()
			main.camera.top_level = true
			main.camera.limit_enabled = false
			main.camera.global_position = main.Arena.size * 0.5
			main.camera.zoom = Vector2.ONE * minf(1280.0 / main.Arena.size.x, 720.0 / main.Arena.size.y)
			await get_tree().create_timer(0.2).timeout
			main.hud.hide_message()
			await _shot("sala_%s" % id)
	if only.is_empty() or "mapa" in only:
		main.world_data["visited"] = Rooms.ROOMS.keys()
		main.world_data["flags"]["muro_roto"] = true
		for id in ["trincheras", "capullos", "fundicion", "lago"]:
			main.room_id = id
			main.open_map()
			await get_tree().create_timer(0.3).timeout
			await _shot("hoja_%s" % id)
			main.get_child(-1).close()
			await get_tree().process_frame
	for id in FIGHTS:
		if not only.is_empty() and not id in only:
			continue
		var fight: Array = FIGHTS[id]
		main.set_flag(main.BOSSES[id]["seen"])
		for shot in fight[3]:
			main._enter_room(fight[0], fight[2])
			var boss = main.boss_enemy
			boss.global_position = fight[1]
			await get_tree().create_timer(0.1).timeout
			main.hud.hide_message()
			main.player.max_health = 9999
			main.player.health = 100
			boss._player = main.player
			boss._dash_dir = Vector2.LEFT
			boss._face_towards(Vector2.LEFT)
			boss.set("_stabs", 1)
			boss.set("_leaps", 1)
			boss.set("_waves", 3)
			boss.set("_vanishes", 1)
			boss.set("_rain_left", 7)
			boss._go(shot[0], ANIMS[shot[0]], shot[1])
			await get_tree().create_timer(shot[2]).timeout
			await _shot("pelea_%s_%s" % [id, shot[0]])
	print("ZONE SHOT OK")
	get_tree().quit()


func _shot(file: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("user://%s.png" % file)
