@tool
extends Node2D

# Una sala del mundo. Lo que cuelga de ella (mundo/piezas/) es lo que hay en la
# partida: mover, borrar o duplicar una pieza aqui cambia el juego.
#
# rooms.gd la lee con datos() y overworld.gd la construye. F6 la juega sola, sin
# tocar la partida guardada.

const GROUNDS := "res://assets/world/grounds/%s.png"
const BANK := 48.0
const BELOW := 72.0  # tierra de mas por abajo, igual que en overworld.gd
const EXIT_WIDTH := 150.0

@export var titulo := "":
	set(value):
		titulo = value
		queue_redraw()
@export_enum("lily", "dusk", "village", "silk", "forge", "snow") var suelo := "lily":  ## Color, bordes, plantas y aire (ver mundo/ambiente/estilos.gd).
	set(value):
		suelo = value
		queue_redraw()
@export var medida := Vector2(1280, 720):
	set(value):
		medida = value
		queue_redraw()
@export_range(0, 8) var cajas_al_azar := 0  ## Cajas, carros y rocas que caen en un sitio distinto cada vez.
@export var en_el_mapa := Rect2(0, 0, 9, 6)  ## Hueco que ocupa en el mapa (M).

# Guardados aqui: un dibujo que nadie retiene se suelta al acabar _draw y sale en blanco.
var _ground_tex: Texture2D
var _bank_tex: Texture2D


func _ready() -> void:
	if not Engine.is_editor_hint() and get_tree().current_scene == self:
		_jugar.call_deferred()


# F6: entra en la sala con el Garfio puesto y sin guardar nada.
func _jugar() -> void:
	var id := scene_file_path.get_file().get_basename()
	var flags := {"garfio": true}
	if scene_file_path.get_base_dir().get_file() != "campo":
		flags["portaestandarte"] = true
	var state := get_node("/root/GameState")  # por su ruta: las herramientas cargan esto sin autoloads
	state.trial = true
	state.trial_room = id
	state.travel_to(state.WORLD_SCENE, {"arrive": "room", "world": {"flags": flags, "cleared": []}})


# Lo mismo que antes se escribia a mano en rooms.gd (alli se explica cada campo).
func datos() -> Dictionary:
	var sala := {"title": titulo, "size": medida, "map": en_el_mapa, "ground": suelo, "cover": cajas_al_azar, "exits": []}
	_recoger(self, Vector2.ZERO, sala)
	return sala


func _recoger(node: Node, from: Vector2, sala: Dictionary) -> void:
	for child in node.get_children():
		var at := from
		if child is Node2D or child is Control:
			at += child.position
		if child.has_method("aportar"):
			child.aportar(sala, at)
		else:
			_recoger(child, at, sala)


# Roca de los bordes y de los muros.
func borde() -> Texture2D:
	var file := "res://assets/world/bank_%s.png" % suelo
	_bank_tex = load(file) if ResourceLoader.exists(file) else null
	return _bank_tex


func _draw() -> void:
	var full := Rect2(Vector2.ZERO, medida + Vector2(0, BELOW))
	var ground := GROUNDS % scene_file_path.get_file().get_basename()
	_ground_tex = load(ground) if ResourceLoader.exists(ground) else null
	if _ground_tex:
		draw_texture_rect(_ground_tex, full, false)
	else:
		draw_rect(full, Color(0.2, 0.17, 0.2))
	var bank := borde()
	if bank:
		for side in ["n", "s", "w", "e"]:
			_draw_bank(bank, side)
	draw_rect(Rect2(Vector2.ZERO, medida), Color(1, 1, 1, 0.5), false, 2.0)
	var font := ThemeDB.fallback_font
	draw_string_outline(font, Vector2(0, -90), titulo, HORIZONTAL_ALIGNMENT_LEFT, -1, 44, 12, Color(0.05, 0.03, 0.08))
	draw_string(font, Vector2(0, -90), titulo, HORIZONTAL_ALIGNMENT_LEFT, -1, 44, Color(1.0, 0.88, 0.66))


# Roca del borde, abierta donde hay una salida que se ve.
func _draw_bank(bank: Texture2D, side: String) -> void:
	var across: bool = side in ["n", "s"]
	var total := medida.x if across else medida.y
	var gaps: Array = []
	for exit in datos()["exits"]:
		if exit["side"] == side and not exit.has("secret"):
			gaps.append(exit["at"])
	gaps.sort()
	var start := 0.0
	for gap in gaps + [INF]:
		var length := minf(total, gap - EXIT_WIDTH * 0.5) - start
		if length > 0.0:
			var box: Rect2 = {
				"n": Rect2(start, 0, length, BANK), "s": Rect2(start, medida.y - BANK, length, BANK + BELOW),
				"w": Rect2(0, start, BANK, length), "e": Rect2(medida.x - BANK, start, BANK, length),
			}[side]
			draw_texture_rect(bank, box, true)
		start = gap + EXIT_WIDTH * 0.5
