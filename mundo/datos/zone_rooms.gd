@tool
extends RefCounted

# Las cuatro zonas del mundo y los caminos de las de fuera del Campo: Bosque de
# Seda, Las Forjas y Cumbres Blancas. Las salas son escenas de mundo/salas/ (ver rooms.gd).

const ZONES := {
	"campo": {"title": "El Campo de las Banderas Rotas", "first": "aldea"},
	"bosque": {"title": "El Bosque de Seda", "first": "linde"},
	"forjas": {"title": "Las Forjas", "first": "escoria"},
	"cumbres": {"title": "Las Cumbres Blancas", "first": "paso"},
}

# Caminos, igual que PLAN en ground_plan.gd.
const PLAN := {
	"linde": {"paths": [[Vector2(-20, 420), Vector2(330, 440), Vector2(700, 470), Vector2(1100, 460), Vector2(1400, 460), Vector2(1720, 430)]]},
	"capullos": {"paths": [
		[Vector2(-20, 450), Vector2(420, 480), Vector2(900, 460), Vector2(1400, 500), Vector2(1920, 500)],
		[Vector2(900, -20), Vector2(905, 240), Vector2(900, 460)],
	]},
	"hilandera": {"stone": true, "paths": [[Vector2(640, 860), Vector2(640, 440)], [Vector2(640, 380), Vector2(640, -20)]], "plazas": [[Vector2(640, 430), 160.0]]},
	"telar": {"paths": [[Vector2(-20, 480), Vector2(400, 480), Vector2(760, 490)]], "plazas": [[Vector2(800, 500), 210.0]]},
	"escoria": {"stone": true, "paths": [
		[Vector2(-20, 430), Vector2(420, 440), Vector2(840, 440), Vector2(1140, 480), Vector2(1150, 700), Vector2(1150, 950)],
	]},
	"fundicion": {"stone": true, "paths": [
		[Vector2(620, -20), Vector2(620, 260), Vector2(640, 500)], [Vector2(-20, 520), Vector2(400, 510), Vector2(640, 500), Vector2(1160, 510)],
		[Vector2(1340, 510), Vector2(1700, 500), Vector2(2020, 500)],
	]},
	"fuelles": {"stone": true, "paths": [[Vector2(1300, 390), Vector2(900, 400), Vector2(560, 410)]], "plazas": [[Vector2(560, 400), 150.0]]},
	"yunque": {"stone": true, "paths": [[Vector2(-20, 480), Vector2(400, 480), Vector2(760, 490)]], "plazas": [[Vector2(800, 500), 230.0]]},
	"paso": {"paths": [[Vector2(850, 1000), Vector2(860, 700), Vector2(870, 420), Vector2(900, -20)]]},
	"lago": {"paths": [
		[Vector2(700, 1100), Vector2(700, 820), Vector2(720, 700)], [Vector2(-20, 480), Vector2(300, 490), Vector2(480, 500)],
		[Vector2(1520, 500), Vector2(1720, 510), Vector2(2020, 500)],
	]},
	"campana": {"stone": true, "paths": [[Vector2(-20, 420), Vector2(300, 440), Vector2(640, 480)]], "plazas": [[Vector2(640, 470), 160.0]]},
	"nevada": {"paths": [[Vector2(1520, 480), Vector2(1200, 480), Vector2(1000, 480)]]},
}


static func zone_of(room: Dictionary) -> String:
	return room.get("zone", "campo")


# Dentro de la elipse helada que cabe en el rectangulo.
static func on_ice(room: Dictionary, at: Vector2) -> bool:
	for rect: Rect2 in room.get("ice", []):
		if ((at - rect.get_center()) / (rect.size * 0.5)).length() < 1.0:
			return true
	return false
