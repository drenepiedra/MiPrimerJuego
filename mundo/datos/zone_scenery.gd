@tool
extends RefCounted

# Aspecto de las zonas nuevas: escenario, bordes, plantas, coberturas y aire.
# overworld.gd lo suma a lo del Campo y la aldea.
# Dibujos creados con tools/make_zone_props.gd, make_zone_landmarks.gd (piezas grandes)
# y make_room_grounds.gd.

const DIR := "res://assets/world/zonas/"
const LAVA_TEX := preload("res://assets/world/zonas/lava.png")
const LAVA_SHADER := preload("res://mundo/objetos/lava.gdshader")
const BANKS := {"lily": preload("res://assets/world/bank_lily.png"), "dusk": preload("res://assets/world/bank_dusk.png"), "village": preload("res://assets/world/bank_village.png"), "silk": preload("res://assets/world/bank_silk.png"), "forge": preload("res://assets/world/bank_forge.png"), "snow": preload("res://assets/world/bank_snow.png")}
const RIMS := {"lily": preload("res://assets/world/rim_lily.png"), "dusk": preload("res://assets/world/rim_dusk.png"), "village": preload("res://assets/world/rim_village.png"), "silk": preload("res://assets/world/rim_silk.png"), "forge": preload("res://assets/world/rim_forge.png"), "snow": preload("res://assets/world/rim_snow.png")}
const PLANTS_TEX := preload("res://assets/world/zonas/plants.png")
const PLANT_ROWS := 9
const PLANTS := {"silk": [0, 0, 0, 1, 1, 2], "forge": [3, 3, 4, 5], "snow": [6, 6, 7, 7, 8]}
const COVERS := {"silk": ["crate", "stump", "stump"], "forge": ["crate", "slag", "anvil"], "snow": ["crate", "snow_rock", "snow_rock"]}
const PROPS := {
	"bamboo": {"tex": preload("res://assets/world/zonas/bamboo.png"), "frames": 4, "fps": 4.0, "base": Vector2(70, 22), "cover": true},
	"webbed_bamboo": {"tex": preload("res://assets/world/zonas/webbed_bamboo.png"), "frames": 4, "fps": 4.0, "base": Vector2(150, 20), "cover": true},
	"cocoon": {"tex": preload("res://assets/world/zonas/cocoon.png"), "frames": 2, "base": Vector2(38, 16), "cover": true},
	"stump": {"tex": preload("res://assets/world/zonas/stump.png"), "base": Vector2(60, 24), "cover": true},
	"moss_lantern": {"tex": preload("res://assets/world/zonas/moss_lantern.png"), "frames": 6, "fps": 7.0, "base": Vector2(36, 16), "glow": Color(0.36, 1.0, 0.72, 0.5), "glow_at": Vector2(0, -34), "glow_size": 4.2},
	"torii_silk": {"tex": preload("res://assets/world/zonas/torii_silk.png")},
	"loom": {"tex": preload("res://assets/world/zonas/loom.png"), "frames": 4, "fps": 5.0, "base": Vector2(220, 34), "cover": true, "glow": Color(0.6, 0.9, 1.0, 0.3), "glow_at": Vector2(0, -80), "glow_size": 7.0},
	"furnace": {"tex": preload("res://assets/world/zonas/furnace.png"), "frames": 6, "fps": 9.0, "base": Vector2(150, 50), "cover": true, "glow": Color(1.0, 0.42, 0.14, 0.65), "glow_at": Vector2(0, -26), "glow_size": 7.0},
	"anvil": {"tex": preload("res://assets/world/zonas/anvil.png"), "base": Vector2(76, 24), "cover": true},
	"slag": {"tex": preload("res://assets/world/zonas/slag.png"), "base": Vector2(88, 28), "cover": true},
	"crucible": {"tex": preload("res://assets/world/zonas/crucible.png"), "frames": 6, "fps": 8.0, "base": Vector2(72, 26), "cover": true, "glow": Color(1.0, 0.5, 0.16, 0.55), "glow_at": Vector2(0, -44), "glow_size": 4.6},
	"basalt": {"tex": preload("res://assets/world/zonas/basalt.png"), "base": Vector2(70, 26), "cover": true},
	"bellows": {"tex": preload("res://assets/world/zonas/bellows.png"), "frames": 4, "fps": 3.0, "base": Vector2(108, 28), "cover": true},
	"snow_pine": {"tex": preload("res://assets/world/zonas/snow_pine.png"), "base": Vector2(34, 18), "cover": true},
	"ice_crystal": {"tex": preload("res://assets/world/zonas/ice_crystal.png"), "frames": 6, "fps": 5.0, "base": Vector2(74, 24), "cover": true, "glow": Color(0.36, 0.7, 1.0, 0.4), "glow_at": Vector2(0, -34), "glow_size": 4.4},
	"snow_lantern": {"tex": preload("res://assets/world/zonas/snow_lantern.png"), "frames": 6, "fps": 7.0, "base": Vector2(36, 16), "glow": Color(0.42, 0.76, 1.0, 0.5), "glow_at": Vector2(0, -34), "glow_size": 4.2},
	"frozen_soldier": {"tex": preload("res://assets/world/zonas/frozen_soldier.png"), "frames": 2, "base": Vector2(46, 18), "cover": true},
	"bell": {"tex": preload("res://assets/world/zonas/bell.png"), "base": Vector2(150, 30), "cover": true},
	"torii_snow": {"tex": preload("res://assets/world/zonas/torii_snow.png")},
	"snow_rock": {"tex": preload("res://assets/world/zonas/snow_rock.png"), "base": Vector2(88, 28), "cover": true},
	"throne": {"tex": preload("res://assets/world/zonas/throne.png"), "frames": 4, "fps": 5.0, "base": Vector2(200, 44), "cover": true, "glow": Color(0.42, 0.76, 1.0, 0.45), "glow_at": Vector2(0, -70), "glow_size": 7.0},
	"silk_tree": {"tex": preload("res://assets/world/zonas/silk_tree.png"), "frames": 4, "fps": 3.0, "base": Vector2(96, 28), "cover": true, "glow": Color(0.4, 1.0, 0.76, 0.3), "glow_at": Vector2(0, -90), "glow_size": 7.0},
	"silk_hut": {"tex": preload("res://assets/world/zonas/silk_hut.png"), "base": Vector2(176, 60), "cover": true, "glow": Color(0.36, 1.0, 0.72, 0.4), "glow_at": Vector2(36, -52), "glow_size": 3.6},
	"mushrooms": {"tex": preload("res://assets/world/zonas/mushrooms.png"), "frames": 4, "fps": 4.0, "base": Vector2(76, 22), "cover": true, "glow": Color(0.36, 1.0, 0.8, 0.5), "glow_at": Vector2(0, -40), "glow_size": 4.6},
	"great_sword": {"tex": preload("res://assets/world/zonas/great_sword.png"), "frames": 4, "fps": 5.0, "base": Vector2(150, 44), "cover": true, "glow": Color(1.0, 0.45, 0.16, 0.5), "glow_at": Vector2(18, -90), "glow_size": 6.0},
	"sword_grave": {"tex": preload("res://assets/world/zonas/sword_grave.png"), "base": Vector2(100, 28), "cover": true},
	"mine_cart": {"tex": preload("res://assets/world/zonas/mine_cart.png"), "frames": 4, "fps": 5.0, "base": Vector2(100, 28), "cover": true, "glow": Color(1.0, 0.5, 0.18, 0.4), "glow_at": Vector2(0, -54), "glow_size": 3.6},
	"frost_tree": {"tex": preload("res://assets/world/zonas/frost_tree.png"), "base": Vector2(48, 20), "cover": true},
	"snow_wagon": {"tex": preload("res://assets/world/zonas/snow_wagon.png"), "base": Vector2(130, 32), "cover": true},
	"ice_cliff": {"tex": preload("res://assets/world/zonas/ice_cliff.png"), "frames": 4, "fps": 4.0, "base": Vector2(232, 40), "cover": true, "glow": Color(0.42, 0.76, 1.0, 0.35), "glow_at": Vector2(0, -70), "glow_size": 6.0},
}


