@tool
extends Node2D

# Salida de la sala. Se pega sola al borde elegido: solo hay que moverla a lo largo.
# La sala de destino tiene que tener otra salida que vuelva a esta.

const Pieza := preload("res://mundo/piezas/pieza.gd")
const ROOMS := "res://mundo/datos/rooms.gd"
const COLOR := Color(0.45, 1.0, 0.75)
const CLOSED := Color(1.0, 0.72, 0.35)

@export_enum("oeste", "este", "norte", "sur") var lado := "oeste":
	set(value):
		lado = value
		_pegar()
@export var lleva_a := "":
	set(value):
		lleva_a = value
		queue_redraw()
@export_group("Cerrada")
@export var necesita := "":  ## Marca de la partida sin la que sigue cerrada. Vacio: siempre abierta.
	set(value):
		necesita = value
		queue_redraw()
@export var aviso := ""  ## Lo que se lee al probarla cerrada.
@export var secreta := false:  ## Muro agrietado que se rompe con la espada.
	set(value):
		secreta = value
		queue_redraw()


func _validate_property(property: Dictionary) -> void:
	if property.name == "lleva_a":
		Pieza.desplegable(property, load(ROOMS).ids())


func _ready() -> void:
	set_notify_transform(true)
	_pegar()


func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSFORM_CHANGED:
		_pegar()


# La sala es el nodo de arriba del todo de su escena.
func _pegar() -> void:
	if not is_inside_tree() or owner == null or not "medida" in owner:
		return
	var size: Vector2 = owner.medida
	var at: Vector2 = owner.global_transform.affine_inverse() * global_position
	match lado:
		"oeste":
			at = Vector2(0, at.y)
		"este":
			at = Vector2(size.x, at.y)
		"norte":
			at = Vector2(at.x, 0)
		"sur":
			at = Vector2(at.x, size.y)
	var goal: Vector2 = owner.global_transform * at
	if not goal.is_equal_approx(global_position):
		global_position = goal
	queue_redraw()
	owner.queue_redraw()


func _draw() -> void:
	var out: Vector2 = {"oeste": Vector2.LEFT, "este": Vector2.RIGHT, "norte": Vector2.UP, "sur": Vector2.DOWN}[lado]
	var across := out.orthogonal() * 75.0
	var color := CLOSED if necesita != "" else COLOR
	draw_line(-across, across, color, 6.0)
	draw_colored_polygon(PackedVector2Array([out * 46.0, out * 12.0 + across * 0.3, out * 12.0 - across * 0.3]), color)
	var text := lleva_a + (" (secreta)" if secreta else " (cerrada)" if necesita != "" else "")
	var font := ThemeDB.fallback_font
	var width := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 24).x
	var at := out * 58.0 + Vector2(-width * 0.5, 8)
	at.x += out.x * width * 0.5
	at.y += out.y * 16.0
	draw_string_outline(font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, 24, 8, Color(0.05, 0.03, 0.08))
	draw_string(font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, 24, color)


func aportar(sala: Dictionary, at: Vector2) -> void:
	var exit := {"side": {"oeste": "w", "este": "e", "norte": "n", "sur": "s"}[lado],
		"at": at.x if lado in ["norte", "sur"] else at.y, "to": lleva_a}
	if necesita != "":
		exit["needs"] = necesita
		exit["shut"] = aviso
	if secreta:
		exit["secret"] = true
	Pieza.apuntar(sala, "exits", exit)
