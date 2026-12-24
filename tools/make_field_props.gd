extends "res://tools/boss_painter.gd"

# Escenario de la Aldea de los Faroles y del Campo de las Banderas Rotas:
# suelos que se repiten, bordes, casas, carros, barricadas, estandartes, trampas
# y los efectos del Portaestandarte. Todo va a assets/world/.
# Ejecutar: godot --headless --path . --script res://tools/make_field_props.gd

const DIR := "res://assets/world/"
const TILE := 320

const WOOD: Array[Color] = [Color8(38, 24, 28), Color8(62, 40, 38), Color8(92, 62, 50), Color8(128, 90, 66), Color8(164, 122, 86)]
const CHAR: Array[Color] = [Color8(20, 15, 21), Color8(34, 25, 32), Color8(52, 39, 44), Color8(78, 58, 58)]
const STONE: Array[Color] = [Color8(38, 34, 46), Color8(60, 55, 68), Color8(88, 82, 94), Color8(122, 115, 122), Color8(160, 153, 152)]
const STEEL: Array[Color] = [Color8(74, 84, 108), Color8(126, 138, 160), Color8(180, 192, 208), Color8(226, 234, 242)]
const GOLD: Array[Color] = [Color8(94, 54, 24), Color8(150, 94, 34), Color8(208, 148, 52), Color8(246, 204, 96)]
const GLOW: Array[Color] = [Color8(196, 94, 44), Color8(240, 152, 66), Color8(255, 206, 116), Color8(255, 240, 192)]
const FLAME: Array[Color] = [Color8(150, 36, 34), Color8(222, 84, 40), Color8(250, 150, 60), Color8(255, 220, 124)]
const ROOF: Array[Color] = [Color8(26, 28, 42), Color8(40, 44, 62), Color8(58, 64, 86), Color8(82, 90, 114)]
const PLASTER: Array[Color] = [Color8(104, 82, 74), Color8(142, 116, 98), Color8(176, 148, 122), Color8(204, 178, 146)]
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
	_ground("ground_field", [Color8(40, 27, 33), Color8(49, 33, 38), Color8(59, 40, 43), Color8(71, 48, 48), Color8(86, 60, 55)], Color8(66, 60, 42), Color8(92, 82, 52), 5.0)
	_ground("ground_village", [Color8(54, 43, 42), Color8(64, 51, 47), Color8(75, 60, 53), Color8(88, 71, 60), Color8(104, 85, 70)], Color8(58, 66, 44), Color8(82, 92, 56), 41.0)
	_bank()
	_abyss()
	_rim("rim", Color8(27, 18, 27), [Color8(52, 36, 42), Color8(66, 46, 50), Color8(84, 60, 58)])
	_rim("rim_pit", Color8(10, 7, 15), [Color8(24, 16, 27), Color8(84, 60, 58), Color8(116, 86, 76)])
	_sheet("palisade", Vector2i(96, 96), [0], func(_i) -> void: _draw_palisade())
	_sheet("cart", Vector2i(144, 96), [0], func(_i) -> void: _draw_cart())
	_sheet("barricade", Vector2i(128, 72), [0], func(_i) -> void: _draw_barricade())
	for i in 3:
		_sheet(["banner_red", "banner_white", "banner_blue"][i], Vector2i(80, 128), range(6), func(f) -> void: _draw_banner(CLOTHS[i], f / 6.0, i))
	_sheet("weapons", Vector2i(48, 56), range(4), _draw_weapons)
	_sheet("dead_tree", Vector2i(144, 160), [0], func(_i) -> void: _draw_tree())
	_sheet("house", Vector2i(256, 200), range(2), _draw_house)
	_sheet("tower_gate", Vector2i(256, 224), [0], func(_i) -> void: _draw_gate())
	_sheet("lantern", Vector2i(48, 80), range(4), func(f) -> void: _draw_lantern(f / 4.0))
	_sheet("campfire", Vector2i(64, 64), range(6), func(f) -> void: _draw_campfire(f / 6.0))
	_sheet("shrine", Vector2i(96, 112), range(2), _draw_shrine)
	_sheet("grave", Vector2i(48, 64), range(2), _draw_grave)
	_sheet("well", Vector2i(80, 88), [0], func(_i) -> void: _draw_well())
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


