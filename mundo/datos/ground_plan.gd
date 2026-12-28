@tool
extends RefCounted

# Por donde pasan los caminos de cada sala. Lo usan el dibujo del suelo
# (tools/make_room_grounds.gd) y overworld.gd, para no plantar hierba encima.
# Si cambian las salidas, los pozos o el escenario de una sala (mundo/salas/),
# hay que repasar su camino y volver a generar los suelos.

const Rooms := preload("res://mundo/datos/rooms.gd")

# Lineas de puntos, en medidas de la sala. "stone": losas; si no, tierra pisada.
const FIELD := {
	"aldea": {"stone": true, "paths": [
		[Vector2(-20, 560), Vector2(240, 545), Vector2(470, 570), Vector2(740, 600), Vector2(900, 610)],
		[Vector2(330, 552), Vector2(306, 440), Vector2(300, 325)],
		[Vector2(880, 590), Vector2(800, 460), Vector2(770, 305)],
		[Vector2(900, 610), Vector2(1080, 520), Vector2(1290, 470), Vector2(1370, 325)],
		[Vector2(1290, 470), Vector2(1480, 505), Vector2(1720, 520)],
		[Vector2(1000, 580), Vector2(1200, 640), Vector2(1260, 740)],
	], "plazas": [[Vector2(900, 575), 118.0], [Vector2(1370, 370), 84.0]]},
	"puerta": {"paths": [[Vector2(1300, 390), Vector2(1000, 400), Vector2(620, 420), Vector2(300, 380), Vector2(-20, 390)]]},
	"trincheras": {"stone": true, "paths": [
		[Vector2(2020, 450), Vector2(1560, 440), Vector2(1060, 480), Vector2(740, 440), Vector2(360, 450), Vector2(-20, 450)],
		[Vector2(700, -20), Vector2(690, 240), Vector2(740, 440)],
		[Vector2(1200, 1000), Vector2(1200, 720), Vector2(1160, 470)],
	]},
	"colina": {"paths": [
		[Vector2(800, 900), Vector2(800, 620), Vector2(700, 430), Vector2(480, 390), Vector2(310, 440)],
		[Vector2(800, 600), Vector2(1060, 520), Vector2(1330, 500)],
	]},
	"carros": {"paths": [
		[Vector2(-20, 480), Vector2(420, 500), Vector2(900, 470), Vector2(1380, 490), Vector2(1820, 450)],
		[Vector2(700, -20), Vector2(690, 240), Vector2(800, 470)],
	]},
	"barranco": {"paths": [
		[Vector2(-20, 400), Vector2(280, 420), Vector2(560, 415)],
		[Vector2(760, 415), Vector2(1080, 415)],
		[Vector2(1290, 415), Vector2(1500, 440), Vector2(1720, 400)],
	]},
	"santuario": {"stone": true, "paths": [
		[Vector2(1300, 390), Vector2(980, 400), Vector2(640, 390)], [Vector2(640, 820), Vector2(645, 560), Vector2(640, 390)],
	], "plazas": [[Vector2(640, 385), 150.0]]},
	"tumba": {"stone": true, "paths": [
		[Vector2(1300, 390), Vector2(960, 400), Vector2(640, 420)], [Vector2(640, 820), Vector2(640, 420)],
	], "plazas": [[Vector2(640, 400), 110.0]]},
	"pozo": {"paths": [
		[Vector2(1520, 480), Vector2(1220, 500), Vector2(1000, 570), Vector2(720, 580), Vector2(540, 480), Vector2(300, 440), Vector2(-20, 430)],
		[Vector2(500, -20), Vector2(520, 220), Vector2(540, 480)],
	]},
	"estandarte": {"paths": [
		[Vector2(1520, 430), Vector2(1080, 440), Vector2(620, 420)], [Vector2(750, -20), Vector2(740, 220), Vector2(660, 400)],
	], "plazas": [[Vector2(620, 420), 170.0]]},
}
const HALF_WIDTH := 46.0
static var PLAN: Dictionary = FIELD.merged(Rooms.ZoneRooms.PLAN)


# Distancia al borde del camino mas cercano: negativa si se esta encima.
static func path_distance(id: String, at: Vector2) -> float:
	var best := INF
	for line in PLAN[id]["paths"]:
		for i in line.size() - 1:
			best = minf(best, at.distance_to(Geometry2D.get_closest_point_to_segment(at, line[i], line[i + 1])) - HALF_WIDTH)
	for plaza in PLAN[id].get("plazas", []):
		best = minf(best, at.distance_to(plaza[0]) - plaza[1])
	return best


# Distancia al barranco, trinchera o muro mas cercano.
static func hole_distance(id: String, at: Vector2) -> float:
	var best := INF
	for list in ["pits", "walls"]:
		for rect: Rect2 in Rooms.ROOMS[id].get(list, []):
			best = minf(best, at.distance_to(at.clamp(rect.position, rect.end)))
	return best
