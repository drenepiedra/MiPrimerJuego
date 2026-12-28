@tool
extends RefCounted

const Scenery := preload("res://mundo/datos/zone_scenery.gd")

# Piezas de escenario de la aldea y el Campo. Las de las demas zonas estan en
# zone_scenery.gd. Una pieza nueva se apunta aqui y ya sale en el desplegable
# de mundo/piezas/escenario.tscn.
#
# Escenario: hoja, fotogramas (y filas), si se anima, base solida (ancho y alto a la altura
# de los pies; cero = se pisa), si para disparos, color de su luz y de donde sale humo.
# Todos se aclaran cuando el jugador pasa por detras (see_through.gd).
const PROPS := {
	"house_a": {"tex": preload("res://assets/world/house_a.png"), "frames": 6, "fps": 5.0, "base": Vector2(216, 84), "cover": true, "glow": Color(1.0, 0.6, 0.28, 0.42), "glow_at": Vector2(0, -40), "glow_size": 7.0, "smoke": Vector2(78, -236)},
	"house_b": {"tex": preload("res://assets/world/house_b.png"), "frames": 6, "fps": 5.0, "base": Vector2(216, 84), "cover": true, "glow": Color(1.0, 0.6, 0.28, 0.42), "glow_at": Vector2(0, -40), "glow_size": 7.0},
	"house_c": {"tex": preload("res://assets/world/house_c.png"), "frames": 6, "fps": 5.0, "base": Vector2(216, 84), "cover": true, "glow": Color(1.0, 0.6, 0.28, 0.42), "glow_at": Vector2(0, -40), "glow_size": 7.0, "smoke": Vector2(-70, -236)},
	"well": {"tex": preload("res://assets/world/well.png"), "base": Vector2(80, 36), "cover": true},
	"lantern": {"tex": preload("res://assets/world/lantern.png"), "frames": 8, "fps": 9.0, "base": Vector2(38, 16), "glow": Color(1.0, 0.62, 0.28, 0.6), "glow_at": Vector2(0, -36), "glow_size": 4.0},
	"paper_lanterns": {"tex": preload("res://assets/world/paper_lanterns.png"), "frames": 8, "fps": 6.0, "glow": Color(1.0, 0.55, 0.26, 0.45), "glow_at": Vector2(0, -60), "glow_size": 5.0},
	"stall": {"tex": preload("res://assets/world/stall.png"), "frames": 6, "fps": 6.0, "base": Vector2(130, 34), "cover": true, "glow": Color(1.0, 0.55, 0.26, 0.45), "glow_at": Vector2(0, -44), "glow_size": 4.4},
	"maple": {"tex": preload("res://assets/world/maple.png"), "frames": 6, "fps": 5.0, "base": Vector2(34, 18)},
	"fence": {"tex": preload("res://assets/world/fence.png"), "base": Vector2(104, 14)},
	"cat": {"tex": preload("res://assets/characters/aldea/gata.png"), "frames": 12, "fps": 6.0},
	"campfire": {"tex": preload("res://assets/world/campfire.png"), "frames": 6, "fps": 11.0, "base": Vector2(44, 18), "glow": Color(1.0, 0.45, 0.18, 0.7), "glow_at": Vector2(0, -22), "glow_size": 4.6},
	"palisade": {"tex": preload("res://assets/world/palisade.png"), "base": Vector2(96, 24), "cover": true},
	"barricade": {"tex": preload("res://assets/world/barricade.png"), "base": Vector2(116, 28), "cover": true},
	"cart": {"tex": preload("res://assets/world/cart.png"), "base": Vector2(112, 40), "cover": true},
	"dead_tree": {"tex": preload("res://assets/world/dead_tree.png"), "base": Vector2(26, 16)},
	"banner_red": {"tex": preload("res://assets/world/banner_red.png"), "frames": 8, "fps": 8.0},
	"banner_white": {"tex": preload("res://assets/world/banner_white.png"), "frames": 8, "fps": 8.0},
	"banner_blue": {"tex": preload("res://assets/world/banner_blue.png"), "frames": 8, "fps": 8.0},
	"weapons": {"tex": preload("res://assets/world/weapons.png"), "frames": 4},
	"grave": {"tex": preload("res://assets/world/grave.png"), "frames": 2, "base": Vector2(32, 14)},
	"sign": {"tex": preload("res://assets/world/sign.png"), "base": Vector2(20, 12)},
	"chest": {"tex": preload("res://assets/world/chest.png"), "frames": 2, "base": Vector2(40, 18)},
	"shrine": {"tex": preload("res://assets/world/shrine.png"), "frames": 8, "rows": 2, "fps": 8.0, "base": Vector2(120, 34), "glow": Color(0.3, 0.65, 1.0, 0.6), "glow_at": Vector2(0, -50), "glow_size": 5.4},
	"tower_gate": {"tex": preload("res://assets/world/tower_gate.png"), "frames": 8, "fps": 7.0, "base": Vector2(212, 70), "cover": true, "glow": Color(0.5, 0.28, 1.0, 0.6), "glow_at": Vector2(0, -60), "glow_size": 5.0},
	"mast": {"tex": preload("res://assets/relics/mastil.png")},
	"rag": {"tex": preload("res://assets/relics/jiron.png"), "frames": 6, "fps": 8.0, "glow": Color(1.0, 0.66, 0.3, 0.55), "glow_at": Vector2(0, -20), "glow_size": 3.4},
	"hook_post": {"tex": preload("res://assets/world/hook_post.png"), "base": Vector2(20, 12)},
}


static func find(prop: String) -> Dictionary:
	return PROPS[prop] if PROPS.has(prop) else Scenery.PROPS[prop]


static func names() -> Array:
	return PROPS.keys() + Scenery.PROPS.keys()
