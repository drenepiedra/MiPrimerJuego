extends SceneTree

# Fotogramas del caballero lanzando un shuriken, a partir de su hoja original.
#  - assets/characters/hero_knight/hero_knight_throw.png: 3 columnas (carga, suelta,
#    remate) x 3 filas (de lado, abajo, arriba), celdas de 76x48.
# Ejecutar: godot --headless --path . --script res://tools/make_hero_throw.gd

const Catalog := preload("res://interfaz/catalog.gd")
const SHEET := "res://assets/characters/hero_knight/hero_knight.png"
const OUT := "res://assets/characters/hero_knight/hero_knight_throw.png"
const CELL := Vector2i(76, 48)
const COLUMNS := 5

const OUTLINE := Color8(3, 2, 2)
const SLEEVE := Color8(54, 55, 55)
const SLEEVE_DARK := Color8(44, 39, 35)
const CUFF := Color8(186, 142, 60)
const SKIN := Color8(242, 185, 141)
const SKIN_DARK := Color8(214, 158, 119)

# Celdas de la hoja original.
const DOWN := 0
const UP := 4
const SIDE := 8
const LUNGE := 18  # ultimo fotograma del tajo: capa al vuelo; se le quita la espada

var _sheet: Image
var _star: Image


func _initialize() -> void:
	_sheet = _load_image(SHEET)
	_star = _load_image(Catalog.ICON_SHEET.resource_path).get_region(Rect2i(Catalog.icon_rect("shuriken")))

	var lunge := _without_sword(_cell(LUNGE))
	var frames := [
		_pose(_cell(SIDE), [Vector2(31, 37), Vector2(25, 34), Vector2(21, 29)], true),
		_pose(lunge, [Vector2(42, 36), Vector2(48, 36), Vector2(55, 34)]),
		_pose(lunge, [Vector2(42, 36), Vector2(47, 38), Vector2(51, 41)]),
		_pose(_cell(DOWN), [Vector2(31, 37), Vector2(25, 34), Vector2(21, 29)], true),
		_pose(_cell(DOWN), [Vector2(31, 36), Vector2(32, 39), Vector2(34, 44)]),
		_pose(_cell(DOWN), [Vector2(31, 36), Vector2(35, 39), Vector2(41, 41)]),
		_pose(_cell(UP), [Vector2(47, 37), Vector2(52, 34), Vector2(55, 28)], true),
		_pose(_cell(UP), [Vector2(47, 36), Vector2(52, 30), Vector2(53, 19)]),
		_pose(_cell(UP), [Vector2(47, 36), Vector2(51, 33), Vector2(56, 29)]),
	]
	var out := Image.create_empty(CELL.x * 3, CELL.y * 3, false, Image.FORMAT_RGBA8)
	for i in frames.size():
		out.blit_rect(frames[i], Rect2i(Vector2i.ZERO, CELL), Vector2i(i % 3, i / 3) * CELL)
	print("HERO THROW OK: ", out.save_png(OUT))
	quit()


func _load_image(path: String) -> Image:
	var img := Image.load_from_file(ProjectSettings.globalize_path(path))
	img.convert(Image.FORMAT_RGBA8)
	return img


func _cell(index: int) -> Image:
	return _sheet.get_region(Rect2i(Vector2i(index % COLUMNS, index / COLUMNS) * CELL, CELL))


# Borra la espada y el brazo que la sujeta, y cierra el torso.
func _without_sword(img: Image) -> Image:
	img.fill_rect(Rect2i(46, 31, 30, 17), Color.TRANSPARENT)
	img.fill_rect(Rect2i(53, 14, 23, 17), Color.TRANSPARENT)
	img.fill_rect(Rect2i(38, 34, 8, 7), SLEEVE)
	img.fill_rect(Rect2i(38, 34, 8, 1), OUTLINE)
	img.fill_rect(Rect2i(38, 39, 8, 1), SLEEVE_DARK)
	img.fill_rect(Rect2i(38, 40, 8, 1), OUTLINE)
	img.fill_rect(Rect2i(46, 31, 1, 9), OUTLINE)
	return img


# Cuerpo + brazo (hombro, codo, mano). Al cargar, la mano sujeta el shuriken.
func _pose(body: Image, arm: Array, holding := false) -> Image:
	var out := Image.create_empty(CELL.x, CELL.y, false, Image.FORMAT_RGBA8)
	var hand: Vector2 = arm[2]
	if holding:
		var side := signf(hand.x - arm[0].x)
		out.blend_rect(_star, Rect2i(0, 0, 16, 16), Vector2i(hand) + Vector2i(int(side) * 4 - 8, -12))
	out.blend_rect(body, Rect2i(Vector2i.ZERO, CELL), Vector2i.ZERO)

	var layer := Image.create_empty(CELL.x, CELL.y, false, Image.FORMAT_RGBA8)
	_limb(layer, arm[0], arm[1])
	_limb(layer, arm[1], hand)
	var dir: Vector2 = (hand - arm[1]).normalized()
	_dot(layer, hand - dir * 2.0, CUFF, CUFF)
	_dot(layer, hand + dir, SKIN, SKIN_DARK)
	_outline(layer)
	out.blend_rect(layer, Rect2i(Vector2i.ZERO, CELL), Vector2i.ZERO)
	return out


func _limb(img: Image, from: Vector2, to: Vector2) -> void:
	var steps := ceili(from.distance_to(to))
	for i in steps + 1:
		_dot(img, from.lerp(to, float(i) / steps), SLEEVE, SLEEVE_DARK)


# Punto de 3x3 con la fila de abajo en sombra.
func _dot(img: Image, at: Vector2, color: Color, shade: Color) -> void:
	var p := Vector2i(at.round()) - Vector2i.ONE
	img.fill_rect(Rect2i(p, Vector2i(3, 2)), color)
	img.fill_rect(Rect2i(p + Vector2i(0, 2), Vector2i(3, 1)), shade)


func _outline(img: Image) -> void:
	var source: Image = img.duplicate()
	for y in CELL.y:
		for x in CELL.x:
			if source.get_pixel(x, y).a > 0.0:
				continue
			for side in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
				var q: Vector2i = Vector2i(x, y) + side
				if Rect2i(Vector2i.ZERO, CELL).has_point(q) and source.get_pixelv(q).a > 0.0:
					img.set_pixel(x, y, OUTLINE)
					break
