extends "res://tools/boss_painter.gd"

# Escenario del Campo de las Banderas Rotas: cantos, carros, barricadas, trampas
# y los efectos del Portaestandarte. Todo va a assets/world/. La aldea y los
# estandartes salen de make_village.gd; los suelos, de make_room_grounds.gd.
# Ejecutar: godot --headless --path . --script res://tools/make_field_props.gd

const DIR := "res://assets/world/"

const WOOD: Array[Color] = [Color8(38, 24, 28), Color8(62, 40, 38), Color8(92, 62, 50), Color8(128, 90, 66), Color8(164, 122, 86)]
const CHAR: Array[Color] = [Color8(20, 15, 21), Color8(34, 25, 32), Color8(52, 39, 44), Color8(78, 58, 58)]
const STONE: Array[Color] = [Color8(38, 34, 46), Color8(60, 55, 68), Color8(88, 82, 94), Color8(122, 115, 122), Color8(160, 153, 152)]
const STEEL: Array[Color] = [Color8(74, 84, 108), Color8(126, 138, 160), Color8(180, 192, 208), Color8(226, 234, 242)]
const GOLD: Array[Color] = [Color8(94, 54, 24), Color8(150, 94, 34), Color8(208, 148, 52), Color8(246, 204, 96)]
const FLAME: Array[Color] = [Color8(150, 36, 34), Color8(222, 84, 40), Color8(250, 150, 60), Color8(255, 220, 124)]
const BONE: Array[Color] = [Color8(104, 90, 88), Color8(152, 138, 124), Color8(200, 188, 164), Color8(236, 228, 206)]
const SPIRIT: Array[Color] = [Color8(24, 60, 148), Color8(34, 104, 206), Color8(62, 162, 242), Color8(128, 214, 255), Color8(206, 244, 255), Color8(255, 255, 255)]
const CLOTHS := [
	[Color8(70, 14, 26), Color8(112, 24, 34), Color8(158, 36, 42), Color8(198, 62, 54)],
	[Color8(96, 82, 80), Color8(140, 124, 112), Color8(182, 166, 146), Color8(214, 202, 180)],
	[Color8(18, 24, 54), Color8(28, 40, 82), Color8(42, 60, 116), Color8(66, 90, 152)],
]

var _ok := true


func _initialize() -> void:
	outline = Color8(14, 9, 16)
	line = Color8(26, 17, 24)
	_abyss()
	_rim("rim", Color8(27, 18, 27), [Color8(52, 36, 42), Color8(66, 46, 50), Color8(84, 60, 58)])
	_rim("rim_pit", Color8(10, 7, 15), [Color8(24, 16, 27), Color8(84, 60, 58), Color8(116, 86, 76)])
	_sheet("palisade", Vector2i(96, 96), [0], func(_i) -> void: _draw_palisade())
	_sheet("cart", Vector2i(144, 96), [0], func(_i) -> void: _draw_cart())
	_sheet("barricade", Vector2i(128, 72), [0], func(_i) -> void: _draw_barricade())
	_sheet("weapons", Vector2i(48, 56), range(4), _draw_weapons)
	_sheet("dead_tree", Vector2i(144, 160), [0], func(_i) -> void: _draw_tree())
	_sheet("campfire", Vector2i(64, 64), range(6), func(f) -> void: _draw_campfire(f / 6.0))
	_sheet("grave", Vector2i(48, 64), range(2), _draw_grave)
	_sheet("sign", Vector2i(56, 56), [0], func(_i) -> void: _draw_sign())
	_sheet("chest", Vector2i(56, 48), range(2), _draw_chest)
	_sheet("hook_post", Vector2i(56, 96), [0], func(_i) -> void: _draw_hook_post())
	_sheet("spears", Vector2i(64, 72), range(5), _draw_spears)
	_sheet("cracked_wall", Vector2i(72, 128), [0], func(_i) -> void: _draw_cracked_wall())
	_sheet("spirit_burst", Vector2i(176, 120), range(9), func(f) -> void: _draw_burst(f / 8.0))
	_sheet("wave", Vector2i(56, 112), range(4), func(f) -> void: _draw_wave(f / 4.0))
	_sheet("arrow", Vector2i(40, 12), [0], func(_i) -> void: _draw_arrow())
	_sheet("hook", Vector2i(24, 16), [0], func(_i) -> void: _draw_hook())
	_sheet("chain", Vector2i(16, 8), [0], func(_i) -> void: _draw_chain())
	_sheet("wisp", Vector2i(48, 56), range(6), func(f) -> void: _draw_wisp(f / 6.0))
	_sheet("dash_line", Vector2i(64, 24), range(4), func(f) -> void: _draw_dash_line(f / 4.0))
	quit(0 if _ok else 1)


