@tool
extends RefCounted

# Las salas del mundo. Cada una es una escena de mundo/salas/<zona>/<sala>.tscn,
# que se ve y se edita en la vista 2D; aqui se leen todas y se juntan en ROOMS.
# Las construye overworld.gd; map_screen.gd usa "map" para dibujar el mapa.
#
# Sala nueva: duplicar una escena en la carpeta de su zona, apuntar su nombre en
# SALAS, darle camino en ground_plan.gd (o zone_rooms.gd) y pintar su suelo con
# tools/make_room_grounds.gd.
#
# Lo que hay en cada ROOMS[sala] (lo rellenan las piezas de mundo/piezas/):
#  exits: lado (w, e, n, s), "at" = centro de la abertura en ese lado, sala a la que da.
#         "needs" = marca de la partida sin la que sigue cerrada; "shut" = que se lee al probarla;
#         "secret" = muro agrietado que se rompe con la espada.
#  props: [dibujo, x, y de los pies, fotograma, espejo] (ver scenery_props.gd).
#  pits, walls, ice: rectangulos. hooks, traps, webs, vents: puntos.
#  enemies: [tipo, x, y]. boss y boss_id: donde espera el jefe y cual es.
#  relics: objetos de la historia que se recogen (ver relics.gd); "after" = marca sin la que no salen.
#  mast: mastil donde se arma la Primera Bandera.
#  cover: cuantas cajas, carros o barricadas se reparten al azar en cada visita.

const ZoneRooms := preload("res://mundo/datos/zone_rooms.gd")
const START := "aldea"
const EXIT_WIDTH := 150.0
const SCENE := "res://mundo/salas/%s/%s.tscn"
const SALAS := {
	"campo": ["aldea", "puerta", "trincheras", "colina", "carros", "barranco", "santuario", "tumba", "pozo", "estandarte"],
	"bosque": ["linde", "capullos", "hilandera", "telar"],
	"forjas": ["escoria", "fundicion", "fuelles", "yunque"],
	"cumbres": ["paso", "lago", "campana", "nevada"],
}

# Se leen la primera vez que alguien las pide.
static var ROOMS: Dictionary:
	get:
		if _rooms.is_empty():
			_rooms = _read()
		return _rooms
static var _rooms := {}


static func _read() -> Dictionary:
	var rooms := {}
	for zone in SALAS:
		for id in SALAS[zone]:
			var scene: Node = load(path_of(id)).instantiate()
			rooms[id] = scene.datos()
			rooms[id]["zone"] = zone
			scene.free()
	return rooms


static func path_of(id: String) -> String:
	for zone in SALAS:
		if id in SALAS[zone]:
			return SCENE % [zone, id]
	return ""


static func ids() -> Array:
	var all := []
	for zone in SALAS:
		all.append_array(SALAS[zone])
	return all


static func title_of(id: String) -> String:
	return ROOMS.get(id, ROOMS[START])["title"]


static func exit_of(id: String, to: String) -> Dictionary:
	for exit in ROOMS[id]["exits"]:
		if exit["to"] == to:
			return exit
	return {}


# Punto del borde de la sala donde esta la abertura.
static func exit_point(id: String, exit: Dictionary) -> Vector2:
	var size: Vector2 = ROOMS[id]["size"]
	match exit["side"]:
		"w":
			return Vector2(0, exit["at"])
		"e":
			return Vector2(size.x, exit["at"])
		"n":
			return Vector2(exit["at"], 0)
		_:
			return Vector2(exit["at"], size.y)


# Hacia dentro de la sala desde ese lado.
static func inward(side: String) -> Vector2:
	return {"w": Vector2.RIGHT, "e": Vector2.LEFT, "n": Vector2.DOWN, "s": Vector2.UP}[side]