func _ground(file: String, ramp: Array, grass_dark: Color, grass: Color, seed_: float) -> void:
	var img := Image.create_empty(TILE, TILE, false, Image.FORMAT_RGB8)
	var s := int(seed_)
	for y in TILE:
		for x in TILE:
			var v := 0.5 * _loop_noise(x, y, 40.0, TILE, s) + 0.3 * _loop_noise(x, y, 16.0, TILE, s + 1) + 0.2 * _loop_noise(x, y, 5.0, TILE, s + 2)
			v += 0.05 if (x + y) % 2 == 0 else -0.05
			img.set_pixel(x, y, ramp[clampi(int((v - 0.14) * 1.45 * 4.0), 0, 3)])
	# Piedrecitas con luz arriba y sombra abajo.
	for i in 90:
		var q := Vector2i(int(_hash(i, s + 9) * TILE), int(_hash(i, s + 10) * TILE))
		var w := 1 + int(_hash(i, s + 11) * 3.0)
		for dx in w + 1:
			_tile_dot(img, q + Vector2i(dx, 0), ramp[4])
			_tile_dot(img, q + Vector2i(dx, 1), ramp[0])
	# Matas secas en corros.
	for i in 210:
		var q := Vector2i(int(_hash(i, s + 20) * TILE), int(_hash(i, s + 21) * TILE))
		if _loop_noise(q.x, q.y, 40.0, TILE, s + 4) < 0.52:
			continue
		for k in 3:
			var h := 2 + int(_hash(i * 3 + k, s + 22) * 4.0)
			for j in h:
				_tile_dot(img, q + Vector2i(k * 2 - 2 + (k - 1) * int(j / 2.0), -j), grass if j == h - 1 else grass_dark)
	_ok = img.save_png(DIR + file + ".png") == OK and _ok


func _tile_dot(img: Image, q: Vector2i, color: Color) -> void:
	img.set_pixel(posmod(q.x, img.get_width()), posmod(q.y, img.get_height()), color)


# Tierra y roca de los bordes de cada sala.
func _bank() -> void:
	var n := 96
	var img := Image.create_empty(n, n, false, Image.FORMAT_RGB8)
	var ramp := [Color8(18, 12, 20), Color8(27, 18, 27), Color8(38, 26, 34), Color8(52, 36, 42), Color8(70, 50, 52)]
	var h := func(x: int, y: int) -> float: return _loop_noise(x, y, 24.0, n, 71) + 0.45 * _loop_noise(x, y, 8.0, n, 72)
	for y in n:
		for x in n:
			var slope: float = h.call(x, y) - h.call(x + 2, y + 2)
			var v: float = 0.34 + slope * 1.5 + 0.12 * h.call(x, y) + (0.03 if (x + y) % 2 == 0 else -0.03)
			img.set_pixel(x, y, ramp[clampi(int(v * 5.0), 0, 4)])
	_ok = img.save_png(DIR + "bank.png") == OK and _ok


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


# Estandarte roto: el paño ondea, el asta no.
func _draw_banner(ramp: Array, u: float, kind: int) -> void:
	_c(Vector2(16, 124), Vector2(14, 6), 1.9, 1.6, WOOD, 0.1)
	_c(Vector2(12, 12), Vector2(60, 12), 1.4, 1.2, WOOD)
	var at := func(tx: float, ty: float) -> Vector2:
		var sway := sin(TAU * u - ty * 3.4 - tx * 1.6) * 5.0 * ty
		return Vector2(18 + tx * 38 + sway, 14 + ty * 78 + 1.5 * cos(TAU * u + tx * 3.0) * tx)
	var pts := []
	for i in 9:
		pts.append(at.call(1.0, i / 8.0))
	for hem in [Vector2(0.86, 0.9), Vector2(0.72, 1.08), Vector2(0.58, 0.88), Vector2(0.42, 1.14), Vector2(0.3, 0.95), Vector2(0.14, 1.04)]:
		pts.append(at.call(hem.x, hem.y))
	for i in 9:
		pts.append(at.call(0.0, 1.0 - i / 8.0))
	_p(pts, ramp, 9.0, 0.22)
	# Emblema del clan.
	var mark: Color = BONE[3] if kind != 1 else CLOTHS[0][2]
	var mid: Vector2 = at.call(0.5, 0.34)
	for i in 12:
		_d(mid + Vector2.from_angle(TAU * i / 12.0) * 10.0, mid + Vector2.from_angle(TAU * (i + 1) / 12.0) * 10.0, 1.1, mark)
	if kind == 0:
		_d(mid + Vector2(-5, 4), mid + Vector2(0, -5), 1.6, mark)
		_d(mid + Vector2(0, -5), mid + Vector2(5, 4), 1.6, mark)
	elif kind == 1:
		for k in 3:
			_d(mid + Vector2(-4, -4 + 4 * k), mid + Vector2(4, -4 + 4 * k), 1.0, mark)
	else:
		_d(mid, mid, 4.0, mark)
	for hole in [Vector2(0.72, 0.66), Vector2(0.24, 0.72)]:
		var q: Vector2 = at.call(hole.x, hole.y)
		for y in range(-3, 4):
			for x in range(-3, 4):
				if Vector2(x, y).length() < 2.4 + _hash(x, y):
					_img.set_pixelv(Vector2i(q) + Vector2i(x, y), Color(0, 0, 0, 0))
					_solid[(int(q.y) + y) * cell.x + int(q.x) + x] = 0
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


