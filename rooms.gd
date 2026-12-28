@tool
extends RefCounted

# Las salas del mundo: medidas, salidas, escenario, enemigos y textos.
# Las construye overworld.gd; map_screen.gd usa "map" para dibujar el mapa.
#
#  exits: lado (w, e, n, s), "at" = centro de la abertura en ese lado, sala a la que da.
#         "needs" = marca de la partida sin la que sigue cerrada; "shut" = que se lee al probarla;
#         "secret" = muro agrietado que se rompe con la espada.
#  props: [dibujo, x, y de los pies, fotograma, espejo] (ver PROPS en overworld.gd).
#  relics: objetos de la historia que se recogen (ver relics.gd); "after" = marca sin la que no salen.
#  mast: mastil donde se arma la Primera Bandera.
#  cover: cuantas cajas, carros o barricadas se reparten al azar en cada visita.

const ZoneRooms := preload("res://zone_rooms.gd")
const START := "aldea"
const EXIT_WIDTH := 150.0

# La aldea y el Campo. Las demas zonas estan en zone_rooms.gd.
const FIELD := {
	"aldea": {
		"title": "Aldea de los Faroles", "size": Vector2(1700, 900), "ground": "village", "map": Rect2(60, 16, 16, 9),
		"exits": [
			{"side": "w", "at": 560.0, "to": "puerta"},
			{"side": "e", "at": 520.0, "to": "escoria", "needs": "garfio", "shut": "SIN ALGO CON QUE CRUZAR LA LAVA, NO SE PASA A LAS FORJAS"},
		],
		"shrine": Vector2(900, 560),
		"tower": Vector2(1370, 330),
		"npcs": [
			{"id": "hana", "name": "HANA, LA FAROLERA", "at": Vector2(740, 470)},
			{"id": "tobei", "name": "TOBEI, SOLDADO VIEJO", "at": Vector2(330, 652), "flip": true, "seated": true, "half": 26.0},
		],
		"props": [
			["house_a", 300, 330], ["house_b", 760, 310], ["house_a", 1390, 800, 0, true], ["house_c", 620, 850],
			["well", 1080, 420], ["campfire", 250, 660], ["maple", 535, 300], ["maple", 1610, 640], ["maple", 868, 845], ["stall", 640, 480],
			["lantern", 170, 480], ["lantern", 430, 470], ["lantern", 1030, 660], ["lantern", 1240, 385],
			["lantern", 1500, 385], ["lantern", 330, 790], ["lantern", 1180, 600], ["paper_lanterns", 1130, 240],
			["fence", 100, 380], ["fence", 100, 740], ["cat", 850, 345],
		],
	},
	"puerta": {
		"title": "Puerta Caída", "size": Vector2(1280, 720), "map": Rect2(48, 17, 9, 6),
		"exits": [{"side": "e", "at": 390.0, "to": "aldea"}, {"side": "w", "at": 390.0, "to": "trincheras"}],
		"props": [
			["palisade", 700, 180], ["palisade", 700, 270], ["palisade", 796, 180], ["palisade", 700, 560], ["palisade", 700, 640],
			["banner_red", 610, 250], ["banner_red", 610, 580], ["dead_tree", 1090, 220], ["weapons", 520, 360, 0],
			["weapons", 860, 500, 3], ["weapons", 330, 560, 2], ["campfire", 960, 590],
		],
		"cover": 2,
		"enemies": [["ashigaru", 430, 250], ["ashigaru", 300, 470], ["cuervo", 500, 560], ["mastin", 240, 360], ["mastin", 420, 620]],
		"lore": [{"at": Vector2(960, 300), "prop": "grave", "text": [
			["PIEDRA GRABADA", "«Aquí juró el ejército de las seis banderas. Aquí se rompió el juramento.»"],
			["PIEDRA GRABADA", "Debajo hay seis nombres. El último está raspado con un cuchillo."],
		]}],
	},
	"trincheras": {
		"title": "Las Trincheras", "ground": "lily", "size": Vector2(2000, 900), "map": Rect2(28, 16, 17, 8),
		"exits": [
			{"side": "e", "at": 450.0, "to": "puerta"}, {"side": "w", "at": 450.0, "to": "santuario"},
			{"side": "n", "at": 700.0, "to": "colina"}, {"side": "s", "at": 1200.0, "to": "carros"},
		],
		"pits": [Rect2(300, 210, 270, 100), Rect2(470, 590, 520, 110), Rect2(980, 230, 480, 110), Rect2(1600, 560, 110, 210)],
		"props": [
			["banner_red", 880, 420], ["banner_blue", 1540, 300], ["banner_red", 250, 640], ["barricade", 820, 200],
			["barricade", 1370, 520], ["weapons", 640, 420, 1], ["weapons", 1130, 460, 3], ["weapons", 1760, 300, 0],
			["weapons", 380, 780, 2], ["dead_tree", 1800, 250], ["campfire", 1290, 700],
		],
		"cover": 4,
		"enemies": [["ashigaru", 1480, 440], ["ashigaru", 1080, 620], ["arquero", 820, 480], ["ashigaru", 620, 440], ["arquero", 380, 480],
			["mastin", 1500, 640], ["mastin", 1380, 420], ["cuervo", 720, 520], ["mastin", 260, 420], ["ronin", 1180, 480]],
		"relics": [{"id": "trozo_trincheras", "at": Vector2(170, 260)}],
	},
	"colina": {
		"title": "Colina de los Cuervos", "size": Vector2(1600, 800), "map": Rect2(30, 6, 13, 7),
		"exits": [
			{"side": "s", "at": 800.0, "to": "trincheras"},
			{"side": "w", "at": 400.0, "to": "tumba", "secret": true, "needs": "muro_roto", "shut": ""},
		],
		"walls": [Rect2(420, 230, 230, 90), Rect2(960, 380, 260, 90)],
		"props": [
			["dead_tree", 260, 260], ["dead_tree", 800, 330], ["dead_tree", 1380, 300], ["grave", 560, 480], ["grave", 660, 520],
			["grave", 760, 490], ["grave", 1080, 600], ["grave", 1180, 640], ["grave", 1290, 590], ["banner_white", 1240, 250],
			["weapons", 460, 600, 0], ["weapons", 960, 660, 0], ["weapons", 200, 520, 0], ["weapons", 160, 600, 2],
		],
		"cover": 2,
		"enemies": [["cuervo", 360, 320], ["cuervo", 760, 420], ["cuervo", 1260, 480], ["cuervo", 1050, 250], ["arquero", 1420, 440], ["ashigaru", 520, 420],
			["mastin", 1340, 660], ["mastin", 340, 640], ["ronin", 720, 620], ["ronin", 1120, 560]],
		"relics": [{"id": "trozo_colina", "at": Vector2(1470, 610)}],
		"lore": [{"at": Vector2(300, 400), "prop": "grave", "text": [
			["TUMBA SIN ADORNOS", "«Los cuervos no vienen por los muertos. Vienen por el que sigue de pie al otro lado del muro.»"],
		]}],
	},
	"carros": {
		"title": "Los Carros Quemados", "size": Vector2(1800, 900), "map": Rect2(31, 27, 15, 8),
		"exits": [
			{"side": "n", "at": 700.0, "to": "trincheras"}, {"side": "w", "at": 480.0, "to": "pozo"},
			{"side": "e", "at": 450.0, "to": "barranco"},
		],
		"props": [
			["cart", 380, 290], ["cart", 1120, 250, 0, true], ["cart", 1430, 700], ["cart", 500, 760, 0, true], ["campfire", 480, 270],
			["campfire", 1220, 270], ["campfire", 1330, 720], ["campfire", 600, 750], ["banner_red", 900, 330], ["banner_red", 1010, 330],
			["weapons", 780, 600, 1], ["weapons", 1200, 540, 2], ["dead_tree", 1620, 260], ["barricade", 260, 650],
		],
		"cover": 4,
		"enemies": [["capitan", 920, 560], ["ashigaru", 640, 480], ["ashigaru", 1260, 480], ["arquero", 1560, 560],
			["mastin", 760, 700], ["mastin", 1080, 400], ["mastin", 1500, 420], ["ronin", 1300, 380], ["ronin", 380, 420]],
		"relics": [{"id": "trozo_carros", "at": Vector2(920, 560), "after": "capitan"}],
	},
	"barranco": {
		"title": "El Barranco", "size": Vector2(1700, 800), "map": Rect2(49, 27, 14, 7),
		"exits": [
			{"side": "w", "at": 400.0, "to": "carros"},
			{"side": "e", "at": 400.0, "to": "linde"},
		],
		"pits": [Rect2(540, 0, 240, 800), Rect2(1060, 0, 250, 800)],
		"hooks": [Vector2(430, 420), Vector2(890, 420), Vector2(960, 420), Vector2(1420, 420)],
		"props": [
			["banner_blue", 330, 250], ["dead_tree", 200, 680], ["dead_tree", 920, 230], ["weapons", 420, 610, 1], ["weapons", 900, 680, 3],
			["banner_white", 1500, 260], ["dead_tree", 1560, 720],
		],
		"enemies": [["cuervo", 380, 560], ["arquero", 900, 600], ["cuervo", 960, 280], ["ashigaru", 1450, 600],
			["mastin", 250, 520], ["mastin", 1540, 560], ["ronin", 1390, 250]],
		"chests": [{"id": "barranco", "at": Vector2(1530, 430), "coins": 25, "item": "phoenix", "text": [
			["OFRENDA DEL BARRANCO", "Alguien cruzó antes que tú y dejó aquí todo lo que llevaba. Una pluma de fénix todavía está tibia."],
			["OFRENDA DEL BARRANCO", "Más allá solo hay hilos blancos entre los árboles. Se mueven cuando no hay viento."],
		]}],
		"lore": [{"at": Vector2(250, 330), "prop": "sign", "text": [
			["CARTEL ASTILLADO", "«Puente al Bosque de Seda.» El puente ya no está. Quedan los postes con argolla de los enganchadores."],
		]}],
	},
	"santuario": {
		"title": "Santuario del Juramento", "size": Vector2(1280, 720), "map": Rect2(14, 17, 11, 6),
		"exits": [{"side": "e", "at": 390.0, "to": "trincheras"}, {"side": "s", "at": 640.0, "to": "pozo"}],
		"shrine": Vector2(640, 340),
		"mast": Vector2(360, 420),
		"props": [
			["lantern", 510, 300], ["lantern", 770, 300], ["lantern", 510, 480], ["lantern", 770, 480], ["banner_white", 400, 240],
			["banner_white", 880, 240], ["dead_tree", 230, 330], ["dead_tree", 1040, 220], ["weapons", 320, 520, 0], ["weapons", 960, 560, 2],
		],
	},
	"tumba": {
		"title": "Tumba sin Nombre", "size": Vector2(1280, 720), "map": Rect2(1, 7, 11, 6),
		"exits": [
			{"side": "e", "at": 390.0, "to": "colina"},
			{"side": "s", "at": 640.0, "to": "estandarte", "needs": "portaestandarte", "shut": "ALGO AL OTRO LADO SOSTIENE LA PUERTA"},
		],
		"walls": [Rect2(300, 210, 90, 260), Rect2(890, 210, 90, 80)],
		"props": [
			["lantern", 500, 330], ["lantern", 780, 330], ["banner_blue", 560, 210], ["banner_blue", 680, 210], ["dead_tree", 200, 600],
			["weapons", 460, 480, 0], ["weapons", 820, 480, 0], ["weapons", 540, 560, 0], ["weapons", 740, 560, 0],
		],
		"chests": [{"id": "tumba", "prop": "grave", "frame": 1, "at": Vector2(640, 380), "coins": 40, "item": "potion", "text": [
			["TUMBA SIN NOMBRE", "Un sombrero verde, igual que el tuyo. La misma mella en el ala. La misma cuerda atada dos veces."],
			["TUMBA SIN NOMBRE", "«Al que abrió las puertas. Que nadie diga su nombre, para que no pueda volver.»"],
			["TUMBA SIN NOMBRE", "La tierra está removida desde dentro."],
		]}],
	},
	"pozo": {
		"title": "El Pozo de las Lanzas", "size": Vector2(1500, 850), "map": Rect2(13, 26, 15, 8),
		"exits": [
			{"side": "n", "at": 500.0, "to": "santuario"}, {"side": "e", "at": 480.0, "to": "carros"},
			{"side": "w", "at": 430.0, "to": "estandarte", "needs": "bandera", "shut": "NADIE PASA SIN LA PRIMERA BANDERA"},
		],
		"pits": [Rect2(640, 330, 300, 170)],
		"traps": [
			Vector2(420, 340), Vector2(420, 410), Vector2(420, 480), Vector2(420, 550), Vector2(760, 230), Vector2(830, 230),
			Vector2(760, 610), Vector2(830, 610), Vector2(1100, 400), Vector2(1100, 470), Vector2(1100, 540),
		],
		"props": [
			["banner_red", 250, 300], ["banner_red", 250, 600], ["weapons", 560, 640, 1], ["weapons", 1010, 280, 1], ["dead_tree", 1300, 250],
			["weapons", 1220, 700, 2], ["barricade", 520, 760], ["banner_blue", 1010, 740],
		],
		"cover": 2,
		"enemies": [["ashigaru", 1240, 560], ["cuervo", 940, 260], ["arquero", 560, 580], ["ashigaru", 300, 440], ["cuervo", 1000, 660],
			["mastin", 1180, 680], ["mastin", 1320, 380], ["ronin", 790, 700], ["ronin", 480, 260]],
	},
	"estandarte": {
		"title": "La Última Bandera", "size": Vector2(1500, 860), "map": Rect2(0, 26, 10, 9),
		"exits": [
			{"side": "e", "at": 430.0, "to": "pozo"},
			{"side": "n", "at": 750.0, "to": "tumba", "needs": "portaestandarte", "shut": "LA PUERTA SE ABRE SI CAE EL PORTAESTANDARTE"},
		],
		"boss": Vector2(620, 400),
		"props": [
			["banner_red", 200, 230], ["banner_red", 380, 200], ["banner_red", 560, 200], ["banner_red", 960, 200], ["banner_red", 1140, 200],
			["banner_red", 1320, 230], ["banner_red", 180, 700], ["banner_red", 1320, 720], ["weapons", 300, 560, 1], ["weapons", 520, 740, 0],
			["weapons", 1010, 720, 2], ["weapons", 1220, 600, 3], ["weapons", 840, 780, 1],
		],
		"cover": 3,
	},
}

static var ROOMS: Dictionary = FIELD.merged(ZoneRooms.ROOMS)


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
