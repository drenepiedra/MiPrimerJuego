extends Node2D

# Efecto de pixel art por fotogramas (hojas de tools/export_fx.mjs).
#  - Fx.spawn(...) lo deja en el mundo: los de una pasada se borran solos.
#  - Fx.draw_frame(...) pinta un fotograma dentro del _draw() de otro nodo.
# Solo es dibujo: nunca hace daño ni choca con nada.

const Sheets := preload("res://efectos/fx_sheets.gd")

var sheet := "hit"
var speed := 1.0
var life := 0.0  # segundos que dura uno en bucle; 0 = hasta que lo borren

var _age := 0.0


static func spawn(parent: Node, name: String, pos: Vector2, angle := 0.0, size := 1.0, z := 5) -> Node2D:
	var fx := new()
	fx.sheet = name
	fx.position = pos
	fx.rotation = angle
	fx.scale = Vector2(size, size)
	fx.z_index = z
	parent.add_child(fx)
	return fx


static func length_of(name: String) -> float:
	var data: Dictionary = Sheets.SHEETS[name]
	return data["frames"] / data["fps"]


static func draw_frame(canvas: CanvasItem, name: String, frame: int, tint := Color.WHITE) -> void:
	var data: Dictionary = Sheets.SHEETS[name]
	var cell: Vector2 = data["cell"]
	var cols: int = data["cols"]
	frame = clampi(frame, 0, data["frames"] - 1)
	canvas.draw_texture_rect_region(data["tex"], Rect2(-data["pivot"], cell),
		Rect2(Vector2(frame % cols, frame / cols) * cell, cell), tint)


# Fotograma que toca a esa edad; los de bucle dan la vuelta.
static func frame_at(name: String, age: float) -> int:
	var data: Dictionary = Sheets.SHEETS[name]
	var frame := int(age * data["fps"])
	return frame % int(data["frames"]) if data["loop"] else frame


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_to_group("fx")


func _process(delta: float) -> void:
	_age += delta * speed
	var data: Dictionary = Sheets.SHEETS[sheet]
	var ends: float = life if data["loop"] else length_of(sheet)
	if ends > 0.0 and _age >= ends:
		queue_free()
		return
	queue_redraw()


func _draw() -> void:
	draw_frame(self, sheet, frame_at(sheet, _age))