func _sheet(file: String, size: Vector2i, frames: Array, draw: Callable) -> void:
	cell = size
	_ok = _write_sheet(DIR + file + ".png", frames, frames.size(), draw) and _ok


# ------------------------------------------------------------------- atajos
func _c(a: Vector2, b: Vector2, ra: float, rb: float, ramp: Array, grain := 0.0) -> void:
	var tones: Array[Color] = []
	tones.assign(ramp)
	_paint(_cones([[a, b, ra, rb]], 0.0, 0.0), tones, maxf(ra, rb), grain)


func _p(pts: Array, ramp: Array, bevel: float, grain := 0.0) -> void:
	var tones: Array[Color] = []
	tones.assign(ramp)
	_paint(_poly(PackedVector2Array(pts)), tones, bevel, grain)


func _d(a: Vector2, b: Vector2, r: float, color: Color) -> void:
	_dark(_cones([[a, b, r, r]], 0.0, 0.0), color)


func _box(x: float, y: float, w: float, h: float, ramp: Array, bevel := 2.5, grain := 0.0) -> void:
	_p([Vector2(x, y), Vector2(x + w, y), Vector2(x + w, y + h), Vector2(x, y + h)], ramp, bevel, grain)


# ------------------------------------------------- texturas que se repiten
# Ruido que encaja consigo mismo cada `size` pixeles.
func _loop_noise(x: float, y: float, step: float, size: int, seed_: int) -> float:
	var n := roundi(size / step)
	var fx := x / step
	var fy := y / step
	var xi := floori(fx)
	var yi := floori(fy)
	var u := smoothstep(0.0, 1.0, fx - xi)
	var v := smoothstep(0.0, 1.0, fy - yi)
	var at := func(ix: int, iy: int) -> float: return _hash(posmod(ix, n) + seed_ * 57, posmod(iy, n) + seed_ * 131)
	return lerpf(lerpf(at.call(xi, yi), at.call(xi + 1, yi), u), lerpf(at.call(xi, yi + 1), at.call(xi + 1, yi + 1), u), v)


# Canto roto que se deshace sobre el suelo: el de los muros es de roca y el de
# los barrancos, oscuro como su fondo.
func _rim(file: String, fill: Color, edge: Array) -> void:
	var img := Image.create_empty(96, 14, false, Image.FORMAT_RGBA8)
	for x in 96:
		var depth := 4 + int(9.0 * (0.65 * _loop_noise(x, 0, 12.0, 96, 91) + 0.35 * _loop_noise(x, 0, 4.0, 96, 92)))
		for y in depth:
			var tone: Color = edge[0] if y > depth - 3 else fill
			if y == depth - 1:
				tone = edge[2] if x % 7 < 4 else edge[1]
			img.set_pixel(x, y, tone)
	_ok = img.save_png(DIR + file + ".png") == OK and _ok


# Fondo de los barrancos: arriba la pared de roca iluminada, abajo oscuridad.
func _abyss() -> void:
	var size := Vector2i(96, 160)
	var img := Image.create_empty(size.x, size.y, false, Image.FORMAT_RGB8)
	var ramp := [Color8(7, 5, 12), Color8(13, 9, 19), Color8(24, 16, 27), Color8(40, 27, 36), Color8(62, 43, 46)]
	for y in size.y:
		for x in size.x:
			var rock := _loop_noise(x, y * 0.4, 16.0, 96, 81) * 0.6 + _loop_noise(x, y, 6.0, 96, 82) * 0.4
			var v := rock * 1.25 * pow(1.0 - y / float(size.y), 1.3) + (0.03 if (x + y) % 2 == 0 else -0.03)
			img.set_pixel(x, y, ramp[clampi(int(v * 5.4), 0, 4)])
	_ok = img.save_png(DIR + "abyss.png") == OK and _ok