# ------------------------------------------------------------------- aldea
func _draw_house(kind: int) -> void:
	_box(26, 104, 204, 86, PLASTER, 5.0, 0.1)
	for x in [26, 90, 158, 222]:
		_box(x, 104, 9, 88, WOOD, 3.0, 0.1)
	_box(26, 184, 205, 9, WOOD, 3.0, 0.1)
	var door := 103 if kind == 0 else 171
	_box(door, 126, 50, 60, GLOW, 12.0)
	for i in 4:
		_d(Vector2(door + 10 * i + 10, 127), Vector2(door + 10 * i + 10, 185), 0.8, WOOD[0])
	for y in [145, 165]:
		_d(Vector2(door, y), Vector2(door + 49, y), 0.8, WOOD[0])
	for x in ([40, 172] if kind == 0 else [40, 104]):
		_box(x, 128, 42, 28, GLOW, 10.0)
		for i in 3:
			_d(Vector2(x + 10 * i + 11, 128), Vector2(x + 10 * i + 11, 156), 0.8, WOOD[0])
		_d(Vector2(x, 142), Vector2(x + 42, 142), 0.8, WOOD[0])
	# Tejado de tejas con aleros levantados.
	_p([Vector2(2, 104), Vector2(14, 108), Vector2(242, 108), Vector2(254, 104), Vector2(204, 34), Vector2(52, 34)], ROOF, 9.0, 0.05)
	for i in 17:
		var t := i / 16.0
		_d(Vector2(lerpf(56, 200, t), 38), Vector2(lerpf(14, 242, t), 104), 0.8, ROOF[0])
	for k in 4:
		var y := 50.0 + 15.0 * k
		var half := lerpf(76, 126, (y - 34) / 70.0)
		_d(Vector2(128 - half + 6, y), Vector2(128 + half - 6, y), 0.5, ROOF[0])
	_c(Vector2(48, 32), Vector2(208, 32), 5.0, 5.0, ROOF)
	for side in [-1, 1]:
		_c(Vector2(128 + 82 * side, 32), Vector2(128 + 90 * side, 22), 4.0, 1.4, ROOF)
	_c(Vector2(4, 107), Vector2(252, 107), 2.4, 2.4, WOOD)
	if kind == 1:  # cortina de tienda
		for i in 3:
			_box(171 + 17 * i, 122, 16, 22 + (i % 2) * 3, CLOTHS[2], 3.0, 0.1)
	_outline()


# Portal de la torre: dos pilares, dintel y oscuridad violeta detras.
func _draw_gate() -> void:
	_box(24, 60, 208, 160, STONE, 10.0, 0.14)
	for y in range(76, 216, 18):
		_d(Vector2(26, y), Vector2(230, y), 0.7, STONE[0])
	for i in 9:
		for k in 8:
			var x := 34 + 26 * i + (k % 2) * 13
			if x < 230:
				_d(Vector2(x, 60 + 18 * k), Vector2(x, 74 + 18 * k), 0.7, STONE[0])
	_p([Vector2(84, 222), Vector2(84, 122), Vector2(104, 98), Vector2(152, 98), Vector2(172, 122), Vector2(172, 222)], [Color8(10, 6, 20), Color8(18, 10, 34), Color8(32, 18, 58), Color8(58, 34, 98)], 26.0)
	for side in [-1, 1]:
		var x: float = 128 + 56 * side
		_box(x - 10, 78, 20, 144, CLOTHS[0], 6.0, 0.1)
		_box(x - 13, 208, 26, 14, STONE, 4.0)
	_p([Vector2(28, 62), Vector2(6, 48), Vector2(128, 58), Vector2(250, 48), Vector2(228, 62), Vector2(220, 80), Vector2(36, 80)], CLOTHS[0], 6.0, 0.05)
	_p([Vector2(2, 40), Vector2(128, 50), Vector2(254, 40), Vector2(246, 56), Vector2(128, 62), Vector2(10, 56)], ROOF, 5.0)
	_box(116, 62, 24, 30, GOLD, 4.0)
	_d(Vector2(122, 70), Vector2(134, 70), 1.1, CHAR[0])
	_d(Vector2(128, 68), Vector2(128, 86), 1.1, CHAR[0])
	_d(Vector2(122, 80), Vector2(134, 80), 1.1, CHAR[0])
	_outline()


