@tool
extends RefCounted

# Paleta y ambiente de cada suelo ("suelo" en las salas): dos o tres colores fuertes
# sobre un fondo oscuro. Lo usan ambiente.gd, overworld.gd, impacto.gd, la torre y los
# generadores de dibujos (tools/make_ambience_props.gd y make_room_grounds.gd).
#   flower: forma de la flor (spider, blossom, mushroom, thorn)
#   petals, leaves, stems, plumes: rampas de oscuro a claro
#   beam: luz que baja; burst: lo que salta al golpear; water: fondo, medio, claro, brillo
#   floor: piedra de la torre, de oscuro a claro

const DIR := "res://mundo/ambiente/dibujos/"
const DEFAULT := "lily"

const LOOKS := {
	# Noche añil, lirios rojos y agua turquesa.
	"lily": {
		"flower": "spider", "shade": Color8(9, 7, 22), "drifts": 15, "tufts": 26,
		"petals": [Color8(46, 10, 40), Color8(92, 14, 52), Color8(150, 22, 58), Color8(208, 38, 62), Color8(248, 76, 76), Color8(255, 150, 122), Color8(255, 220, 186)],
		"leaves": [Color8(46, 10, 40), Color8(92, 14, 52), Color8(150, 22, 58), Color8(208, 38, 62), Color8(248, 76, 76), Color8(255, 150, 122)],
		"stems": [Color8(12, 30, 48), Color8(18, 58, 70), Color8(34, 98, 96), Color8(72, 156, 134)],
		"moss": [Color8(12, 30, 48), Color8(16, 44, 60), Color8(18, 58, 70), Color8(26, 78, 84), Color8(34, 98, 96), Color8(72, 156, 134)],
		"plumes": [Color8(52, 52, 96), Color8(96, 98, 150), Color8(158, 164, 206), Color8(224, 230, 246)],
		"beam": Color(0.42, 0.56, 1.0, 0.13), "burst": [Color(0.96, 0.28, 0.33), Color(0.72, 0.12, 0.25), Color(1.0, 0.6, 0.48)],
		"water": [Color(0.055, 0.25, 0.37), Color(0.07, 0.31, 0.40), Color(0.13, 0.52, 0.56), Color(0.72, 0.98, 0.90)],
		"floor": [Color8(14, 11, 32), Color8(30, 22, 58), Color8(52, 36, 86), Color8(84, 58, 118), Color8(140, 98, 156), Color8(222, 176, 204)],
	},
	# Atardecer de vino y ciruela con hierba de oro.
	"dusk": {
		"flower": "spider", "shade": Color8(22, 7, 26), "drifts": 9, "tufts": 34,
		"petals": [Color8(72, 30, 58), Color8(120, 56, 74), Color8(178, 98, 92), Color8(222, 150, 118), Color8(250, 204, 160), Color8(255, 232, 206), Color8(255, 250, 236)],
		"leaves": [Color8(44, 18, 46), Color8(84, 36, 54), Color8(136, 66, 54), Color8(190, 108, 56), Color8(236, 162, 70), Color8(255, 214, 118)],
		"stems": [Color8(50, 24, 50), Color8(88, 46, 56), Color8(140, 84, 62), Color8(196, 134, 76)],
		"plumes": [Color8(110, 58, 58), Color8(182, 112, 62), Color8(240, 178, 84), Color8(255, 230, 156)],
		"beam": Color(1.0, 0.52, 0.34, 0.13), "burst": [Color(1.0, 0.76, 0.36), Color(0.86, 0.34, 0.3), Color(1.0, 0.94, 0.72)],
		"water": [Color(0.24, 0.07, 0.2), Color(0.32, 0.1, 0.24), Color(0.62, 0.22, 0.3), Color(1.0, 0.78, 0.56)],
		"floor": [Color8(24, 10, 32), Color8(46, 20, 48), Color8(80, 38, 60), Color8(126, 66, 66), Color8(192, 118, 78), Color8(255, 206, 128)],
	},
	# Noche tranquila: jardin verde azulado, hortensias y faroles de oro.
	"village": {
		"flower": "blossom", "shade": Color8(7, 14, 28), "drifts": 10, "tufts": 14,
		"petals": [Color8(38, 26, 84), Color8(62, 44, 132), Color8(92, 72, 184), Color8(128, 112, 226), Color8(172, 162, 250), Color8(214, 208, 255), Color8(246, 242, 255)],
		"leaves": [Color8(8, 24, 38), Color8(12, 44, 54), Color8(20, 72, 70), Color8(38, 106, 84), Color8(76, 150, 102), Color8(134, 196, 128)],
		"stems": [Color8(10, 32, 44), Color8(18, 60, 62), Color8(36, 98, 80), Color8(82, 154, 104)],
		"plumes": [Color8(64, 40, 116), Color8(110, 78, 178), Color8(166, 132, 226), Color8(226, 204, 255)],
		"beam": Color(0.5, 0.66, 1.0, 0.09), "burst": [Color(0.68, 0.62, 1.0), Color(0.4, 0.32, 0.8), Color(1.0, 0.86, 0.5)],
		"water": [Color(0.05, 0.2, 0.34), Color(0.07, 0.27, 0.4), Color(0.16, 0.46, 0.58), Color(0.8, 0.94, 1.0)],
		"floor": [Color8(12, 14, 40), Color8(24, 26, 70), Color8(42, 44, 104), Color8(66, 76, 146), Color8(104, 132, 196), Color8(176, 220, 244)],
	},
	# Bosque esmeralda, setas de luz y brotes magenta.
	"silk": {
		"flower": "mushroom", "shade": Color8(4, 14, 24), "drifts": 12, "tufts": 22,
		"petals": [Color8(10, 52, 72), Color8(16, 92, 104), Color8(28, 142, 136), Color8(58, 200, 170), Color8(124, 244, 204), Color8(200, 255, 232), Color8(246, 255, 250)],
		"leaves": [Color8(6, 22, 36), Color8(8, 42, 54), Color8(12, 68, 70), Color8(24, 102, 88), Color8(58, 148, 110), Color8(122, 200, 142)],
		"stems": [Color8(8, 32, 46), Color8(12, 60, 66), Color8(26, 100, 90), Color8(66, 158, 122)],
		"plumes": [Color8(84, 18, 76), Color8(150, 34, 112), Color8(222, 66, 148), Color8(255, 158, 206)],
		"beam": Color(0.3, 1.0, 0.78, 0.1), "burst": [Color(0.5, 1.0, 0.82), Color(0.9, 0.28, 0.6), Color(0.92, 1.0, 0.98)],
		"water": [Color(0.02, 0.2, 0.2), Color(0.03, 0.28, 0.26), Color(0.1, 0.55, 0.44), Color(0.75, 1.0, 0.85)],
		"floor": [Color8(6, 18, 34), Color8(10, 38, 52), Color8(16, 66, 70), Color8(30, 104, 92), Color8(78, 164, 124), Color8(178, 240, 184)],
	},
	# Roca purpura, lava naranja y zarzas con la punta encendida.
	"forge": {
		"flower": "thorn", "shade": Color8(14, 5, 18), "drifts": 11, "tufts": 20,
		"petals": [Color8(66, 16, 44), Color8(126, 24, 44), Color8(196, 46, 36), Color8(244, 96, 34), Color8(255, 160, 58), Color8(255, 216, 116), Color8(255, 246, 204)],
		"leaves": [Color8(18, 8, 24), Color8(34, 15, 40), Color8(56, 26, 56), Color8(84, 40, 72), Color8(122, 60, 84), Color8(172, 92, 92)],
		"stems": [Color8(24, 10, 30), Color8(46, 20, 48), Color8(80, 36, 62), Color8(132, 62, 72)],
		"plumes": [Color8(110, 26, 50), Color8(196, 52, 40), Color8(255, 124, 42), Color8(255, 214, 120)],
		"beam": Color(1.0, 0.4, 0.2, 0.08), "burst": [Color(1.0, 0.62, 0.2), Color(0.9, 0.24, 0.16), Color(1.0, 0.92, 0.6)],
		"water": [Color(0.3, 0.05, 0.08), Color(0.6, 0.14, 0.08), Color(0.95, 0.4, 0.12), Color(1.0, 0.9, 0.5)],
		"floor": [Color8(20, 8, 26), Color8(42, 16, 44), Color8(74, 28, 56), Color8(122, 48, 58), Color8(196, 88, 56), Color8(255, 178, 90)],
	},
	# Nieve azul de noche, hielo cian y ciruelos rosas.
	"snow": {
		"flower": "blossom", "shade": Color8(10, 14, 48), "drifts": 10, "tufts": 20,
		"petals": [Color8(96, 24, 84), Color8(156, 40, 108), Color8(214, 70, 136), Color8(248, 116, 166), Color8(255, 168, 198), Color8(255, 212, 226), Color8(255, 246, 248)],
		"leaves": [Color8(24, 32, 84), Color8(38, 56, 122), Color8(62, 92, 166), Color8(104, 142, 208), Color8(168, 200, 238), Color8(232, 244, 255)],
		"stems": [Color8(26, 30, 76), Color8(44, 58, 116), Color8(78, 104, 168), Color8(138, 176, 220)],
		"plumes": [Color8(60, 92, 170), Color8(106, 160, 220), Color8(170, 220, 246), Color8(240, 252, 255)],
		"beam": Color(0.5, 0.82, 1.0, 0.12), "burst": [Color(0.7, 0.94, 1.0), Color(1.0, 0.46, 0.66), Color(1.0, 1.0, 1.0)],
		"water": [Color(0.04, 0.14, 0.38), Color(0.06, 0.22, 0.5), Color(0.18, 0.5, 0.8), Color(0.85, 0.98, 1.0)],
		"floor": [Color8(14, 16, 54), Color8(26, 36, 92), Color8(46, 66, 136), Color8(78, 112, 184), Color8(134, 178, 224), Color8(224, 244, 255)],
	},
}


static func of(ground: String) -> Dictionary:
	return LOOKS.get(ground, LOOKS[DEFAULT])


static func sheet(ground: String, file: String) -> Texture2D:
	return load("%s%s_%s.png" % [DIR, ground if LOOKS.has(ground) else DEFAULT, file])