# ------------------------------------------------------------------ campo
# Empalizada: se repite cada 96 px.
func _draw_palisade() -> void:
	for y in [40, 70]:
		_box(-4, y, 104, 7, WOOD, 3.0, 0.15)
	for i in 8:
		var x := 6.0 + 12.0 * i
		var top := 10.0 + 12.0 * _hash(i, 3)
		if i == 5:
			top = 46.0
		_p([Vector2(x - 5, 98), Vector2(x - 5, top + 8), Vector2(x, top), Vector2(x + 5, top + 8), Vector2(x + 5, 98)], CHAR if i % 3 == 1 else WOOD, 4.0, 0.2)
		_d(Vector2(x - 4, 46), Vector2(x + 4, 43), 0.8, BONE[1])
	_outline()


func _wheel(at: Vector2, r: float) -> void:
	for i in 16:
		var a := TAU * i / 16.0
		_c(at + Vector2.from_angle(a) * r, at + Vector2.from_angle(a + TAU / 16.0) * r, 2.6, 2.6, WOOD)
	for i in 6:
		_c(at, at + Vector2.from_angle(TAU * i / 6.0 + 0.3) * r, 1.6, 1.4, WOOD)
	_c(at, at, 4.0, 4.0, WOOD)


func _draw_cart() -> void:
	_c(Vector2(96, 60), Vector2(140, 84), 2.4, 2.0, WOOD, 0.1)
	_p([Vector2(16, 38), Vector2(98, 28), Vector2(108, 62), Vector2(24, 74)], CHAR, 5.0, 0.2)
	for i in 5:
		var t := i / 4.0
		_c(Vector2(18, 40).lerp(Vector2(98, 30), t), Vector2(26, 72).lerp(Vector2(106, 61), t), 2.6, 2.6, WOOD if i != 2 else CHAR, 0.15)
	_c(Vector2(14, 38), Vector2(100, 27), 3.0, 3.0, WOOD, 0.1)
	_c(Vector2(24, 74), Vector2(110, 62), 3.0, 3.0, WOOD, 0.1)
	# Lona quemada.
	_p([Vector2(30, 34), Vector2(44, 14), Vector2(74, 10), Vector2(88, 26), Vector2(76, 40), Vector2(58, 34), Vector2(46, 46)], CLOTHS[1], 9.0, 0.2)
	_wheel(Vector2(44, 72), 17.0)
	_wheel(Vector2(98, 64), 17.0)
	_outline()


func _draw_barricade() -> void:
	_c(Vector2(6, 44), Vector2(122, 40), 3.4, 3.2, WOOD, 0.1)
	for i in 5:
		var x := 16.0 + 24.0 * i
		_c(Vector2(x - 13, 64), Vector2(x + 13, 10), 3.6, 0.8, WOOD, 0.15)
		_c(Vector2(x + 13, 64), Vector2(x - 11, 14), 3.6, 0.8, CHAR if i % 2 else WOOD, 0.15)
		_d(Vector2(x - 3, 39), Vector2(x + 3, 44), 1.0, BONE[1])
		_d(Vector2(x + 3, 39), Vector2(x - 3, 44), 1.0, BONE[1])
	_outline()


# 0 katana clavada, 1 lanzas, 2 casco, 3 flechas.
func _draw_weapons(kind: int) -> void:
	match kind:
		0:
			_p([Vector2(21, 48), Vector2(18, 24), Vector2(19, 14), Vector2(23, 14), Vector2(23, 24), Vector2(25, 48)], STEEL, 2.4)
			_c(Vector2(15, 14), Vector2(27, 13), 1.6, 1.6, GOLD)
			_c(Vector2(21, 12), Vector2(20, 2), 2.0, 1.9, CHAR)
		1:
			for k in 2:
				var top := Vector2(12 + 20 * k, 6 + 5 * k)
				_c(Vector2(22 + 3 * k, 50), top, 1.4, 1.3, WOOD)
				_p([top + Vector2(-3, 1), top + Vector2(-2 + 3 * k, -6), top + Vector2(3, 0)], STEEL, 2.0)
		2:
			_p([Vector2(10, 46), Vector2(12, 34), Vector2(23, 28), Vector2(35, 34), Vector2(38, 46), Vector2(24, 43)], CLOTHS[0], 6.0)
			_c(Vector2(24, 35), Vector2(12, 28), 1.8, 1.4, GOLD)
			_c(Vector2(12, 28), Vector2(9, 18), 1.4, 0.4, GOLD)
			_c(Vector2(24, 35), Vector2(37, 29), 1.8, 1.4, GOLD)
		3:
			for k in 3:
				var foot := Vector2(13 + 10 * k, 48 - (k % 2) * 5)
				_c(foot, foot + Vector2(-7, -22), 0.9, 0.8, WOOD)
				_c(foot + Vector2(-6, -18), foot + Vector2(-8, -25), 1.9, 1.5, CLOTHS[1])
	_outline()


