extends Node

# Comprueba que las escenas se ven solas en el editor (sala, torre, portada,
# tienda y enemigos) y que lo colocado en cada sala es valido.
# Ejecutar: godot --headless --path . res://tests/scenes_check.tscn

const Rooms := preload("res://mundo/datos/rooms.gd")
const Catalog := preload("res://interfaz/catalog.gd")

var failed := 0


func check(ok: bool, what: String) -> void:
	if not ok:
		failed += 1
		print("FALLO ", what)


func _ready() -> void:
	GameState.save_enabled = false
	var chests := []
	for id in Rooms.ids():
		var room: Node = load(Rooms.path_of(id)).instantiate()
		add_child(room)
		for piece in _pieces(room):
			if piece is Sprite2D:
				check(piece.texture != null, "%s: %s no tiene dibujo" % [id, piece.name])
		var data: Dictionary = Rooms.ROOMS[id]
		check(data == room.datos().merged({"zone": data["zone"]}), "%s: los datos cambian al entrar en escena" % id)
		for exit in data["exits"]:
			check(Rooms.exit_of(exit["to"], id) != {}, "%s: de %s no se vuelve" % [id, exit["to"]])
		for chest in data.get("chests", []):
			check(chest["id"] != "" and not chest["id"] in chests, "%s: clave de cofre repetida" % id)
			chests.append(chest["id"])
		room.free()

	for path in ["enemigos/enemy", "enemigos/field_enemy", "enemigos/zone_enemy", "enemigos/jefes/portaestandarte",
			"enemigos/jefes/madre_seda", "enemigos/jefes/maestro_yunque", "enemigos/jefes/dama_nieve"]:
		var foe: Node = load("res://%s.tscn" % path).instantiate()
		check(foe.get_node("Sprite").sprite_frames != null, path + ": sin dibujo en su escena")
		foe.free()

	var shop: Node = load("res://interfaz/shop.tscn").instantiate()
	add_child(shop)
	for item in Catalog.POWERS + Catalog.UPGRADES + Catalog.ITEMS:
		check(shop._cells.has(item["id"]), "tienda: falta poner %s en shop.tscn" % item["id"])
	shop.free()

	# F6 en una sala: entra en ella sin tocar la partida.
	GameState.trial_room = "telar"
	GameState.travel = {"arrive": "room", "world": {"flags": {"garfio": true}, "cleared": []}}
	var world: Node = load("res://mundo/overworld.tscn").instantiate()
	add_child(world)
	check(world.room_id == "telar", "F6 no entra en la sala")
	print("SCENES CHECK ", "OK" if failed == 0 else "FALLA (%d)" % failed)
	get_tree().quit(1 if failed else 0)


func _pieces(node: Node) -> Array:
	var found := []
	for child in node.get_children():
		if child.has_method("aportar"):
			found.append(child)
		found.append_array(_pieces(child))
	return found
