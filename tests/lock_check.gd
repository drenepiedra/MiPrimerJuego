extends Node

# Prueba de las salas que se cierran y de la Primera Bandera: cierre, retirada,
# muerte, descanso, atajos, trozos, armado, partidas viejas y que la historia
# siempre se puede acabar.
# Ejecutar: godot --headless --path . res://tests/lock_check.tscn

const Rooms := preload("res://mundo/datos/rooms.gd")
const BannerPuzzle := preload("res://mundo/objetos/banner_puzzle.gd")
const Relics := preload("res://mundo/datos/relics.gd")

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
	for i in 40:
		if not get_tree().paused:
			return
		await press(KEY_F)


func start() -> void:
	if main:
		main.queue_free()
		await get_tree().process_frame
	main = load("res://mundo/overworld.tscn").instantiate()
	add_child(main)
	await wait(0.05)
	await close_talk()
	player = get_tree().get_first_node_in_group("player")


func enter(id: String, side: String) -> void:
	for exit in Rooms.ROOMS[id]["exits"]:
		if exit["side"] == side:
			main._enter_room(id, Rooms.exit_point(id, exit) + Rooms.inward(side) * 112.0)
	for e in get_tree().get_nodes_in_group("enemies"):
		e.set_physics_process(false)
	await wait(0.05)


func foes() -> Array:
	return get_tree().get_nodes_in_group("enemies").filter(func(e) -> bool: return e.alive and not e.is_queued_for_deletion())


func slay(leave := 0) -> void:
	var list := foes()
	for i in list.size() - leave:
		list[i].take_damage(99999, Vector2.ZERO)
	await wait(0.1)


# Cruza la salida de ese lado y dice en que sala acaba.
func cross(side: String) -> String:
	for exit in main.room["exits"]:
		if exit["side"] == side:
			player.global_position = Rooms.exit_point(main.room_id, exit) + Rooms.inward(side) * 60.0
			break
	await wait(0.6)
	for e in get_tree().get_nodes_in_group("enemies"):
		e.set_physics_process(false)
	return main.room_id