func _draw_tree() -> void:
	var limbs := [
		[Vector2(72, 154), Vector2(68, 100), 8.0, 6.0], [Vector2(68, 100), Vector2(82, 62), 6.0, 4.0], [Vector2(82, 62), Vector2(76, 22), 4.0, 1.2],
		[Vector2(69, 108), Vector2(38, 74), 4.4, 2.8], [Vector2(38, 74), Vector2(16, 66), 2.8, 0.9], [Vector2(38, 74), Vector2(34, 44), 2.4, 0.8],
		[Vector2(80, 68), Vector2(112, 48), 3.6, 2.2], [Vector2(112, 48), Vector2(132, 52), 2.0, 0.7], [Vector2(112, 48), Vector2(118, 24), 2.0, 0.7],
		[Vector2(72, 150), Vector2(52, 156), 5.0, 1.0], [Vector2(74, 150), Vector2(94, 157), 5.0, 1.0],
	]
	var tones: Array[Color] = []
	tones.assign(CHAR)
	_paint(_cones(limbs, 3.0, 0.5), tones, 6.0, 0.25)
	_outline()


func _draw_sign() -> void:
	_c(Vector2(28, 50), Vector2(27, 14), 2.6, 2.4, WOOD, 0.1)
	_p([Vector2(6, 14), Vector2(42, 10), Vector2(51, 19), Vector2(43, 27), Vector2(7, 30)], WOOD, 4.0, 0.15)
	for k in 2:
		_d(Vector2(13, 18 + 6 * k), Vector2(36 - 6 * k, 16 + 6 * k), 0.8, WOOD[0])
	_outline()


# Arca de campaña. 0 cerrada, 1 abierta.
func _draw_chest(open: int) -> void:
	_box(8, 22, 40, 20, WOOD, 3.0, 0.12)
	if open:
		_box(8, 6, 40, 12, WOOD, 3.0, 0.12)
		_box(11, 18, 34, 7, CHAR, 3.0)
	else:
		_p([Vector2(6, 24), Vector2(10, 13), Vector2(46, 13), Vector2(50, 24)], CLOTHS[0], 4.0, 0.1)
	for x in [12, 40]:
		_box(x, 22, 4, 20, GOLD, 2.0)
	_box(24, 21, 8, 9, GOLD, 2.0)
	_d(Vector2(28, 25), Vector2(28, 26), 0.8, CHAR[0])
	_outline()


# Estaca con argolla donde se engancha el Garfio.
func _draw_hook_post() -> void:
	_c(Vector2(28, 90), Vector2(28, 22), 6.0, 5.0, WOOD, 0.15)
	_c(Vector2(16, 90), Vector2(27, 74), 3.0, 2.4, WOOD)
	_c(Vector2(40, 90), Vector2(29, 74), 3.0, 2.4, WOOD)
	for y in [34, 60]:
		_c(Vector2(23, y), Vector2(33, y), 2.0, 2.0, STEEL)
	for i in 14:
		var a := TAU * i / 14.0
		_c(Vector2(28, 14) + Vector2.from_angle(a) * 8.0, Vector2(28, 14) + Vector2.from_angle(a + TAU / 14.0) * 8.0, 2.0, 2.0, GOLD)
	_outline()


# Trampa: 0 agujeros, 1-2 asoman, 3 fuera, 4 bajando.
func _draw_spears(f: int) -> void:
	var rise: float = [0.0, 0.22, 0.6, 1.0, 0.5][f]
	for row in 2:
		for i in 3 - row:
			var foot := Vector2(12 + 20 * i + 10 * row, 48 + 14 * row)
			for y in range(-3, 4):
				for x in range(-7, 8):
					if Vector2(x / 7.0, y / 3.2).length() < 1.0:
						_img.set_pixelv(Vector2i(foot) + Vector2i(x, y), Color8(12, 8, 14) if y < 2 else Color8(84, 60, 54))
			if rise > 0.0:
				var top := foot - Vector2(0, 40.0 * rise)
				if rise > 0.3:
					_c(foot, top + Vector2(0, 8), 1.7, 1.7, WOOD)
				_p([top + Vector2(-4, 9), top + Vector2(0, -3), top + Vector2(4, 9)], STEEL, 2.4)
	_outline()


