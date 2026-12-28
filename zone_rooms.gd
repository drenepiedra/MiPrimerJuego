@tool
extends RefCounted

# Salas de las zonas de fuera del Campo: Bosque de Seda, Las Forjas y Cumbres
# Blancas. Mismo formato que FIELD en rooms.gd, que las junta todas en ROOMS. De mas:
#  zone: pagina del mapa en la que sale (ver ZONES)
#  webs: telas que frenan hasta que se cortan con la espada
#  vents: grietas que echan fuego cada cierto tiempo
#  ice: lagos helados (elipse dentro del rectangulo) donde se resbala
#  boss_id: que jefe espera en "boss" (ver BOSSES en overworld.gd)

const ZONES := {
	"campo": {"title": "El Campo de las Banderas Rotas", "first": "aldea"},
	"bosque": {"title": "El Bosque de Seda", "first": "linde"},
	"forjas": {"title": "Las Forjas", "first": "escoria"},
	"cumbres": {"title": "Las Cumbres Blancas", "first": "paso"},
}

const ROOMS := {
	# ------------------------------------------------------- BOSQUE DE SEDA
	"linde": {
		"title": "La Linde Blanca", "zone": "bosque", "ground": "silk", "size": Vector2(1700, 850), "map": Rect2(2, 20, 18, 10),
		"exits": [{"side": "w", "at": 420.0, "to": "barranco"}, {"side": "e", "at": 430.0, "to": "capullos"}],
		"props": [
			["bamboo", 200, 240], ["bamboo", 460, 210, 0, true], ["silk_hut", 720, 290], ["webbed_bamboo", 980, 250], ["bamboo", 1240, 220, 0, true],
			["bamboo", 1480, 260], ["bamboo", 180, 740], ["webbed_bamboo", 520, 760, 0, true], ["bamboo", 860, 780], ["bamboo", 1180, 750, 0, true],
			["bamboo", 1520, 760], ["torii_silk", 330, 400], ["moss_lantern", 560, 330], ["moss_lantern", 1080, 560], ["cocoon", 890, 330], ["mushrooms", 1330, 250], ["mushrooms", 330, 660],
			["cocoon", 1390, 600, 1], ["stump", 690, 610],
		],
		"webs": [Vector2(620, 470), Vector2(1010, 430), Vector2(1300, 340), Vector2(1240, 610)],
		"cover": 2,
		"enemies": [["arana", 760, 440], ["arana", 940, 620], ["arana", 1150, 380], ["marioneta", 1380, 440], ["arana", 1440, 300]],
		"lore": [{"at": Vector2(470, 560), "prop": "sign", "text": [
			["CARTEL CUBIERTO DE HILO", "«No cortes el hilo si oyes que alguien canta al otro lado.»"],
			["CARTEL CUBIERTO DE HILO", "Debajo, con otra letra: «Cantaba con la voz de mi mujer»."],
		]}],
	},
	"capullos": {
		"title": "Jardín de los Capullos", "zone": "bosque", "ground": "silk", "size": Vector2(1900, 950), "map": Rect2(29, 19, 20, 12),
		"exits": [
			{"side": "w", "at": 450.0, "to": "linde"}, {"side": "n", "at": 900.0, "to": "hilandera"},
			{"side": "e", "at": 500.0, "to": "telar"},
		],
		"pits": [Rect2(560, 560, 330, 130)],
		"props": [
			["bamboo", 240, 230], ["webbed_bamboo", 520, 230], ["bamboo", 740, 200, 0, true], ["bamboo", 1080, 210], ["silk_tree", 1300, 300], ["webbed_bamboo", 1530, 230, 0, true],
			["bamboo", 1690, 240], ["bamboo", 200, 830, 0, true], ["bamboo", 1030, 860], ["bamboo", 1350, 850, 0, true], ["webbed_bamboo", 1660, 850],
			["cocoon", 380, 340], ["cocoon", 450, 370, 1], ["cocoon", 1150, 340, 1], ["cocoon", 1430, 340], ["mushrooms", 960, 760], ["mushrooms", 1800, 640, 0, true],
			["cocoon", 410, 730], ["cocoon", 1480, 640, 1], ["cocoon", 1550, 670], ["moss_lantern", 800, 330], ["moss_lantern", 1010, 330],
			["moss_lantern", 1700, 420], ["stump", 1120, 660],
		],
		"webs": [Vector2(560, 450), Vector2(1010, 540), Vector2(1240, 520), Vector2(1560, 480), Vector2(700, 380)],
		"cover": 3,
		"enemies": [["marioneta", 700, 460], ["arana", 480, 560], ["arana", 1000, 700], ["marioneta", 1300, 560], ["arana", 1420, 420],
			["arana", 1600, 580], ["arana", 1240, 760], ["marioneta", 1650, 700]],
		"chests": [{"id": "capullos", "at": Vector2(300, 640), "coins": 30, "item": "potion", "text": [
			["CAPULLO ABIERTO", "Dentro no hay nadie. Solo un zurrón de viaje y la forma de una persona, hueca, tejida por dentro."],
		]}],
	},
	"hilandera": {
		"title": "Santuario de la Hilandera", "zone": "bosque", "ground": "silk", "size": Vector2(1280, 760), "map": Rect2(32, 3, 13, 8),
		"exits": [
			{"side": "s", "at": 640.0, "to": "capullos"},
			{"side": "n", "at": 640.0, "to": "paso", "needs": "hoja_ardiente", "shut": "HIELO NEGRO CIERRA EL PASO. SOLO EL FUEGO LO ABRE"},
		],
		"shrine": Vector2(640, 400),
		"props": [
			["moss_lantern", 480, 360], ["moss_lantern", 800, 360], ["moss_lantern", 480, 560], ["moss_lantern", 800, 560], ["silk_tree", 230, 330],
			["bamboo", 1040, 290, 0, true], ["webbed_bamboo", 260, 640, 0, true], ["bamboo", 1090, 650], ["mushrooms", 380, 300], ["mushrooms", 950, 600],
		],
		"lore": [{"at": Vector2(960, 440), "prop": "grave", "text": [
			["RUECA DE PIEDRA", "Antes de ser la Madre fue hilandera. Tejió los mantos de las seis banderas con sus propias manos."],
			["RUECA DE PIEDRA", "Cuando se abrieron las puertas, tejió para esconder a sus hijos. No supo parar."],
		]}],
	},
	"telar": {
		"title": "El Gran Telar", "zone": "bosque", "ground": "silk", "size": Vector2(1500, 900), "map": Rect2(58, 18, 18, 12),
		"exits": [{"side": "w", "at": 480.0, "to": "capullos"}],
		"boss": Vector2(1000, 460), "boss_id": "madre_seda",
		"props": [
			["loom", 760, 220], ["webbed_bamboo", 360, 220], ["webbed_bamboo", 1160, 230, 0, true], ["bamboo", 1370, 300], ["bamboo", 180, 260, 0, true],
			["bamboo", 200, 800], ["silk_tree", 1340, 830], ["mushrooms", 480, 800], ["cocoon", 1300, 420, 1], ["cocoon", 1340, 640], ["cocoon", 300, 700, 1],
			["cocoon", 540, 250], ["cocoon", 960, 260, 1],
		],
		"cover": 2,
	},
	# ----------------------------------------------------------- LAS FORJAS
	"escoria": {
		"title": "Camino de Escoria", "zone": "forjas", "ground": "forge", "size": Vector2(1700, 850), "map": Rect2(4, 4, 18, 10),
		"exits": [{"side": "w", "at": 430.0, "to": "aldea"}, {"side": "s", "at": 1150.0, "to": "fundicion"}],
		"pits": [Rect2(500, 190, 330, 120), Rect2(620, 580, 300, 130), Rect2(1370, 420, 150, 220)],
		"vents": [Vector2(470, 450), Vector2(760, 440), Vector2(1020, 330), Vector2(1240, 560)],
		"props": [
			["furnace", 1080, 230], ["basalt", 300, 250], ["basalt", 390, 230, 0, true], ["great_sword", 1400, 300], ["basalt", 1580, 290, 0, true],
			["basalt", 240, 740, 0, true], ["basalt", 480, 760], ["sword_grave", 1250, 300], ["mine_cart", 360, 640], ["anvil", 960, 480], ["crucible", 900, 240],
			["basalt", 1540, 760],
		],
		"cover": 2,
		"enemies": [["ascua", 640, 420], ["ascua", 880, 390], ["herrero", 1120, 440], ["ascua", 1290, 420], ["ascua", 1060, 660]],
		"lore": [{"at": Vector2(260, 360), "prop": "sign", "text": [
			["PLACA DE HIERRO", "«Aquí se forjaron las seis puertas y las seis llaves.»"],
			["PLACA DE HIERRO", "La séptima llave la pidió un consejero con la cara tapada. Pagó por adelantado."],
		]}],
	},
	"fundicion": {
		"title": "La Fundición", "zone": "forjas", "ground": "forge", "size": Vector2(2000, 950), "map": Rect2(27, 21, 21, 12),
		"exits": [
			{"side": "n", "at": 620.0, "to": "escoria"}, {"side": "w", "at": 520.0, "to": "fuelles"},
			{"side": "e", "at": 500.0, "to": "yunque"},
		],
		"pits": [Rect2(1150, 0, 200, 950), Rect2(260, 700, 380, 110)],
		"hooks": [Vector2(1040, 500), Vector2(1450, 500)],
		"vents": [Vector2(520, 470), Vector2(780, 560), Vector2(900, 360), Vector2(1600, 420), Vector2(1720, 620)],
		"props": [
			["furnace", 320, 260], ["furnace", 900, 250, 0, true], ["great_sword", 1660, 290], ["crucible", 470, 260], ["crucible", 1480, 280], ["anvil", 640, 640],
			["anvil", 1580, 700], ["sword_grave", 800, 800], ["mine_cart", 1840, 760], ["basalt", 180, 840], ["basalt", 1000, 840, 0, true], ["basalt", 1470, 850],
			["basalt", 1860, 300, 0, true], ["bellows", 460, 400], ["bellows", 1780, 400, 0, true],
		],
		"cover": 3,
		"enemies": [["herrero", 760, 440], ["ascua", 480, 560], ["ascua", 880, 660], ["ascua", 700, 330], ["herrero", 1640, 540],
			["ascua", 1520, 380], ["ascua", 1760, 700], ["ascua", 940, 480]],
		"chests": [{"id": "fundicion", "at": Vector2(960, 700), "coins": 35, "item": "phoenix", "text": [
			["CAJA DE HERRAMIENTAS", "Una pluma de fénix metida entre las brasas. El herrero la usaba para encender el horno."],
		]}],
	},
	"fuelles": {
		"title": "Altar de los Fuelles", "zone": "forjas", "ground": "forge", "size": Vector2(1280, 720), "map": Rect2(2, 23, 13, 8),
		"exits": [{"side": "e", "at": 390.0, "to": "fundicion"}],
		"shrine": Vector2(560, 380),
		"props": [
			["bellows", 330, 300], ["bellows", 800, 300, 0, true], ["crucible", 420, 240], ["crucible", 700, 240], ["basalt", 220, 560],
			["basalt", 1040, 240, 0, true], ["anvil", 360, 560], ["mine_cart", 800, 580], ["sword_grave", 200, 300],
		],
		"lore": [{"at": Vector2(960, 540), "prop": "grave", "text": [
			["LÁPIDA DE HIERRO COLADO", "«Al Maestro le dijeron que sus espadas eran para defender la aldea. Contó las que volvieron: ninguna.»"],
		]}],
	},
	"yunque": {
		"title": "El Yunque Mayor", "zone": "forjas", "ground": "forge", "size": Vector2(1500, 900), "map": Rect2(58, 17, 18, 12),
		"exits": [{"side": "w", "at": 480.0, "to": "fundicion"}],
		"boss": Vector2(980, 460), "boss_id": "maestro_yunque",
		"props": [
			["furnace", 560, 230], ["furnace", 960, 230, 0, true], ["crucible", 400, 250], ["crucible", 1100, 250], ["bellows", 760, 220], ["basalt", 200, 280],
			["basalt", 1340, 300, 0, true], ["basalt", 220, 800, 0, true], ["basalt", 1330, 800], ["sword_grave", 1240, 720], ["sword_grave", 380, 740], ["great_sword", 1240, 290],
		],
		"cover": 3,
	},
	# ------------------------------------------------------ CUMBRES BLANCAS
	"paso": {
		"title": "El Paso Helado", "zone": "cumbres", "ground": "snow", "size": Vector2(1700, 900), "map": Rect2(43, 28, 18, 10),
		"exits": [{"side": "s", "at": 850.0, "to": "hilandera"}, {"side": "n", "at": 900.0, "to": "lago"}],
		"pits": [Rect2(300, 380, 330, 150), Rect2(1130, 330, 300, 150)],
		"props": [
			["snow_pine", 220, 260], ["snow_pine", 420, 230, 0, true], ["frost_tree", 640, 270], ["snow_pine", 1160, 230], ["snow_pine", 1440, 250, 0, true],
			["snow_pine", 200, 740, 0, true], ["snow_pine", 470, 790], ["snow_pine", 1260, 790, 0, true], ["snow_pine", 1530, 720], ["torii_snow", 860, 640],
			["snow_lantern", 700, 560], ["snow_lantern", 1020, 560], ["snow_rock", 560, 640], ["snow_wagon", 1420, 620], ["frost_tree", 340, 740], ["ice_crystal", 1500, 480], ["frozen_soldier", 1060, 350],
			["frozen_soldier", 720, 330, 1],
		],
		"cover": 2,
		"enemies": [["guardia", 900, 400], ["yuki", 520, 320], ["yuki", 1250, 600], ["guardia", 1100, 260], ["yuki", 700, 440]],
		"lore": [{"at": Vector2(400, 640), "prop": "grave", "text": [
			["SOLDADO DE HIELO", "Lleva la insignia de la quinta bandera. No murió luchando: se sentó a esperar una orden que nunca llegó."],
		]}],
	},
	"lago": {
		"title": "El Lago de Cristal", "zone": "cumbres", "ground": "snow", "size": Vector2(2000, 1000), "map": Rect2(36, 11, 22, 12),
		"exits": [
			{"side": "s", "at": 700.0, "to": "paso"}, {"side": "e", "at": 500.0, "to": "campana"},
			{"side": "w", "at": 480.0, "to": "nevada"},
		],
		"ice": [Rect2(420, 250, 1160, 520)],
		"props": [
			["snow_pine", 220, 260], ["snow_pine", 460, 220, 0, true], ["ice_cliff", 1000, 220], ["frost_tree", 740, 230], ["snow_pine", 1280, 210, 0, true], ["snow_pine", 1560, 230],
			["snow_pine", 1800, 260, 0, true], ["snow_pine", 260, 860], ["snow_wagon", 1120, 880], ["snow_pine", 1500, 880, 0, true], ["snow_pine", 1820, 840],
			["ice_crystal", 760, 420], ["ice_crystal", 1220, 600], ["ice_crystal", 1010, 380], ["frozen_soldier", 900, 640], ["frozen_soldier", 1340, 420, 1],
			["frozen_soldier", 330, 380], ["snow_rock", 380, 720], ["snow_rock", 1680, 680],
		],
		"cover": 2,
		"enemies": [["yuki", 820, 520], ["yuki", 1140, 480], ["guardia", 640, 560], ["guardia", 1400, 560], ["yuki", 1300, 320], ["guardia", 360, 560],
			["yuki", 560, 360], ["guardia", 1660, 420]],
		"chests": [{"id": "lago", "at": Vector2(1700, 300), "coins": 40, "item": "potion", "text": [
			["ZURRÓN CONGELADO", "Seis monedas atadas con una cuerda, dos vueltas. Alguien pensaba pagar el viaje de vuelta."],
		]}],
	},
	"campana": {
		"title": "Santuario de la Campana", "zone": "cumbres", "ground": "snow", "size": Vector2(1280, 760), "map": Rect2(65, 12, 13, 9),
		"exits": [{"side": "w", "at": 420.0, "to": "lago"}],
		"shrine": Vector2(640, 470),
		"props": [
			["bell", 640, 290], ["snow_lantern", 470, 400], ["snow_lantern", 810, 400], ["snow_pine", 250, 260], ["snow_pine", 1040, 280, 0, true],
			["snow_pine", 280, 660, 0, true], ["snow_pine", 1040, 660], ["snow_rock", 930, 520], ["frost_tree", 400, 300], ["snow_wagon", 1080, 480],
		],
		"lore": [{"at": Vector2(860, 610), "prop": "grave", "text": [
			["PLACA BAJO LA CAMPANA", "«Se toca una vez por cada nombre olvidado.» El badajo está gastado hasta la mitad."],
		]}],
	},
	"nevada": {
		"title": "El Salón de la Nevada", "zone": "cumbres", "ground": "snow", "size": Vector2(1500, 900), "map": Rect2(4, 9, 19, 12),
		"exits": [{"side": "e", "at": 480.0, "to": "lago"}],
		"boss": Vector2(560, 440), "boss_id": "dama_nieve",
		"ice": [Rect2(300, 270, 800, 420)],
		"props": [
			["throne", 700, 220], ["ice_crystal", 440, 240], ["ice_crystal", 960, 240], ["snow_lantern", 540, 230], ["snow_lantern", 860, 230], ["snow_pine", 200, 260],
			["frost_tree", 1300, 270], ["snow_pine", 200, 800, 0, true], ["snow_pine", 1310, 800], ["frozen_soldier", 1180, 340],
			["frozen_soldier", 1230, 620, 1], ["frozen_soldier", 240, 600], ["snow_rock", 420, 760],
		],
		"cover": 2,
	},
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
