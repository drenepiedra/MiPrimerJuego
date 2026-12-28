extends Node

# Prueba del mundo: todas las salas y sus salidas, vecinos, santuario, muerte y
# monedas perdidas, muro secreto, garfio, jefe, ida y vuelta a la torre y guardado.
# Ejecutar: godot --headless --path . res://tests/world_check.tscn

const FEET_UP := 44.0  # el jugador queda justo detras de la base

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


# Cierra el texto que haya, pagina a pagina.
func close_talk() -> int:
	var pages := 0
	while get_tree().paused and pages < 30:
		await press(KEY_F)
		pages += 1
	return pages


func start(scene: String) -> void:
	if main:
		main.queue_free()
		await get_tree().process_frame
	main = load(scene).instantiate()
	add_child(main)
	await get_tree().process_frame
	await get_tree().process_frame
	player = get_tree().get_first_node_in_group("player")


func _ready() -> void:
	GameState.save_path = "user://test_world.json"
	GameState.save_enabled = true
	GameState.delete_save()

	# Las salidas van y vienen entre las mismas salas, y todo queda dentro.
	var rooms: Dictionary = load("res://mundo/datos/rooms.gd").ROOMS
	for id in rooms:
		for exit in rooms[id]["exits"]:
			if exit["to"] != "":
				var back: Dictionary = load("res://mundo/datos/rooms.gd").exit_of(exit["to"], id)
				check(not back.is_empty(), "%s <-> %s" % [id, exit["to"]])

	# Cada sala tiene su camino y su suelo pintado a medida.
	for id in rooms:
		var ground: Texture2D = load("res://assets/world/grounds/%s.png" % id)
		var wanted := Vector2i((rooms[id]["size"] + Vector2(0, 72)) / 2.0)
		check(ground != null and Vector2i(ground.get_size()) == wanted and load("res://mundo/datos/ground_plan.gd").PLAN.has(id), "%s: suelo a medida" % id)

	# Partida nueva: empieza en la aldea con la introduccion.
	check(GameState.start_scene() == GameState.WORLD_SCENE, "la partida nueva empieza en el mundo")
	GameState.start_mode = "new"
	await start("res://mundo/overworld.tscn")
	check(main.room_id == "aldea", "empieza en la aldea")
	check(get_tree().paused, "la introduccion pausa el juego")
	check(await close_talk() > 0 and not get_tree().paused, "la introduccion se cierra")

	# Hablar con Hana con F.
	player.global_position = main.room["npcs"][0]["at"] + Vector2(0, 20)
	await press(KEY_F)
	check(get_tree().paused, "F habla con Hana")
	await close_talk()
	check(main.has_flag("hana"), "Hana recuerda que ya hablaron")

	# Mapa.
	await press(KEY_M)
	check(get_tree().paused, "M abre el mapa")
	await press(KEY_M)
	check(not get_tree().paused, "M lo cierra")

	# Andar por la salida del oeste.
	player.global_position = Vector2(80, 560)
	Input.action_press("move_left")
	await wait(0.7)
	Input.action_release("move_left")
	check(main.room_id == "puerta", "salir por el oeste lleva a la Puerta Caída")
	check(player.global_position.x > 1000.0, "y se entra por su lado este")

	# Cada sala se construye y no deja a nadie dentro de un obstaculo.
	for id in rooms:
		main._enter_room(id, load("res://mundo/datos/rooms.gd").exit_point(id, rooms[id]["exits"][0]) + load("res://mundo/datos/rooms.gd").inward(rooms[id]["exits"][0]["side"]) * 112.0)
		await wait(0.05)
		await close_talk()
		var stuck := false
		for r in main._obstacles:
			for exit in rooms[id]["exits"]:
				var door: Vector2 = load("res://mundo/datos/rooms.gd").exit_point(id, exit) + load("res://mundo/datos/rooms.gd").inward(exit["side"]) * 112.0
				if r.grow(16.0).has_point(door):
					stuck = true
			for foe in rooms[id].get("enemies", []):
				if r.grow(12.0).has_point(Vector2(foe[1], foe[2])):
					stuck = true
		check(not stuck, "%s: entradas y enemigos despejados" % id)

	# Lo que tapa al jugador se aclara; por delante o al lado se ve entero.
	main._enter_room("puerta", Vector2(1150, 390))
	for e in get_tree().get_nodes_in_group("enemies"):
		e.set_physics_process(false)
	for prop in main.SceneryProps.PROPS:
		var spot := Vector2(640, 400)
		var s: Sprite2D = main._prop(prop, spot, 0, false, false)
		var high: float = s.get_rect().size.y
		player.global_position = spot + Vector2(0, -FEET_UP - main.SceneryProps.PROPS[prop].get("base", Vector2.ZERO).y)
		await wait(0.3)
		if high >= 90.0 and prop != "mast":  # solo un palo, a un lado de su dibujo
			check(s.self_modulate.a < 0.5, "%s se aclara al pasar por detras" % prop)
		player.global_position = spot + Vector2(0, 10)
		await wait(0.3)
		check(s.self_modulate.a == 1.0, "%s se ve entero por delante" % prop)
		s.hide()

	# Enemigos vencidos: no vuelven hasta descansar.
	main._enter_room("puerta", Vector2(1150, 390))
	await wait(0.1)
	var before := get_tree().get_nodes_in_group("enemies").size()
	for e in get_tree().get_nodes_in_group("enemies"):
		e.take_damage(9999, Vector2.ZERO)
	await wait(1.4)
	main._enter_room("puerta", Vector2(1150, 390))
	await wait(0.1)
	check(before == rooms["puerta"]["enemies"].size() and get_tree().get_nodes_in_group("enemies").is_empty(), "los vencidos no vuelven")

	# Santuario del Campo: cura, guarda y hace volver a los enemigos.
	main._enter_room("santuario", main._shrine_spot("santuario"))
	player.health = 20
	await wait(0.05)
	await press(KEY_F)
	check(player.health == player.max_health, "descansar cura")
	check(main.world_data["shrine"] == "santuario" and main._killed.is_empty(), "y fija el santuario")
	check(main._animated.any(func(a: Array) -> bool: return a[0].texture == main.SceneryProps.PROPS["shrine"]["tex"] and a[4] == 8), "que se enciende")

	# Morir deja la mitad de las monedas donde se cayo.
	main._enter_room("trincheras", Vector2(1880, 450))
	for e in get_tree().get_nodes_in_group("enemies"):
		e.set_physics_process(false)
	await wait(0.05)
	main.coins = 21
	player._invuln = 0.0
	player.take_damage(9999, Vector2.ZERO)
	await wait(2.9)
	check(main.room_id == "santuario" and not player.dead, "al caer se vuelve al santuario")
	check(main.coins == 10, "se pierde la mitad de las monedas (%d)" % main.coins)
	main._enter_room("trincheras", Vector2(1880, 450))
	for e in get_tree().get_nodes_in_group("enemies"):
		e.set_physics_process(false)
	await wait(0.1)
	await press(KEY_F)
	check(main.coins == 21 and main.world_data["lost"].is_empty(), "y se recuperan (%d)" % main.coins)

	# Caer otra vez sin monedas borra la bolsa que quedaba.
	main.world_data["lost"] = {"room": "puerta", "x": 600.0, "y": 400.0, "coins": 5}
	main.coins = 0
	player._invuln = 0.0
	player.take_damage(9999, Vector2.ZERO)
	await wait(2.9)
	check(main.world_data["lost"].is_empty(), "una segunda caida borra la bolsa anterior")

	# Cerrar un texto dos veces a la vez solo cuenta una.
	var closings := [0]
	main._talk([["", "a"]], func() -> void: closings[0] += 1)
	var talk = main.get_child(-1)
	for i in 4:
		talk.advance()
	await wait(0.1)
	check(closings[0] == 1, "un texto se cierra una sola vez")

	# Lo que sigue no trata de limpiar salas (eso es lock_check): todas abiertas.
	main.world_data["cleared"] = rooms.keys()

	# Muro secreto de la colina: solo cede a la espada.
	main._enter_room("colina", Vector2(90, 400))
	for e in get_tree().get_nodes_in_group("enemies"):
		e.queue_free()
	await wait(0.1)
	check(main.room_id == "colina", "el muro agrietado no deja pasar")
	player.set_weapon("sword")
	for i in 3:
		player._attack_cd = 0.0
		player._hit_enemies(Vector2.LEFT)
	check(main.has_flag("muro_roto"), "tres tajos rompen el muro")
	Input.action_press("move_left")
	await wait(0.7)
	Input.action_release("move_left")
	check(main.room_id == "tumba", "y lleva a la Tumba sin Nombre")
	player.global_position = Vector2(640, 390)
	var coins0: int = main.coins
	await wait(0.4)
	await press(KEY_F)
	await close_talk()
	check(main.coins == coins0 + 40, "la tumba guarda 40 monedas")
	await press(KEY_F)
	await close_talk()
	check(main.coins == coins0 + 40, "pero solo una vez")

	# El atajo esta cerrado antes del jefe; el barranco no se cruza sin garfio.
	player.global_position = Vector2(640, 655)
	await wait(0.2)
	check(main.room_id == "tumba", "el atajo esta cerrado")
	main._enter_room("barranco", Vector2(480, 400))
	for e in get_tree().get_nodes_in_group("enemies"):
		e.queue_free()
	player.target = null
	await wait(0.1)
	Input.action_press("move_right")
	await wait(0.2)
	player.dash()
	await wait(0.6)
	Input.action_release("move_right")
	check(player.global_position.x < 545.0, "ni andando ni con dash se cruza el barranco (x=%d)" % player.global_position.x)

	# Portaestandarte.
	main.set_flag("bandera")
	main._enter_room("estandarte", Vector2(1390, 430))
	await wait(0.2)
	var boss = main.boss_enemy
	check(boss != null and not boss.is_physics_processing(), "el jefe espera")
	player.global_position = boss.global_position + Vector2(420, 0)
	await wait(0.2)
	await close_talk()
	check(boss.is_physics_processing() and main._boss_fight, "la pelea empieza al acercarse")
	check(main._seals.size() == 2, "las salidas se cierran")
	var seen := {}
	player.max_health = 100000
	player.health = 100000
	var wanted := ["sheathe", "dash", "raise", "wave", "duel", "spin"]
	for i in 700:
		# Se le aleja cada dos segundos, para ver tambien los ataques de lejos.
		if i % 40 == 0:
			player.global_position = boss.global_position.clamp(Vector2(500, 300), Vector2(900, 600)) + Vector2(380, 30).rotated(i * 0.01)
		seen[boss._bstate] = true
		if i > 100 and wanted.all(func(st: String) -> bool: return seen.has(st)):
			break
		await wait(0.05)
	print("  estados del jefe: ", seen.keys())
	check(player.health < 100000, "el jefe hace daño")
	for state in wanted:
		check(seen.has(state), "usa %s" % state)
	# Duelo: rechaza el golpe y contraataca; el corte del aire taja despues.
	boss._drop_line()
	boss._enter("duel")
	var boss_hp: int = boss.health
	boss.take_damage(50, Vector2.LEFT)
	check(boss.health == boss_hp and boss._bstate == "sheathe", "en duelo rechaza el golpe y contraataca")
	boss._drop_line()
	boss._enter("duel")
	check(boss.try_block_shot() and boss._bstate == "sheathe", "y tambien los shuriken")
	boss._drop_line()
	boss._enter("duel")
	boss._btimer = 0.02
	await wait(0.1)
	boss.take_damage(5, Vector2.ZERO)
	check(boss.health == boss_hp - 5, "si aguantas el duelo, queda vendido")
	boss._bstate = "rest"
	boss._btimer = 3.0
	get_tree().call_group("projectiles", "queue_free")
	get_tree().call_group("hazards", "queue_free")
	await wait(0.1)
	player.global_position = boss.global_position + Vector2(200, 0)
	player._invuln = 0.0
	var hp0: int = player.health
	boss._leave_scar(boss.global_position, Vector2.RIGHT, 400.0, 0.3)
	await wait(0.15)
	check(player.health == hp0, "el corte del aire avisa antes")
	await wait(0.35)
	check(player.health < hp0, "y despues taja")
	boss.take_damage(boss.health - 150, Vector2.ZERO)
	check(boss._raging and boss.alive, "a media vida se enfurece")
	boss.take_damage(9999, Vector2.ZERO)
	await wait(2.9)
	check(get_tree().paused, "al caer, un recuerdo")
	await close_talk()
	check(main.has_flag("garfio") and main._hook_btn.visible, "y se consigue el Garfio")
	check(main._seals.is_empty(), "se abren las dos salidas")
	player.global_position = Vector2(750, 66)
	await wait(0.7)
	check(main.room_id == "tumba", "el atajo da a la tumba")

	# Garfio.
	main._enter_room("barranco", Vector2(480, 400))
	for e in get_tree().get_nodes_in_group("enemies"):
		e.queue_free()
	player._facing = "side"
	player._side_sign = 1.0
	player._using_pad = true
	await wait(0.1)
	await press(KEY_SPACE)
	check(player.is_hooked(), "Espacio lanza el Garfio")
	await wait(0.6)
	check(player.global_position.x > 780.0 and player.global_position.x < 1060.0, "y cruza el barranco (x=%d)" % player.global_position.x)

	# Guardar, ir a la torre y volver.
	player.max_health = 100
	player.health = 80
	main.floor_number = 7
	var saved: Dictionary = main.save_data()
	GameState.write_save(saved)
	GameState.start_mode = "continue"
	check(GameState.start_scene() == GameState.WORLD_SCENE, "la partida continua en el mundo")
	saved["place"] = "tower"
	GameState.travel = saved
	await start("res://torre/main.tscn")
	check(main.floor_number == 7 and main.world_data["flags"].has("garfio"), "la torre sigue en su piso y conserva lo hecho")
	check(GameState.start_scene() == GameState.TOWER_SCENE, "guardar en la torre continua en la torre")
	var back_data: Dictionary = main.save_data()
	back_data["arrive"] = "tower"
	GameState.travel = back_data
	await start("res://mundo/overworld.tscn")
	check(main.room_id == "aldea" and main.floor_number == 7 and main.has_flag("garfio"), "de la torre se sale a la aldea")

	# Una partida de antes del mundo conserva piso, monedas y mejoras.
	GameState.write_save({"floor": 12, "coins": 34, "health": 90, "upgrades": {"damage": 2}, "weapon": "sword"})
	check(GameState.start_scene() == GameState.WORLD_SCENE, "las partidas viejas empiezan en la aldea")
	await start("res://mundo/overworld.tscn")
	await close_talk()
	check(main.floor_number == 12 and main.coins == 34 and player.attack_damage == 50, "con su piso, monedas y mejoras")

	GameState.delete_save()
	print("WORLD CHECK ", "OK" if failed == 0 else "FAIL (%d)" % failed)
	get_tree().quit(0 if failed == 0 else 1)