func _draw_cracked_wall() -> void:
	_box(0, 0, 72, 128, [Color8(27, 18, 27), Color8(38, 26, 34), Color8(54, 38, 44), Color8(74, 53, 55), Color8(94, 70, 66)], 8.0, 0.3)
	for path in [[Vector2(40, 8), Vector2(28, 34), Vector2(42, 58), Vector2(26, 88), Vector2(38, 120)], [Vector2(42, 58), Vector2(62, 70)], [Vector2(28, 34), Vector2(10, 26)], [Vector2(26, 88), Vector2(8, 98)]]:
		for i in path.size() - 1:
			_d(path[i], path[i + 1], 1.5, Color8(10, 6, 14))
			_d(path[i] + Vector2(2, 0), path[i + 1] + Vector2(2, 0), 0.5, Color8(126, 98, 84))


func _draw_campfire(u: float) -> void:
	for i in 7:
		var a := TAU * i / 7.0
		_c(Vector2(32, 50) + Vector2(cos(a) * 20, sin(a) * 8), Vector2(34, 50) + Vector2(cos(a) * 20, sin(a) * 8), 4.0, 3.6, STONE, 0.1)
	_c(Vector2(20, 53), Vector2(44, 45), 3.0, 2.4, CHAR)
	_c(Vector2(44, 53), Vector2(20, 45), 3.0, 2.4, CHAR)
	_outline()
	for i in 6:
		var t := i / 5.0 * 2.0 - 1.0
		var h := (30.0 - 16.0 * absf(t)) * (0.8 + 0.28 * sin(TAU * u + i * 2.1))
		var foot := Vector2(32 + t * 10, 49)
		var tip := foot + Vector2(3.0 * sin(TAU * u + i), -h)
		_d(foot, foot.lerp(tip, 0.4), 4.2 - 1.4 * absf(t), FLAME[1])
		_dark(_cones([[foot.lerp(tip, 0.3), tip, 3.4 - 1.2 * absf(t), 0.5]], 0.0, 0.0), FLAME[1] if i % 2 else FLAME[2])
	for i in 3:
		var foot := Vector2(27 + 5 * i, 49)
		_dark(_cones([[foot, foot + Vector2(sin(TAU * u + i * 2.0), -10.0 - 4.0 * sin(TAU * u + i * 1.7)), 2.6, 0.5]], 0.0, 0.0), FLAME[3])


func _draw_grave(kind: int) -> void:
	_box(8, 50, 32, 10, STONE, 3.0, 0.1)
	if kind == 0:
		_p([Vector2(14, 52), Vector2(13, 18), Vector2(19, 9), Vector2(29, 8), Vector2(35, 17), Vector2(34, 52)], STONE, 5.0, 0.15)
		for y in [22, 30, 38]:
			_d(Vector2(20, y), Vector2(28, y), 0.8, STONE[0])
		_d(Vector2(24, 19), Vector2(24, 42), 0.8, STONE[0])
	else:
		# Sin nombre: una espada y un sombrero verde encima.
		_p([Vector2(22, 52), Vector2(22, 24), Vector2(27, 24), Vector2(27, 52)], STEEL, 2.4)
		_c(Vector2(18, 24), Vector2(31, 24), 1.6, 1.6, GOLD)
		_c(Vector2(24.5, 22), Vector2(24.5, 14), 2.0, 2.0, CHAR)
		_p([Vector2(4, 19), Vector2(24, 5), Vector2(45, 19), Vector2(24, 17)], [Color8(12, 30, 28), Color8(20, 46, 40), Color8(34, 70, 58), Color8(58, 102, 82)], 5.0)
	_outline()


