@tool
extends RefCounted

# Catalogo de la tienda: mejoras, poderes y objetos, con su icono y su precio.
# El precio sube "step" por cada nivel (o unidad) que ya tengas.

const ICON_SHEET := preload("res://assets/ui/shop_icons.png")
const ICONS := [
	"shop", "sword", "shuriken", "potion", "phoenix", "nova", "ice", "shield", "bolt",
	"vitality", "damage", "speed", "range", "fury", "stars", "armor", "magnet",
	"map", "hook",
]

const POWERS := [
	{"id": "nova", "name": "NOVA DE FUEGO", "desc": "Explosión que quema a todos los enemigos a tu alrededor", "base": 12, "step": 12, "max": 3},
	{"id": "ice", "name": "RÁFAGA DE HIELO", "desc": "Congela a los enemigos cercanos unos segundos", "base": 14, "step": 12, "max": 3},
	{"id": "shield", "name": "ESCUDO DE LUZ", "desc": "Nada te hace daño durante unos segundos", "base": 16, "step": 14, "max": 3},
	{"id": "bolt", "name": "RAYO EN CADENA", "desc": "Un rayo que salta entre los enemigos más cercanos", "base": 18, "step": 14, "max": 3},
]

const UPGRADES := [
	{"id": "vitality", "name": "CORAZÓN DE HIERRO", "desc": "+20 vida máxima", "base": 15, "step": 12, "max": 5},
	{"id": "damage", "name": "FILO AFILADO", "desc": "+10 daño de espada", "base": 12, "step": 10, "max": 5},
	{"id": "speed", "name": "BOTAS LIGERAS", "desc": "+8% velocidad", "base": 10, "step": 8, "max": 4},
	{"id": "range", "name": "ESPADA LARGA", "desc": "+15 alcance de espada", "base": 8, "step": 8, "max": 3},
	{"id": "fury", "name": "GUANTES DE DUELO", "desc": "-15% recarga de ataque", "base": 10, "step": 9, "max": 3},
	{"id": "shuriken", "icon": "stars", "name": "ESTRELLAS", "desc": "+8 daño de shuriken y llevas uno más", "base": 8, "step": 8, "max": 3},
	{"id": "armor", "name": "ARMADURA", "desc": "Recibes un 8% menos de daño", "base": 12, "step": 10, "max": 4},
	{"id": "magnet", "name": "IMÁN", "desc": "Atrae las monedas desde más lejos", "base": 6, "step": 6, "max": 3},
]

# Los objetos se gastan al usarlos; "max" es cuantos puedes llevar encima.
const ITEMS := [
	{"id": "potion", "name": "POCIÓN", "desc": "Cura 40 de vida. Llévala y úsala cuando quieras", "base": 4, "step": 0, "max": 5},
	{"id": "phoenix", "name": "PLUMA DE FÉNIX", "desc": "Si caes, revives al instante con media vida", "base": 20, "step": 0, "max": 1},
]


static func find(id: String) -> Dictionary:
	for list in [POWERS, UPGRADES, ITEMS]:
		for item in list:
			if item["id"] == id:
				return item
	return {}


static func icon_rect(icon_name: String) -> Rect2:
	return Rect2(ICONS.find(icon_name) * 16, 0, 16, 16)


static func icon_of(item: Dictionary) -> String:
	return item.get("icon", item["id"])


static func cost(item: Dictionary, owned: int) -> int:
	return int(item["base"]) + int(item["step"]) * owned
