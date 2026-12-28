extends RefCounted

# Objetos de la historia. Cada uno deja su marca en las "flags" de la partida:
# no se venden ni se pierden al caer. El mapa los enseña en RECUERDOS.

const BANNER := "LA PRIMERA BANDERA"
const PIECES_TEX := preload("res://assets/relics/bandera_trozos.png")  # tres trozos, de arriba abajo
const STITCHES_TEX := preload("res://assets/relics/bandera_puntadas.png")
const PIECE := Vector2(84, 44)
const PIECE_STEP := 32.0  # lo que baja cada trozo respecto al anterior
const PIECE_MARGIN := 6.0
# marca -> donde esta y que se lee al cogerlo
const PIECES := {
	"trozo_trincheras": {"where": "en las Trincheras", "text": "Estaba atado a una lanza rota, con un nudo de soldado. Quien lo dejó aquí pensaba volver a por él."},
	"trozo_colina": {"where": "en la Colina de los Cuervos", "text": "Los cuervos no lo han tocado. Alrededor hay huellas que dan vueltas y no se marchan."},
	"trozo_carros": {"where": "con el Capitán, en los Carros Quemados", "text": "El Capitán lo llevaba doblado bajo el peto, contra el pecho. La tela aún guarda el calor."},
}
const ORDER := [
	[BANNER, "Al pasar la última puntada, algo cruje dentro del dobladillo. Es un papel doblado en cuatro."],
	["ORDEN DE RENDICIÓN", "«Bajad las banderas. Abrid paso. No habrá castigo para quien obedezca.»"],
	["ORDEN DE RENDICIÓN", "No lleva firma. No hace falta: es tu letra."],
]
# Zonas cuyo objeto aun no se puede encontrar.
const TO_COME := ["bosque", "forjas", "cumbres"]


static func found(flags: Dictionary) -> int:
	return PIECES.keys().filter(func(id: String) -> bool: return flags.has(id)).size()


static func _missing(flags: Dictionary) -> String:
	var left: Array = PIECES.keys().filter(func(id: String) -> bool: return not flags.has(id)).map(func(id: String) -> String: return PIECES[id]["where"])
	return left[0] if left.size() == 1 else "%s y %s" % [", ".join(left.slice(0, -1)), left[-1]]


static func piece_text(id: String, flags: Dictionary) -> Array:
	var count := found(flags)
	var pages := [["TROZO DE LA PRIMERA BANDERA  (%d DE %d)" % [count, PIECES.size()], PIECES[id]["text"]]]
	if count == PIECES.size():
		pages.append([BANNER, "Ya están los tres. En el Santuario del Juramento hay un mástil vacío."])
	return pages


static func mast_text(flags: Dictionary) -> Array:
	return [
		["MÁSTIL VACÍO", "«Primera bandera. Quien la levante, que hable por todos.» De la cuerda solo cuelgan hilos rojos."],
		["MÁSTIL VACÍO", "Faltan trozos: %s." % _missing(flags)],
	]


# Lo que recuerdan los vecinos a quien no sabe por donde seguir.
static func hint(flags: Dictionary) -> String:
	if flags.has("bandera"):
		return "La Primera Bandera vuelve a ondear. Ahora el camino del pozo de las lanzas está abierto. Él te espera al fondo."
	if found(flags) == PIECES.size():
		return "Ya tienes los tres trozos. Llévalos al Santuario del Juramento, al oeste de las trincheras, y ármalos en el mástil."
	return "A la Primera Bandera le faltan trozos: %s." % _missing(flags)


# Bandera de pie en `at` (esquina), a `zoom`; lo que falta queda en sombra.
static func draw_banner(on: CanvasItem, at: Vector2, zoom: float, flags: Dictionary) -> void:
	var ids := PIECES.keys()
	for i in ids.size():
		var box := Rect2(at + Vector2(0, i * PIECE_STEP - PIECE_MARGIN) * zoom, PIECE * zoom)
		on.draw_texture_rect_region(PIECES_TEX, box, Rect2(Vector2(i * PIECE.x, 0), PIECE), Color.WHITE if flags.has(ids[i]) else Color(0.0, 0.0, 0.0, 0.28))
	if flags.has("bandera"):
		on.draw_texture_rect(STITCHES_TEX, Rect2(at, STITCHES_TEX.get_size() * zoom), false)