# ------------------------------------------------- efectos del Portaestandarte
# Llamas azules que se abren en anillo alrededor del estandarte.
func _draw_burst(t: float) -> void:
	var mid := Vector2(88, 78)
	var open := 1.0 - pow(1.0 - t, 2.0)
	for i in 26:
		var a := TAU * i / 26.0
		var r := Vector2(cos(a) * 80.0, sin(a) * 36.0) * lerpf(0.25, 1.0, open)
		var foot := mid + r
		var h := (36.0 * sin(PI * minf(1.0, t * 0.9 + 0.12)) + 4.0) * (0.55 + 0.6 * _hash(i, 5))
		var tip := foot + Vector2(cos(a) * 5.0, -h)
		var fat := 5.2 * (1.0 - t) + 0.6
		if foot.x < 6.0 or foot.x > 170.0:
			continue
		_dark(_cones([[foot, tip, fat, 0.5]], 0.0, 0.0), SPIRIT[1 if t > 0.6 else 2])
		_dark(_cones([[foot, foot.lerp(tip, 0.62), fat * 0.55, 0.4]], 0.0, 0.0), SPIRIT[3 if t > 0.45 else 5])


# Onda de corte: media luna que avanza a la derecha.
func _draw_wave(u: float) -> void:
	for y in cell.y:
		for x in cell.x:
			var v := Vector2(x - 2.0, y - 56.0)
			var bend := 46.0 * sqrt(maxf(0.0, 1.0 - pow(v.y / 54.0, 2.0)))
			var width := 17.0 * (1.0 - pow(absf(v.y) / 54.0, 2.0)) + 1.0
			var k := (bend - v.x) / width + 0.24 * (_noise(y * 0.16 + u * 9.0, x * 0.1) - 0.5)
			if k > 0.0 and k < 1.0 and absf(v.y) < 54.0:
				_img.set_pixel(x, y, SPIRIT[clampi(int((1.0 - k) * 6.2), 0, 5)])


func _draw_arrow() -> void:
	_c(Vector2(4, 6), Vector2(30, 6), 0.9, 0.9, WOOD)
	_p([Vector2(29, 3), Vector2(37, 6), Vector2(29, 9)], STEEL, 2.0)
	_c(Vector2(3, 6), Vector2(8, 6), 2.6, 1.6, CLOTHS[1])
	_outline()


# Eslabones: se repiten cada 16 px.
func _draw_chain() -> void:
	for x in 16:
		var link := x % 8
		if link < 5:
			_put(Vector2i(x, 2), STEEL[2])
			_put(Vector2i(x, 5), STEEL[0])
		if link in [0, 4]:
			_put(Vector2i(x, 3), STEEL[1])
			_put(Vector2i(x, 4), STEEL[1])
		if link > 3:
			_put(Vector2i(x, 3), STEEL[3])
			_put(Vector2i(x, 4), STEEL[1])


# Fuego azul que guarda lo que se te cayo.
func _draw_wisp(u: float) -> void:
	for layer in [[1, 11.0, 34.0], [2, 8.0, 26.0], [3, 5.4, 18.0], [5, 2.8, 9.0]]:
		var mid := Vector2(24, 40)
		var tip := mid + Vector2(5.0 * sin(TAU * u + layer[2] * 0.1), -layer[2] - 3.0 * cos(TAU * u * 2.0))
		var bend := mid.lerp(tip, 0.5) + Vector2(-3.0 * sin(TAU * u), 0)
		_dark(_cones([[mid, bend, layer[1], layer[1] * 0.7], [bend, tip, layer[1] * 0.7, 0.4]], 0.0, 0.0), SPIRIT[layer[0]])


# Aviso del desenvaine: filo de luz que corre hacia la derecha.
func _draw_dash_line(u: float) -> void:
	for y in cell.y:
		for x in cell.x:
			var off := absf(y - 11.5)
			var run := fposmod((x - 6.0 * off * 0.4) / 32.0 - u, 1.0)
			if off < 1.0:
				_img.set_pixel(x, y, SPIRIT[4] if run > 0.45 else SPIRIT[3])
			elif off < 1.0 + 7.0 * pow(run, 3.0) and (x + y) % 2 == 0:
				_img.set_pixel(x, y, SPIRIT[2])
			elif off > 10.0 and run > 0.4:
				_img.set_pixel(x, y, SPIRIT[1])


func _draw_hook() -> void:
	_c(Vector2(2, 8), Vector2(12, 8), 1.6, 1.6, STEEL)
	for side in [-1, 1]:
		_c(Vector2(12, 8), Vector2(18, 8 + 5 * side), 1.6, 1.3, STEEL)
		_c(Vector2(18, 8 + 5 * side), Vector2(12, 8 + 6 * side), 1.3, 0.4, STEEL)
	_outline()
