@tool
extends Sprite2D

# Base de las piezas que se colocan en una sala (mundo/salas/). La posicion es
# donde toca el suelo. El dibujo se pone solo segun lo elegido en el Inspector,
# y por eso no se guarda en la escena. Cada pieza sabe apuntarse en los datos de
# la sala con aportar(); overworld.gd construye la partida con esos datos.

const PROPS := "res://mundo/datos/scenery_props.gd"
const DRAWN := ["texture", "centered", "offset", "flip_h", "flip_v", "hframes", "vframes", "frame", "frame_coords",
	"region_enabled", "region_rect", "region_filter_clip_enabled"]


func _validate_property(property: Dictionary) -> void:
	if property.name in DRAWN:
		property.usage = PROPERTY_USAGE_NONE


func _ready() -> void:
	refrescar()


# Pone el dibujo. Cada pieza lo cambia por el suyo.
func refrescar() -> void:
	pass


func aportar(_sala: Dictionary, _at: Vector2) -> void:
	pass


# Dibujo de una pieza de escenario, con los pies en el origen.
func mostrar(prop: String, at_frame := 0, flip := false) -> void:
	if not is_inside_tree():
		return
	var def: Dictionary = load(PROPS).find(prop)
	poner(def["tex"], def.get("frames", 1), def.get("rows", 1), at_frame)
	offset = Vector2(0, 4.0 - texture.get_height() * 0.5 / vframes)
	flip_h = flip


func poner(tex: Texture2D, columns: int, rows: int, at_frame: int) -> void:
	frame = 0
	texture = tex
	hframes = columns
	vframes = rows
	frame = clampi(at_frame, 0, columns * rows - 1)


# Convierte una propiedad de texto en un desplegable.
static func desplegable(property: Dictionary, options: Array) -> void:
	property.hint = PROPERTY_HINT_ENUM
	property.hint_string = ",".join(options)


static func apuntar(sala: Dictionary, lista: String, valor: Variant) -> void:
	if not sala.has(lista):
		sala[lista] = []
	sala[lista].append(valor)