# Farol de piedra con la llama viva.
func _draw_lantern(u: float) -> void:
	_box(12, 68, 24, 9, STONE, 3.0, 0.1)
	_c(Vector2(24, 66), Vector2(24, 44), 4.6, 4.2, STONE, 0.1)
	_box(11, 38, 26, 6, STONE, 3.0)
	_box(14, 22, 20, 17, GLOW, 7.0)
	for x in [14, 24, 34]:
		_d(Vector2(x, 22), Vector2(x, 38), 1.0, STONE[1])
	_c(Vector2(24, 36), Vector2(24 + sin(TAU * u), 28 - 1.5 * cos(TAU * u)), 2.6, 0.8, [GLOW[3], Color.WHITE])
	_p([Vector2(5, 23), Vector2(14, 12), Vector2(24, 8), Vector2(34, 12), Vector2(43, 23), Vector2(24, 20)], STONE, 5.0, 0.1)
	_c(Vector2(24, 8), Vector2(24, 4), 2.6, 1.6, STONE)
	_outline()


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


# Santuario: figura de piedra bajo un tejadillo. 0 apagado, 1 encendido.
func _draw_shrine(lit: int) -> void:
	_box(12, 94, 72, 14, STONE, 4.0, 0.1)
	_box(20, 84, 56, 12, STONE, 4.0, 0.1)
	for x in [24, 66]:
		_box(x, 34, 6, 52, WOOD, 3.0, 0.1)
	_c(Vector2(48, 62), Vector2(48, 78), 9.0, 12.0, STONE, 0.1)
	_c(Vector2(48, 50), Vector2(48, 51), 8.0, 7.6, STONE)
	_p([Vector2(38, 60), Vector2(58, 60), Vector2(62, 70), Vector2(48, 74), Vector2(34, 70)], CLOTHS[0], 4.0)
	for x in [45, 51]:
		_d(Vector2(x - 1, 51), Vector2(x + 1, 51), 0.6, SPIRIT[3] if lit else STONE[0])
	_p([Vector2(4, 40), Vector2(18, 26), Vector2(48, 14), Vector2(78, 26), Vector2(92, 40), Vector2(48, 34)], ROOF, 6.0, 0.05)
	_c(Vector2(48, 15), Vector2(48, 8), 3.0, 1.4, GOLD)
	_outline()
	for x in [28, 68]:
		_dark(_cones([[Vector2(x, 84), Vector2(x, 80), 1.8, 1.6]], 0.0, 0.0), BONE[2])
		if lit:
			_dark(_cones([[Vector2(x, 77), Vector2(x, 71), 2.4, 0.5]], 0.0, 0.0), SPIRIT[2])
			_dark(_cones([[Vector2(x, 77), Vector2(x, 74), 1.2, 0.5]], 0.0, 0.0), SPIRIT[4])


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


func _draw_well() -> void:
	for x in [14, 62]:
		_box(x, 20, 6, 44, WOOD, 3.0, 0.1)
	for y in range(-9, 10):
		for x in range(-28, 29):
			if Vector2(x / 28.0, y / 9.0).length() < 1.0:
				_put(Vector2i(41 + x, 56 + y), Color8(12, 14, 26) if y < 3 else Color8(28, 44, 66))
	for i in 9:
		var a := PI * i / 8.0
		var at := Vector2(41, 58) + Vector2(cos(a) * 29, sin(a) * 9)
		_c(at, at + Vector2(0, 15), 5.4, 5.0, STONE, 0.12)
	_d(Vector2(41, 26), Vector2(41, 48), 0.7, BONE[1])
	_c(Vector2(41, 48), Vector2(41, 54), 5.0, 4.0, WOOD)
	_p([Vector2(4, 24), Vector2(41, 4), Vector2(78, 24), Vector2(41, 20)], ROOF, 5.0, 0.05)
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
