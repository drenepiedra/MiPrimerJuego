extends Node2D

# Linea que avisa por donde va a pasar un ataque: la flecha del arquero o el
# desenvaine del Portaestandarte. Hoja creada con tools/make_field_props.gd.

const TEX := preload("res://assets/world/dash_line.png")
const CELL := Vector2(64, 24)
const FRAMES := 4
const FPS := 16.0

var length := 500.0
var thin := false

var _age := 0.0


func _ready() -> void:
	z_index = -1
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if thin:
		modulate = Color(1.6, 0.6, 0.5, 0.6)


func _process(delta: float) -> void:
	_age += delta
	queue_redraw()


func _draw() -> void:
	var frame := int(_age * FPS) % FRAMES
	# La del arquero solo usa el filo del centro.
	var top := 8.0 if thin else 0.0
	var high := 8.0 if thin else CELL.y
	var x := 24.0
	while x < length:
		var w := minf(CELL.x, length - x)
		draw_texture_rect_region(TEX, Rect2(x, -high * 0.5, w, high), Rect2(frame * CELL.x, top, w, high))
		x += CELL.x
