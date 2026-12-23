extends SceneTree

# Genera la hoja de cajas de mazmorra (3 variantes de 60x60, vista cenital con
# tapa y frente) en assets/environment/crates.png.
# Cada caja ocupa su celda entera: asi la colision coincide con el dibujo.
# Ejecutar: godot --headless --path . --script res://tools/make_crates.gd

const CELL := 60
const VARIANTS := 3
const TOP_H := 22  # alto de la tapa; el resto es el frente

const OUTLINE := Color8(18, 12, 20)
const SEAM := Color8(44, 29, 34)
const WOOD_DARK := Color8(74, 50, 46)
const WOOD := Color8(102, 71, 56)
const WOOD_LIGHT := Color8(134, 97, 70)
const WOOD_SHINE := Color8(166, 126, 88)
const IRON_DARK := Color8(46, 50, 66)
const IRON := Color8(78, 85, 106)
const IRON_LIGHT := Color8(126, 136, 158)
const MOSS_DARK := Color8(44, 78, 52)
const MOSS := Color8(70, 116, 70)
const MOSS_LIGHT := Color8(104, 156, 88)

var _img: Image
var _ox := 0
var _rng := RandomNumberGenerator.new()


func _initialize() -> void:
	_img = Image.create(CELL * VARIANTS, CELL, false, Image.FORMAT_RGBA8)
	_rng.seed = 23
	for v in VARIANTS:
		_ox = v * CELL
		_draw_base()
		match v:
			0:
				_draw_brace()
				_draw_corners()
			1:
				_draw_bands()
			2:
				_draw_brace()
				_draw_corners()
				_draw_moss()
	var err := _img.save_png("res://assets/environment/crates.png")
	if err != OK:
		push_error("No se pudo guardar crates.png: %s" % error_string(err))
		quit(1)
		return
	print("CAJAS OK")
	quit()


func _px(x: int, y: int, color: Color) -> void:
	if x >= 0 and x < CELL and y >= 0 and y < CELL:
		_img.set_pixel(_ox + x, y, color)


func _box(x: int, y: int, w: int, h: int, color: Color) -> void:
	for j in h:
		for i in w:
			_px(x + i, y + j, color)


# Liston con luz arriba/izquierda y sombra abajo/derecha.
func _beam(x: int, y: int, w: int, h: int, body: Color, light: Color, dark: Color) -> void:
	_box(x, y, w, h, body)
	_box(x, y, w, 1, light)
	_box(x, y, 1, h, light)
	_box(x, y + h - 1, w, 1, dark)
	_box(x + w - 1, y, 1, h, dark)


func _grain(x: int, y: int, w: int, h: int, color: Color, amount: int) -> void:
	for i in amount:
		var gw := _rng.randi_range(3, 8)
		_box(x + _rng.randi_range(0, maxi(0, w - gw)), y + _rng.randi_range(0, h - 1), gw, 1, color)


func _draw_base() -> void:
	_box(0, 0, CELL, CELL, OUTLINE)
	# Tapa: tablas horizontales iluminadas dentro de un marco.
	_box(2, 2, 56, TOP_H - 2, WOOD_LIGHT)
	_grain(3, 3, 54, TOP_H - 4, WOOD, 16)
	for y in [8, 14]:
		_box(2, y, 56, 1, SEAM)
		_box(2, y + 1, 56, 1, WOOD_SHINE)
	_beam(2, 2, 6, TOP_H - 2, WOOD_LIGHT, WOOD_SHINE, WOOD_DARK)
	_beam(52, 2, 6, TOP_H - 2, WOOD_LIGHT, WOOD_SHINE, WOOD_DARK)
	_box(2, 2, 56, 1, WOOD_SHINE)
	# Frente: tablas verticales mas oscuras.
	_box(2, TOP_H + 1, 56, CELL - TOP_H - 3, WOOD_DARK)
	for x in [16, 25, 34, 43]:
		_box(x, TOP_H + 1, 1, CELL - TOP_H - 3, SEAM)
	_grain(9, TOP_H + 7, 42, 24, SEAM, 9)
	_beam(2, TOP_H + 1, 56, 7, WOOD, WOOD_SHINE, SEAM)
	_beam(2, CELL - 9, 56, 7, WOOD, WOOD_LIGHT, SEAM)
	_beam(2, TOP_H + 1, 7, CELL - TOP_H - 3, WOOD, WOOD_LIGHT, SEAM)
	_beam(51, TOP_H + 1, 7, CELL - TOP_H - 3, WOOD, WOOD_LIGHT, SEAM)


func _draw_brace() -> void:
	# Travesano en diagonal entre los listones del frente.
	for x in range(9, 51):
		var y := 50 - int(round(float(x - 9) * 20.0 / 41.0))
		for k in range(-4, 4):
			var yy := y + k
			if yy < TOP_H + 8 or yy > CELL - 10:
				continue
			var c := WOOD
			if k == -4:
				c = WOOD_LIGHT
			elif k == 3:
				c = SEAM
			_px(x, yy, c)


func _draw_corners() -> void:
	for x in [2, 49]:
		for y in [TOP_H + 1, CELL - 11]:
			_beam(x, y, 9, 9, IRON, IRON_LIGHT, IRON_DARK)
			_box(x + 3, y + 3, 3, 3, IRON_DARK)
			_px(x + 3, y + 3, IRON_LIGHT)


func _draw_bands() -> void:
	# Flejes de hierro que cruzan tapa y frente, con cierre central.
	for x in [12, 41]:
		_beam(x, 2, 7, TOP_H - 2, IRON, IRON_LIGHT, IRON_DARK)
		_beam(x, TOP_H + 1, 7, CELL - TOP_H - 3, IRON, IRON_LIGHT, IRON_DARK)
		for y in [6, 16, TOP_H + 5, TOP_H + 18, CELL - 7]:
			_box(x + 2, y, 3, 2, IRON_DARK)
			_px(x + 2, y, IRON_LIGHT)
	_beam(24, TOP_H + 3, 12, 14, IRON, IRON_LIGHT, IRON_DARK)
	_box(28, TOP_H + 7, 4, 4, OUTLINE)
	_box(29, TOP_H + 11, 2, 3, OUTLINE)


func _draw_moss() -> void:
	# Musgo que cae desde el borde de la tapa, como en las ruinas.
	for x in range(1, 40):
		var fall := int(5.0 + 4.0 * sin(x * 0.55) + 3.0 * sin(x * 0.21 + 1.0)) + _rng.randi_range(-1, 1)
		if x > 30:
			fall -= (x - 30)
		for y in range(TOP_H - 6 + _rng.randi_range(0, 2), TOP_H + fall):
			var roll := _rng.randf()
			var c := MOSS
			if y >= TOP_H + fall - 2 or roll < 0.22:
				c = MOSS_DARK
			elif y < TOP_H - 2 and roll > 0.65:
				c = MOSS_LIGHT
			_px(x, y, c)
	for i in 26:
		var x := _rng.randi_range(36, 57)
		_px(x, CELL - 3 - _rng.randi_range(0, 5), MOSS if i % 3 else MOSS_LIGHT)