func _ready() -> void:
	GameState.save_path = "user://test_lock.json"
	GameState.save_enabled = true
	GameState.delete_save()
	GameState.start_mode = "new"
	_story()
	await start()
	player.max_health = 100000
	player.health = 100000

	# Cada sala con enemigos cierra todo menos la entrada, por cualquier lado.
	for flag in ["garfio", "hoja_ardiente", "bandera", "muro_roto", "portaestandarte"]:
		main.set_flag(flag)
	var locking := 0
	for id in Rooms.ROOMS:
		if not Rooms.ROOMS[id].has("enemies"):
			for exit in Rooms.ROOMS[id]["exits"]:
				await enter(id, exit["side"])
				check(not main.is_locked(), "%s no se cierra" % id)
			continue
		locking += 1
		for exit in Rooms.ROOMS[id]["exits"]:
			main._killed.clear()
			await enter(id, exit["side"])
			var open: Array = Rooms.ROOMS[id]["exits"].filter(func(e: Dictionary) -> bool: return main._is_open(e))
			check(open.size() == 1 and open[0]["side"] == exit["side"], "%s por %s: solo queda la entrada" % [id, exit["side"]])
		await slay(1)
		check(main.is_locked(), "%s: con uno en pie sigue cerrada" % id)
		await slay()
		check(not main.is_locked() and main._seals.is_empty(), "%s: al caer el último se abre" % id)
	check(locking == 12, "son 12 salas (%d)" % locking)

	# Partida nueva de verdad, andando.
	GameState.delete_save()
	await start()
	player.max_health = 100000
	player.health = 100000
	check(await cross("w") == "puerta", "de la aldea a la Puerta Caída")
	check(await cross("w") == "puerta", "no se puede pasar de largo")
	await slay(2)
	check(main._foes_left() == 2, "quedan dos")
	check(await cross("e") == "aldea", "se puede retroceder")
	check(await cross("w") == "puerta" and foes().size() == 2, "y los vencidos siguen vencidos")
	main._killed.clear()  # lo que hacen descansar y caer
	await enter("puerta", "e")
	check(foes().size() == 5 and main.is_locked(), "descansar a medias: vuelven todos y sigue cerrada")

	# Morir a medias: igual, y las monedas se pueden recoger.
	await slay(1)
	main.coins = 20
	player.global_position = Vector2(300, 400)
	player._invuln = 0.0
	player.take_damage(9999999, Vector2.ZERO)
	await wait(2.9)
	player.max_health = 100000
	player.health = 100000
	check(main.room_id == "aldea", "al caer se vuelve al santuario")
	await cross("w")
	check(foes().size() == 5 and main.is_locked(), "morir a medias: vuelven todos y sigue cerrada")
	check(main._usables.any(func(u: Dictionary) -> bool: return u["label"].begins_with("RECUPERAR")), "la bolsa espera dentro")
	await slay()
	main._killed.clear()
	await enter("puerta", "e")
	check(foes().size() == 5 and not main.is_locked() and main._seals.is_empty(), "ya limpia: los enemigos vuelven, las puertas no se cierran")
	check(await cross("w") == "trincheras", "y se puede pasar de largo")

	# Trozos: no se cogen mientras alguien los defiende.
	await _take("trozo_trincheras", Rooms.ROOMS["trincheras"]["relics"][0]["at"], false)
	await slay()
	await _take("trozo_trincheras", Rooms.ROOMS["trincheras"]["relics"][0]["at"], true)
	await enter("carros", "n")
	check(not main._usables.any(func(u: Dictionary) -> bool: return u["label"] == "COGER"), "el del Capitán no se ve hasta vencerlo")
	await slay()
	var drops: Array = main._usables.filter(func(u: Dictionary) -> bool: return u["label"] == "COGER")
	check(drops.size() == 1, "el Capitán suelta su trozo")
	await enter("carros", "n")
	await _take("trozo_carros", Rooms.ROOMS["carros"]["relics"][0]["at"], true)

	# Mastil con dos trozos: dice que falta. La puerta del jefe sigue cerrada.
	await enter("santuario", "e")
	player.global_position = main.room["mast"] + Vector2(0, 10)
	await press(KEY_F)
	check(get_tree().paused and not (main.get_child(-1) is BannerPuzzle), "con dos trozos no se arma")
	await close_talk()
	check("Colina" in Relics.hint(main.world_data["flags"]), "la pista nombra lo que falta")
	await enter("pozo", "n")
	await slay()
	check(await cross("w") == "pozo", "sin bandera no se pasa al jefe")

	# Muro secreto roto con la sala sin limpiar: se ve el hueco, pero cerrado.
	await enter("colina", "s")
	main._on_wall_broken(Rooms.exit_of("colina", "tumba"))
	check(await cross("w") == "colina", "el muro secreto no salta el combate")
	player.global_position = Vector2(700, 480)
	await slay()
	await _take("trozo_colina", Rooms.ROOMS["colina"]["relics"][0]["at"], true)
	check(await cross("w") == "tumba", "limpia la sala, el muro deja pasar")

	# Armar la bandera.
	await enter("santuario", "e")
	player.global_position = main.room["mast"] + Vector2(0, 10)
	await press(KEY_F)
	var puzzle = main.get_child(-1)
	check(puzzle is BannerPuzzle, "con los tres, se arma")
	await press(KEY_ESCAPE)
	check(not get_tree().paused and not main.has_flag("bandera"), "se puede dejar a medias")
	await press(KEY_F)
	puzzle = main.get_child(-1)
	puzzle.grab()           # hueco 0: trozo 2, al final
	puzzle.move(1)
	puzzle.move(1)
	puzzle.grab()
	check(puzzle.order == [0, 1, 2] and not puzzle.done, "en orden, pero del reves: aun no")
	await press(KEY_F)
	puzzle.move(-2)
	check(puzzle.cursor == 0, "el cursor vuelve arriba")
	await press(KEY_F)
	check(puzzle.done, "en orden y del derecho: armada")
	await wait(2.4)
	check(main.has_flag("bandera") and get_tree().paused, "y aparece la orden de rendicion")
	await close_talk()
	check(JSON.stringify(GameState.read_save()).contains("\"bandera\""), "queda guardado")
	await enter("pozo", "n")
	check(await cross("w") == "estandarte", "la puerta del jefe se abre")

	# Recuerdos en el mapa.
	await enter("santuario", "e")
	await press(KEY_M)
	await press(KEY_R)
	check(main.get_child(-1)._memories, "R enseña los Recuerdos")
	await wait(0.1)
	await press(KEY_M)
	check(not get_tree().paused, "y M cierra")

	# Cargar la partida conserva lo limpiado.
	GameState.write_save(main.save_data())
	GameState.start_mode = "continue"
	await start()
	check("puerta" in main.world_data["cleared"] and main.has_flag("bandera"), "al cargar, sigue limpio y cosido")

	# Partida de antes de este cambio, con el Portaestandarte vencido.
	var old: Dictionary = main.save_data()
	for key in old:
		if old[key] is Dictionary and old[key].has("cleared"):
			old[key].erase("cleared")
			old[key]["flags"] = {"portaestandarte": true, "garfio": true}
	GameState.write_save(old)
	await start()
	check(main.world_data["cleared"].size() == 6 and main.has_flag("bandera"), "una partida vieja trae el Campo hecho (%d)" % main.world_data["cleared"].size())
	await enter("linde", "w")
	check(main.is_locked(), "y el Bosque por limpiar")

	# Modo de prueba del Campo: empieza de cero.
	await main.try_zone("campo")
	check(not main.has_flag("bandera") and main.world_data["cleared"].is_empty() and not main.has_flag("portaestandarte"), "la tecla 1 prueba el Campo de cero")
	GameState.trial = false

	GameState.delete_save()
	print("LOCK CHECK ", "OK" if failed == 0 else "FAIL (%d)" % failed)
	get_tree().quit(0 if failed == 0 else 1)


