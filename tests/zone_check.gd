extends Node

# Prueba de las zonas nuevas (Bosque de Seda, Las Forjas y Cumbres Blancas):
# caminos, telas, fuego, hielo, enemigos, jefes, habilidades, mapa y modo de prueba.
# Ejecutar: godot --headless --path . res://tests/zone_check.tscn
# (con "-- mundo", "-- enemigos" o el nombre de un jefe al final, solo esa parte)

const Rooms := preload("res://mundo/datos/rooms.gd")
const Scenery := preload("res://mundo/datos/zone_scenery.gd")
const FEET_UP := 44.0

var main
var player
var failed := 0


func check(ok: bool, what: String) -> void:
	print("  %s %s" % ["ok   " if ok else "FALLA", what])
	if not ok:
		failed += 1


func wait(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout


func press(key: Key) -> void:
	var event := InputEventKey.new()
	event.keycode = key
	event.pressed = true
	Input.parse_input_event(event)
	await get_tree().process_frame
	await get_tree().process_frame


func close_talk() -> void:
	for i in 30:
		if not get_tree().paused:
			return
		await press(KEY_F)


# Entra en una sala por su primera puerta, sin enemigos si no hacen falta.
func enter(id: String, empty := true) -> void:
	var door: Dictionary = Rooms.ROOMS[id]["exits"][0]
	main._enter_room(id, Rooms.exit_point(id, door) + Rooms.inward(door["side"]) * 112.0)
	if empty:
		for e in get_tree().get_nodes_in_group("enemies"):
			e.free()
	await wait(0.05)


func _ready() -> void:
	GameState.save_enabled = false
	main = load("res://mundo/overworld.tscn").instantiate()
	add_child(main)
	await wait(0.1)
	await close_talk()
	player = get_tree().get_first_node_in_group("player")
	main.world_data["cleared"] = Rooms.ROOMS.keys()  # el cierre se prueba en lock_check
	var parts := OS.get_cmdline_user_args()
	if parts.is_empty() or "mundo" in parts:
		await _world()
	if parts.is_empty() or "enemigos" in parts:
		await _enemies()
	await _bosses(parts)
	print("ZONE CHECK ", "OK" if failed == 0 else "FAIL (%d)" % failed)
	get_tree().quit(0 if failed == 0 else 1)


func _world() -> void:
	# Todas las salas nuevas se alcanzan desde la aldea.
	var reached := ["aldea"]
	for id in reached:
		for exit in Rooms.ROOMS[id]["exits"]:
			if exit["to"] != "" and not exit["to"] in reached:
				reached.append(exit["to"])
	check(reached.size() == Rooms.ROOMS.size(), "se llega a las %d salas" % reached.size())
	for id in Rooms.ids().filter(func(room: String) -> bool: return not room in Rooms.SALAS["campo"]):
		await enter(id, false)
		var stuck := []
		var spots: Array = Rooms.ROOMS[id].get("enemies", []).map(func(f: Array) -> Vector2: return Vector2(f[1], f[2]))
		for key in ["shrine", "boss"]:
			if Rooms.ROOMS[id].has(key):
				spots.append(Rooms.ROOMS[id][key] + (Vector2(0, 40) if key == "shrine" else Vector2.ZERO))
		for spot: Vector2 in spots:
			if main._obstacles.any(func(r: Rect2) -> bool: return r.grow(12.0).has_point(spot)):
				stuck.append(spot)
		check(stuck.is_empty(), "%s: nadie nace dentro de algo %s" % [id, stuck])

	# Puertas: las Forjas piden el Garfio; las Cumbres, la Hoja Ardiente.
	await enter("aldea")
	player.global_position = Vector2(1650, 520)
	await wait(0.3)
	check(main.room_id == "aldea", "sin Garfio no se baja a las Forjas")
	main.set_flag("garfio")
	await enter("aldea")
	player.global_position = Vector2(1650, 520)
	await wait(0.6)
	check(main.room_id == "escoria", "con el, si")
	await enter("hilandera")
	player.global_position = Vector2(640, 66)
	await wait(0.4)
	check(main.room_id == "hilandera", "el hielo negro cierra el paso a las Cumbres")
	main.set_flag("hoja_ardiente")
	await enter("hilandera")
	player.global_position = Vector2(640, 66)
	await wait(0.6)
	check(main.room_id == "paso", "la Hoja Ardiente lo abre")

	# Rio de lava de la Fundicion: con el Garfio.
	await enter("fundicion")
	player.global_position = Vector2(960, 500)
	player._facing = "side"
	player._side_sign = 1.0
	player._using_pad = true
	await wait(0.1)
	main.use_hook()
	await wait(0.6)
	check(player.global_position.x > 1370.0, "el Garfio cruza el rio de lava (x=%d)" % player.global_position.x)

	# Tela: frena, y un tajo la corta.
	await enter("linde")
	var web: Vector2 = Rooms.ROOMS["linde"]["webs"][0] - Vector2(0, 24)
	player.global_position = web - Vector2(20, 0)
	Input.action_press("move_right")
	await wait(0.15)
	check(player.velocity.length() < player.speed * 0.5, "la tela frena (%d)" % player.velocity.length())
	Input.action_release("move_right")
	player.global_position = web - Vector2(40, 0)
	player._hit_enemies(Vector2.RIGHT)
	await wait(0.2)
	Input.action_press("move_right")
	await wait(0.1)
	check(player.velocity.length() > player.speed * 0.9, "y cortada ya no")
	Input.action_release("move_right")

	# Hielo: al soltar, sigue resbalando.
	await enter("lago")
	player.global_position = Vector2(1000, 500)
	Input.action_press("move_right")
	await wait(0.5)
	Input.action_release("move_right")
	await wait(0.1)
	check(player.velocity.x > 80.0, "en el hielo se resbala (%d)" % player.velocity.x)
	player.global_position = Vector2(200, 600)
	await wait(0.1)
	check(player.velocity.length() < 1.0, "y en la nieve no")

	# Grieta de fuego.
	await enter("escoria")
	player.max_health = 1000
	player.health = 1000
	player.global_position = Rooms.ROOMS["escoria"]["vents"][0] - Vector2(0, 20)
	await wait(4.6)
	check(player.health < 1000, "las grietas queman (%d)" % (1000 - player.health))

	# Lo que tapa al jugador se aclara, tambien en las zonas nuevas.
	await enter("hilandera")
	for prop in Scenery.PROPS:
		var spot := Vector2(300, 480)
		var s: Sprite2D = main._prop(prop, spot, 0, false, false)
		var covered := false
		for up in [0, 20, 40, 60]:
			player.global_position = spot + Vector2(0, -FEET_UP - Scenery.PROPS[prop].get("base", Vector2.ZERO).y - up)
			await get_tree().process_frame
			for child in s.get_children():
				if child is SeeThrough and child.covers(player.global_position):
					covered = true
		if s.get_rect().size.y >= 110.0 and not prop.begins_with("torii"):
			check(covered, "%s se aclara por detras" % prop)
		s.hide()
		for child in s.get_children():
			if child is SeeThrough:
				child.queue_free()

	# Mapa: una hoja por zona pisada y salto de prueba.
	main.world_data["visited"] = ["aldea", "linde", "escoria"]
	main._enter_room("linde", Vector2(300, 430))
	main.open_map()
	var map = main.get_child(-1)
	check(map._page == "bosque" and map._pages().size() == 3, "el mapa se abre por la zona en la que estas")
	await press(KEY_RIGHT)
	check(map._page == "forjas", "la flecha pasa a la siguiente")
	await press(KEY_4)
	await wait(0.8)
	check(main.room_id == "paso" and GameState.trial and not get_tree().paused, "la tecla 4 lleva a las Cumbres en modo prueba")
	check(main.world_data["shrine"] == "campana", "y se reaparece en esa zona")
	GameState.trial = false


func _enemies() -> void:
	# Cada enemigo hace daño por su cuenta a quien se queda quieto.
	for kind in ["arana", "marioneta", "ascua", "herrero", "yuki", "guardia"]:
		await enter("hilandera")
		player.max_health = 1000
		player.health = 1000
		player.global_position = Vector2(400, 480)
		var foe = main._spawn_foe(main.ZONE_ENEMY, kind, Vector2(560, 480))
		var seen := {}
		for i in 80:
			if is_instance_valid(foe):
				seen[foe._bstate] = true
			if player.health < 1000:
				break
			await wait(0.05)
		check(player.health < 1000, "%s hace daño (%d) %s" % [kind, 1000 - player.health, seen.keys()])
		if is_instance_valid(foe) and foe.alive:
			foe.take_damage(9999, Vector2.RIGHT)
		await wait(0.8)
		check(not is_instance_valid(foe), "%s desaparece al caer" % kind)

	# Habilidades.
	await enter("hilandera")
	player.max_health = 100
	player.health = 100
	player.learn({"paso_sombra": true, "hoja_ardiente": true, "aliento_helado": true})
	player.global_position = Vector2(300, 560)
	await wait(1.1)
	player._invuln = 0.0
	player.dash()
	player.take_damage(10, Vector2.ZERO)
	check(player.health == 100, "Paso de Sombra: durante el dash no hay daño")
	await wait(0.3)
	player.take_damage(10, Vector2.ZERO)
	check(player.health == 90, "despues, si")
	var guard = main._spawn_foe(main.ZONE_ENEMY, "guardia", player.global_position + Vector2(50, 0))
	guard.set_physics_process(false)
	player._hit_enemies(Vector2.RIGHT)
	var after: int = guard.health
	await wait(1.6)
	check(guard.health == after - 18, "Hoja Ardiente: el tajo sigue quemando (%d)" % (after - guard.health))
	guard.set_physics_process(true)
	player._throw_shuriken(Vector2.RIGHT)
	await wait(0.15)
	check(guard.is_frozen(), "Aliento Helado: el shuriken hiela")
	await wait(0.8)
	check(not guard.is_frozen(), "solo un momento")
	player.learn({})


func _bosses(only: PackedStringArray) -> void:
	var wanted := {
		"madre_seda": ["telar", ["stab", "air", "webs", "threads", "brood"], "paso_sombra"],
		"maestro_yunque": ["yunque", ["smash", "swing", "rain", "spit"], "hoja_ardiente"],
		"dama_nieve": ["nevada", ["sweep", "spikes", "blow", "gone", "appear"], "aliento_helado"],
	}
	for id in wanted:
		if not only.is_empty() and not id in only:
			continue
		main.world_data["flags"].erase(id)
		await enter(wanted[id][0], false)
		player.max_health = 100000
		player.health = 100000
		var boss = main.boss_enemy
		check(boss != null and boss.boss_kind == id, "%s espera en su sala" % id)
		player.global_position = boss.global_position + Vector2(-330, 60)
		await wait(0.15)
		await close_talk()
		check(main._boss_fight, "la pelea empieza")
		var seen := {}
		for round_ in 2:
			for i in 210:
				# De lejos al principio; luego, pegado cada vez que descansa.
				var close: bool = i > 120 and boss._bstate == "rest"
				if i % 26 == 0 or close:
					var off := Vector2(-90, 20) if close else Vector2(-330, 70)
					if boss.global_position.x < 500.0:
						off.x = -off.x
					player.global_position = main._outside_crates(boss.global_position + off).clamp(Vector2(130, 150), Vector2(1370, 780))
				seen[boss._bstate] = true
				await wait(0.05)
			if round_ == 0:
				boss._boss_invuln = false
				boss.take_damage(boss.health - int(boss.max_health * 0.4), Vector2.ZERO)
				check(boss._raging and boss.alive, "a media vida se enfurece")
		print("  estados: ", seen.keys())
		for state in wanted[id][1]:
			check(seen.has(state), "%s usa %s" % [id, state])
		check(player.health < 100000, "%s hace daño (%d)" % [id, 100000 - player.health])
		boss._boss_invuln = false
		boss.take_damage(99999, Vector2.ZERO)
		await wait(2.9)
		check(get_tree().paused, "al caer, un recuerdo")
		await close_talk()
		check(main.has_flag(id) and player.has_ability(wanted[id][2]), "y se aprende %s" % wanted[id][2])
		check(main._seals.is_empty() and get_tree().get_nodes_in_group("enemies").filter(func(e) -> bool: return e.alive).is_empty(), "la sala queda abierta y en calma")