# Motas en el aire de cada suelo: [cuantas por superficie, vida, hacia donde,
# velocidades, tamaños, color, opacidad].
const AIR := {
	"dusk": [
		[26000.0, 7.0, Vector2(-1.0, -0.15), 24.0, 62.0, 3.0, 4.0, Color(1.0, 0.78, 0.36), 0.9],
		[40000.0, 6.0, Vector2(0.6, -1.0), 12.0, 42.0, 2.0, 3.0, Color(1.0, 0.46, 0.3), 0.85],
	],
	"village": [
		[50000.0, 9.0, Vector2(-0.5, 1.0), 16.0, 34.0, 3.0, 4.0, Color(0.96, 0.42, 0.3), 0.9],
		[30000.0, 5.0, Vector2(1.0, -0.2), 4.0, 16.0, 2.0, 3.0, Color(0.9, 1.0, 0.5), 0.95],
	],
	"lily": [
		[30000.0, 8.0, Vector2(-1.0, 0.45), 18.0, 46.0, 3.0, 4.0, Color(0.96, 0.26, 0.32), 0.95],
		[42000.0, 5.0, Vector2(0.4, -1.0), 4.0, 14.0, 2.0, 3.0, Color(0.62, 1.0, 0.9), 0.95],
	],
	"silk": [
		[30000.0, 8.0, Vector2(0.6, -0.15), 5.0, 18.0, 2.0, 3.0, Color(0.9, 0.95, 1.0), 0.6],
		[60000.0, 5.0, Vector2(-0.4, -1.0), 4.0, 14.0, 2.0, 3.0, Color(0.5, 1.0, 0.78), 0.95],
	],
	"forge": [
		[14000.0, 4.5, Vector2(0.3, -1.0), 18.0, 64.0, 2.0, 4.0, Color(1.0, 0.56, 0.2), 0.9],
		[70000.0, 7.0, Vector2(1.0, -0.4), 8.0, 24.0, 6.0, 12.0, Color(0.2, 0.15, 0.18), 0.35],
	],
	"snow": [
		[7000.0, 6.0, Vector2(-0.55, 1.0), 34.0, 86.0, 2.0, 4.0, Color(1.0, 1.0, 1.0), 0.95],
		[26000.0, 7.0, Vector2(-1.0, 0.35), 60.0, 130.0, 2.0, 3.0, Color(0.82, 0.92, 1.0), 0.7],
	],
}


# Una de las filas de AIR, repartida por toda la sala.
static func air(row: Array, size: Vector2) -> CPUParticles2D:
	var motes := CPUParticles2D.new()
	motes.position = size * 0.5
	motes.z_index = 8
	motes.amount = maxi(8, int(size.x * size.y / row[0]))
	motes.lifetime = row[1]
	motes.preprocess = row[1]
	motes.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	motes.emission_rect_extents = size * 0.5
	motes.direction = row[2]
	motes.spread = 25.0
	motes.gravity = Vector2.ZERO
	motes.initial_velocity_min = row[3]
	motes.initial_velocity_max = row[4]
	motes.scale_amount_min = row[5]
	motes.scale_amount_max = row[6]
	# Aparece y se apaga.
	var fade := Gradient.new()
	fade.set_color(0, Color(row[7], 0.0))
	fade.set_color(1, Color(row[7], 0.0))
	fade.add_point(0.3, Color(row[7], row[8]))
	fade.add_point(0.7, Color(row[7], row[8] * 0.8))
	motes.color_ramp = fade
	return motes