func _take(id: String, at: Vector2, free: bool) -> void:
	check(not main._obstacles.any(func(r: Rect2) -> bool: return r.has_point(at)), "%s esta a mano" % id)
	player.global_position = main._outside_crates(at + Vector2(0, 10))
	await press(KEY_F)
	check(main.has_flag(id) == free, "%s %s" % [id, "se recoge" if free else "defendido: no se coge"])
	await close_talk()


# Recorre las salas como un jugador: limpiar siempre es posible, salvo que se
# necesite el Garfio. Desde el principio hay que llegar a todo sin atascos.
func _story() -> void:
	var have := {}
	var reached := {"aldea": true}
	var grew := true
	while grew:
		grew = false
		for id in reached.keys():
			var home: Dictionary = Rooms.ROOMS[id]
			if home.has("hooks") and not have.has("garfio"):
				continue
			var gains: Array = home.get("relics", []).map(func(r: Dictionary) -> String: return r["id"])
			if home.has("mast") and Relics.found(have) == Relics.PIECES.size():
				gains.append("bandera")
			if home.has("boss"):
				var boss: String = home.get("boss_id", "portaestandarte")
				gains.append_array([boss, {"portaestandarte": "garfio", "maestro_yunque": "hoja_ardiente"}.get(boss, boss)])
			for exit in home["exits"]:
				if exit.get("secret", false):
					gains.append(exit["needs"])
			for gain in gains:
				grew = grew or not have.has(gain)
				have[gain] = true
			for exit in home["exits"]:
				if (not exit.has("needs") or have.has(exit["needs"])) and not reached.has(exit["to"]):
					reached[exit["to"]] = true
					grew = true
	check(reached.size() == Rooms.ROOMS.size(), "la historia llega a las %d salas" % reached.size())
	check(["portaestandarte", "madre_seda", "maestro_yunque", "dama_nieve"].all(func(b: String) -> bool: return have.has(b)), "y a los cuatro jefes")
