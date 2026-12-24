extends "res://tools/make_field_props.gd"

# Escenario del Bosque de Seda, Las Forjas y Cumbres Blancas. Todo va a
# assets/world/zonas/. Los pies de cada pieza quedan 4 px por encima del borde.
# Ejecutar: godot --headless --path . --script res://tools/make_zone_props.gd
# (con "-- bamboo loom" al final solo se rehacen esas piezas)

const OUT := "res://assets/world/zonas/"

const CANE: Array[Color] = [Color8(18, 44, 42), Color8(30, 70, 56), Color8(50, 100, 70), Color8(84, 138, 86), Color8(134, 180, 108)]
const LEAF: Array[Color] = [Color8(12, 30, 36), Color8(18, 46, 46), Color8(28, 68, 58), Color8(46, 96, 70), Color8(78, 130, 84)]
const SILK: Array[Color] = [Color8(84, 96, 112), Color8(126, 140, 152), Color8(172, 184, 188), Color8(214, 222, 218), Color8(246, 248, 240)]
const GLOWSILK: Array[Color] = [Color8(56, 98, 104), Color8(86, 146, 140), Color8(136, 200, 176), Color8(196, 240, 208), Color8(240, 255, 236)]
const MOSS: Array[Color] = [Color8(20, 40, 38), Color8(34, 62, 50), Color8(54, 90, 62), Color8(86, 122, 76)]
const OLDRED: Array[Color] = [Color8(50, 18, 32), Color8(84, 28, 40), Color8(122, 42, 48), Color8(160, 66, 60)]
const JADE: Array[Color] = [Color8(26, 92, 84), Color8(60, 164, 132), Color8(132, 232, 178), Color8(226, 255, 224)]
const IRON: Array[Color] = [Color8(26, 22, 32), Color8(42, 37, 48), Color8(62, 56, 68), Color8(90, 82, 92), Color8(128, 118, 124)]
const BRICK: Array[Color] = [Color8(34, 18, 24), Color8(58, 30, 34), Color8(86, 46, 44), Color8(116, 66, 56), Color8(150, 92, 72)]
const BASALT: Array[Color] = [Color8(20, 16, 24), Color8(34, 27, 36), Color8(52, 42, 50), Color8(76, 62, 67), Color8(106, 88, 88)]
const LAVA: Array[Color] = [Color8(120, 26, 28), Color8(196, 54, 30), Color8(246, 120, 40), Color8(255, 194, 84), Color8(255, 244, 178)]
const SNOW: Array[Color] = [Color8(94, 114, 158), Color8(136, 158, 194), Color8(184, 202, 224), Color8(224, 234, 244), Color8(252, 254, 255)]
const ICE: Array[Color] = [Color8(34, 70, 134), Color8(54, 112, 180), Color8(94, 164, 218), Color8(156, 212, 242), Color8(222, 246, 255)]
const FIR: Array[Color] = [Color8(18, 34, 52), Color8(26, 52, 68), Color8(38, 76, 84), Color8(58, 104, 102)]
const COLDSTONE: Array[Color] = [Color8(42, 46, 70), Color8(64, 70, 98), Color8(92, 100, 128), Color8(128, 138, 162), Color8(172, 182, 198)]
const BRONZE: Array[Color] = [Color8(30, 46, 50), Color8(48, 74, 72), Color8(76, 108, 96), Color8(116, 146, 118), Color8(168, 186, 142)]

var _only := OS.get_cmdline_user_args()


func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	outline = Color8(12, 10, 18)
	line = Color8(20, 17, 27)
	# Bosque de Seda
	_sheet("bamboo", Vector2i(176, 232), range(4), func(f) -> void: _draw_bamboo(f / 4.0))
	_sheet("webbed_bamboo", Vector2i(200, 208), range(4), func(f) -> void: _draw_webbed(f / 4.0))
	_sheet("cocoon", Vector2i(64, 92), range(2), _draw_cocoon)
	_sheet("stump", Vector2i(88, 60), [0], func(_f) -> void: _draw_stump())
	_sheet("moss_lantern", Vector2i(56, 92), range(6), func(f) -> void: _draw_lantern(f / 6.0, STONE, MOSS, JADE))
	_sheet("torii_silk", Vector2i(232, 204), [0], func(_f) -> void: _draw_torii(OLDRED, MOSS, true))
	_sheet("loom", Vector2i(272, 216), range(4), func(f) -> void: _draw_loom(f / 4.0))
	_sheet("web", Vector2i(112, 84), [0], func(_f) -> void: _draw_floor_web())
	# Las Forjas
	_sheet("furnace", Vector2i(184, 208), range(6), func(f) -> void: _draw_furnace(f / 6.0))
	_sheet("anvil", Vector2i(100, 64), [0], func(_f) -> void: _draw_anvil())
	_sheet("slag", Vector2i(108, 64), [0], func(_f) -> void: _draw_slag())
	_sheet("crucible", Vector2i(104, 116), range(6), func(f) -> void: _draw_crucible(f / 6.0))
	_sheet("basalt", Vector2i(92, 136), [0], func(_f) -> void: _draw_basalt())
	_sheet("bellows", Vector2i(136, 88), range(4), func(f) -> void: _draw_bellows(f / 4.0))
	_sheet("vent", Vector2i(80, 44), range(4), func(f) -> void: _draw_vent(f / 4.0))
	# Cumbres Blancas
	_sheet("snow_pine", Vector2i(152, 212), [0], func(_f) -> void: _draw_snow_pine())
	_sheet("ice_crystal", Vector2i(108, 112), range(6), func(f) -> void: _draw_crystal(f / 6.0))
	_sheet("snow_lantern", Vector2i(56, 92), range(6), func(f) -> void: _draw_lantern(f / 6.0, COLDSTONE, SNOW, ICE.slice(1)))
	_sheet("frozen_soldier", Vector2i(72, 100), range(2), _draw_frozen)
	_sheet("bell", Vector2i(208, 212), [0], func(_f) -> void: _draw_bell())
	_sheet("torii_snow", Vector2i(232, 204), [0], func(_f) -> void: _draw_torii(CLOTHS[0], SNOW, false))
	_sheet("snow_rock", Vector2i(108, 72), [0], func(_f) -> void: _draw_snow_rock())
	_sheet("throne", Vector2i(248, 216), range(4), func(f) -> void: _draw_throne(f / 4.0))
	_sheet("ice_shard", Vector2i(48, 24), range(4), func(f) -> void: _draw_shard(f / 4.0))
	_sheet("silk_ball", Vector2i(40, 32), range(4), func(f) -> void: _draw_silk_ball(f / 4.0))
	_sheet("plants", Vector2i(40, 44), range(36), func(f) -> void: _draw_plant(int(f / 4), f % 4 / 4.0), 4)
	if _only.is_empty() or "lava" in _only:
		_lava_tile()
	quit(0 if _ok else 1)


func _sheet(file: String, size: Vector2i, frames: Array, draw: Callable, cols := 0) -> void:
	if not _only.is_empty() and not file in _only:
		return
	cell = size
	_ok = _write_sheet(OUT + file + ".png", frames, cols if cols > 0 else frames.size(), draw) and _ok


# Manchas (nieve, musgo) sobre lo ya pintado: caen en los bordes que miran arriba.
func _cap(ramp: Array, depth: int, amount := 1.0, salt := 0) -> void:
	var src := _img.duplicate() as Image
	for x in cell.x:
		var run := 0
		for y in cell.y:
			var here := src.get_pixel(x, y).a > 0.5
			run = run + 1 if here else 0
			if not here:
				continue
			var want := depth * (0.45 + 0.9 * _noise(x * 0.16 + salt, y * 0.05)) * amount
			if _noise(x * 0.09 + salt * 3, y * 0.09) > amount * 1.1:
				continue
			if run <= want:
				_put(Vector2i(x, y), ramp[clampi(ramp.size() - 1 - int(run / want * 2.6), 0, ramp.size() - 1)])


func _thread(a: Vector2, b: Vector2, sag: float, tone := 3, every := 1) -> void:
	var n := maxi(2, int(a.distance_to(b)))
	for i in n:
		var t := i / float(n - 1)
		var q := Vector2i((a.lerp(b, t) + Vector2(0, sag * sin(PI * t))).round())
		if _inside(q) and i % every == 0:
			_put(q, SILK[tone])


# Telarana entre puntos de anclaje.
func _web_at(c: Vector2, radius: Vector2, spokes: int, rings: int, turn: float) -> void:
	for i in spokes:
		var d := Vector2.from_angle(TAU * i / spokes + turn) * radius * (0.82 + 0.3 * _hash(i, spokes))
		var e := Vector2.from_angle(TAU * (i + 1) / spokes + turn) * radius * (0.82 + 0.3 * _hash((i + 1) % spokes, spokes))
		_thread(c, c + d, 0.0, 3)
		for r in rings:
			var k := (r + 0.8) / rings
			var a := c + d * k
			var b := c + e * k
			var mid := a.lerp(b, 0.5).lerp(c, 0.12)
			_thread(a, mid, 0.0, 2)
			_thread(mid, b, 0.0, 4 if (i + r) % 4 == 0 else 2)


# ---------------------------------------------------------- BOSQUE DE SEDA
func _cane(foot: Vector2, top: Vector2, r: float, seed_: int) -> void:
	var n := 7
	for i in n:
		var a := foot.lerp(top, i / float(n))
		var b := foot.lerp(top, (i + 1.0) / n)
		_c(a, b.lerp(a, 0.05), r * (1.0 - 0.06 * i), r * (0.96 - 0.06 * i), CANE, 0.05)
		_d(b + Vector2(-r, 0), b + Vector2(r, 0), 0.7, CANE[0])
		_d(b + Vector2(-r * 0.6, -1.6), b + Vector2(r * 0.3, -1.6), 0.4, CANE[4])
	if seed_ % 2 == 0:
		_leaves(foot.lerp(top, 0.46), 1.0 if seed_ % 4 == 0 else -1.0, 5, seed_, 0.0)


func _leaves(at: Vector2, side: float, count: int, seed_: int, sway: float) -> void:
	for i in count:
		var a := lerpf(-0.75, 0.95, _hash(i, seed_))
		var long := lerpf(13.0, 24.0, _hash(i + 9, seed_))
		var from := at + Vector2(side * 2.0 * i, -1.5 * i + 5.0 * _hash(i, seed_ + 3))
		var dir := Vector2(side * cos(a), sin(a) + 0.15)
		var tip := from + dir * long + Vector2(sway, absf(sway) * 0.3)
		var mid := from.lerp(tip, 0.45) + Vector2(0, -2.5)
		var tones := LEAF.slice(1) if _hash(i, seed_ + 5) > 0.4 else LEAF.slice(0, 4)
		_paint(_cones([[from, mid, 0.8, 2.7], [mid, tip, 2.7, 0.3]], 0.0, 0.0), tones, 2.4, 0.0)


func _draw_bamboo(u: float) -> void:
	var sway := 2.0 * sin(TAU * u)
	for i in 6:
		var x := [60, 112, 82, 98, 70, 124][i] as float
		var y := [218, 220, 226, 214, 212, 226][i] as float
		var lean := [-22, 24, -8, 6, -34, 34][i] as float
		var top := Vector2(x + lean + sway * (0.6 + 0.1 * i), [52, 46, 26, 34, 84, 92][i])
		_cane(Vector2(x, y), top, [4.0, 4.0, 4.8, 3.6, 3.0, 3.2][i], i + 1)
	for i in 15:
		var at := Vector2(88, 56) + Vector2(cos(i * 2.4) * 54.0 * sqrt((i + 1) / 15.0), sin(i * 2.4) * 36.0 * sqrt((i + 1) / 15.0))
		_leaves(at + Vector2(sway * 0.7, 0), -1.0 if at.x < 88 else 1.0, 6, i * 7 + 2, sway * 0.5)
	for i in 6:
		_leaves(Vector2(62 + 11 * i, 222), -1.0 if i < 3 else 1.0, 3, i + 90, 0.0)
	_outline()


func _draw_webbed(u: float) -> void:
	var sway := 1.4 * sin(TAU * u)
	for i in 6:
		var x := [26, 40, 172, 158, 16, 184][i] as float
		_cane(Vector2(x, 200 - (i % 3) * 3), Vector2(x + [-4, 14, 4, -12, -8, 8][i] + sway, [24, 40, 20, 44, 80, 76][i]), [4.6, 3.8, 4.6, 3.8, 3.0, 3.0][i], i + 1)
	for i in 10:
		var at := Vector2(30 if i % 2 else 170, 24 + 7 * i)
		_leaves(at + Vector2(sway, 0), -1.0 if (i / 2) % 2 else 1.0, 5, i * 5 + 1, sway * 0.5)
	_outline()
	# Tela tensada entre las canas, con lo que cayo en ella.
	var c := Vector2(100, 104)
	for k in 5:
		_thread(c, [Vector2(34, 40), Vector2(168, 44), Vector2(30, 178), Vector2(172, 172), Vector2(100, 40)][k], 0.0, 3)
	_web_at(c, Vector2(62, 60), 11, 6, 0.2 + 0.01 * sin(TAU * u))
	for q in [Vector2(76, 88), Vector2(126, 128)]:
		_c(q, q + Vector2(3, 9), 5.0, 3.6, SILK, 0.3)
	for k in 6:
		var q := Vector2(60 + 16 * k, 74 + 60 * _hash(k, 8))
		_spark(q, 1 if fposmod(u + _hash(k, 2), 1.0) < 0.6 else 2, SILK[4], SILK[3])


# Disparos: carambano y ovillo, volando a la derecha.
func _draw_shard(u: float) -> void:
	_p([Vector2(8, 12), Vector2(14, 6), Vector2(30, 6.6), Vector2(45, 12), Vector2(30, 17.4), Vector2(14, 18)], ICE, 4.0)
	_d(Vector2(16, 10), Vector2(38, 11.4), 0.7, ICE[4])
	_d(Vector2(20, 14), Vector2(30, 14), 0.5, ICE[1])
	_outline()
	for k in 5:
		var t := fposmod(u + _hash(k, 4), 1.0)
		_spark(Vector2(12 - 10 * t, 5 + 14 * _hash(k, 9)), 1 if t > 0.5 else 2, ICE[4], ICE[3])


func _draw_silk_ball(u: float) -> void:
	_c(Vector2(25, 16), Vector2(26, 16), 9.0, 9.0, SILK, 0.1)
	for k in 5:
		var a := TAU * (u + k / 5.0)
		_d(Vector2(25, 16) + Vector2.from_angle(a) * 7.0, Vector2(25, 16) + Vector2.from_angle(a + 1.9) * 7.0, 0.5, SILK[1])
	_outline()
	for k in 3:
		_thread(Vector2(17, 11 + 5 * k), Vector2(2, 9 + 7 * k + 2.0 * sin(TAU * u + k)), 0.0, 3)


# 0 cerrado, con algo que brilla dentro; 1 mas ancho, con una mano fuera.
func _draw_cocoon(kind: int) -> void:
	var foot := Vector2(32, 86)
	var ramp := SILK
	if kind == 0:
		_paint(_cones([[foot + Vector2(0, -14), foot + Vector2(1, -40), 14.0, 17.0], [foot + Vector2(1, -40), foot + Vector2(-2, -68), 17.0, 6.0]], 4.0, 1.0), ramp, 15.0, 0.4)
	else:
		_paint(_cones([[foot + Vector2(-2, -13), foot + Vector2(-2, -32), 17.0, 19.0], [foot + Vector2(-2, -32), foot + Vector2(5, -56), 19.0, 7.0]], 4.0, 1.2), ramp, 16.0, 0.4)
		_c(foot + Vector2(10, -36), foot + Vector2(20, -44), 2.4, 2.0, BONE)
		for k in 4:
			_c(foot + Vector2(20, -44), foot + Vector2(21 + 2.5 * k, -51 + 2.5 * k), 1.0, 0.7, BONE)
	# Vueltas de hilo.
	for i in 13:
		var y := foot.y - 6.0 - i * 5.4
		var wide := 17.0 * sin(PI * clampf((i + 2.4) / 16.5, 0.0, 1.0))
		_thread(Vector2(foot.x - wide, y + 3), Vector2(foot.x + wide, y - 3 + 4 * _hash(i, kind)), 3.0, 0 if i % 3 else 4)
	_paint(_cones([[foot + Vector2(-17, -1), foot + Vector2(17, -1), 3.4, 3.4]], 0.0, 1.6), ramp, 4.0, 0.4)
	_outline()
	if kind == 0:
		for r in [[9.0, 0], [6.0, 1], [3.4, 2]]:
			for y in range(-14, 15):
				for x in range(-9, 10):
					var q := Vector2i(foot) + Vector2i(x, y - 38)
					if Vector2(x, y * 0.7).length() < r[0] and (r[1] > 0 or (x + y) % 2 == 0):
						_put(q, GLOWSILK[r[1] + 1])
	for k in 5:
		_thread(foot + Vector2(-10 + 5 * k, -8), foot + Vector2(-28 + 14 * k, 1), 2.0, 3)


func _draw_stump() -> void:
	for side in [-1.0, 1.0]:
		_c(Vector2(44 + 14 * side, 48), Vector2(44 + 36 * side, 55), 6.0, 1.6, CHAR, 0.2)
	_c(Vector2(44, 48), Vector2(44, 26), 22.0, 19.0, CHAR, 0.3)
	_p([Vector2(25, 22), Vector2(34, 14), Vector2(54, 13), Vector2(64, 22), Vector2(54, 30), Vector2(34, 30)], WOOD, 5.0, 0.2)
	for r in [5.0, 9.0, 13.0]:
		for i in 40:
			var a := TAU * i / 40.0
			_put(Vector2i(Vector2(44, 22) + Vector2(cos(a) * r, sin(a) * r * 0.42)), WOOD[1])
	_outline()
	_cap(MOSS, 5, 0.6, 4)
	for k in 5:
		_c(Vector2(20 + k * 4, 44 - k % 2 * 5), Vector2(20 + k * 4, 41 - k % 2 * 5), 0.8, 0.8, BONE)
		_c(Vector2(18 + k * 4, 40 - k % 2 * 5), Vector2(22 + k * 4, 40 - k % 2 * 5), 2.0, 2.0, GLOWSILK)


# Farol de piedra: musgo y luz verde en el bosque, nieve y luz azul en la cumbre.
func _draw_lantern(u: float, stone: Array, top: Array, light: Array) -> void:
	_box(12, 80, 32, 8, stone, 3.0, 0.15)
	_box(22, 52, 12, 29, stone, 4.0, 0.15)
	_box(14, 46, 28, 7, stone, 3.0, 0.15)
	_box(17, 30, 22, 17, stone, 3.0, 0.1)
	_p([Vector2(6, 31), Vector2(16, 18), Vector2(28, 12), Vector2(40, 18), Vector2(50, 31), Vector2(28, 28)], stone, 6.0, 0.15)
	_c(Vector2(28, 12), Vector2(28, 7), 3.6, 1.4, stone)
	_outline()
	_cap(top, 5, 0.8 if top == SNOW else 0.55, 2)
	for y in range(33, 46):
		for x in range(21, 35):
			var k := 1.0 - Vector2((x - 27.5) / 8.0, (y - 40.0 + sin(TAU * u + x * 0.5)) / 8.0).length()
			_put(Vector2i(x, y), light[clampi(int(k * 4.6 + 0.5 + 0.3 * sin(TAU * u)), 0, light.size() - 1)])
	for x in [27, 28]:
		for y in range(33, 46):
			_put(Vector2i(x, y), stone[0])


# Portico: con hiedra y telas, o cargado de nieve.
func _draw_torii(red: Array, top: Array, webs: bool) -> void:
	for x in [52.0, 180.0]:
		var lean := 5.0 if webs and x > 100 else 0.0
		_c(Vector2(x + lean, 194), Vector2(x, 40), 8.0, 6.6, red, 0.12)
		_box(x + lean - 13, 184, 26, 14, STONE, 4.0, 0.2)
	_box(34, 68, 164, 11, red, 4.0, 0.12)
	_box(108, 44, 16, 26, red, 3.0, 0.1)
	_p([Vector2(12, 22), Vector2(116, 30), Vector2(220, 22), Vector2(212, 46), Vector2(116, 48), Vector2(20, 46)], red, 6.0, 0.12)
	_p([Vector2(6, 14), Vector2(116, 24), Vector2(226, 14), Vector2(220, 28), Vector2(116, 34), Vector2(12, 28)], CHAR, 5.0, 0.12)
	# Cuerda sagrada con papeles.
	for i in 12:
		var x := 60.0 + i * 10.2
		var sag := 12.0 * sin(PI * i / 11.0)
		_c(Vector2(x, 84 + sag), Vector2(x + 9, 84 + 12.0 * sin(PI * (i + 1) / 12.0)), 2.8, 2.8, BONE, 0.25)
		if i % 3 == 1:
			_p([Vector2(x, 88 + sag), Vector2(x + 6, 88 + sag), Vector2(x + 9, 97 + sag), Vector2(x + 4, 97 + sag), Vector2(x + 7, 107 + sag), Vector2(x - 1, 98 + sag)], SILK, 2.0)
	_outline()
	_cap(top, 9 if not webs else 5, 0.95 if not webs else 0.6, 7)
	if webs:
		_web_at(Vector2(168, 100), Vector2(30, 28), 9, 5, 0.3)
		_web_at(Vector2(66, 60), Vector2(18, 16), 8, 4, 0.1)
		for k in 7:
			_thread(Vector2(30 + 28 * k, 48), Vector2(30 + 28 * k + 4, 66 + 34 * _hash(k, 4)), 0.0, 2)


# Telar gigante de la Madre: la tela tiene dibujada una puerta abierta.
func _draw_loom(u: float) -> void:
	for x in [26.0, 246.0]:
		_c(Vector2(x, 208), Vector2(x, 16), 8.0, 7.0, WOOD, 0.2)
		_box(x - 16, 198, 32, 13, WOOD, 4.0, 0.2)
	for y in [24.0, 176.0]:
		_c(Vector2(12, y), Vector2(260, y), 7.0, 7.0, WOOD, 0.15)
		for x in [26.0, 246.0]:
			_c(Vector2(x - 9, y - 8), Vector2(x + 9, y + 8), 1.8, 1.8, BONE)
			_c(Vector2(x + 9, y - 8), Vector2(x - 9, y + 8), 1.8, 1.8, BONE)
	_outline()
	for x in range(38, 235):
		for y in range(31, 170):
			var woven := y < 128 + 10.0 * _noise(x * 0.13, 4.0)
			var wave := sin(TAU * u + x * 0.05) * 0.4
			if not woven:
				if x % 4 == 0:
					_put(Vector2i(x, y), SILK[3 if (y + x) % 9 else 4])
				continue
			var tone := 1.9 + wave + 0.7 * _noise(x * 0.07, y * 0.03) - (0.6 if (x + y) % 2 == 0 else 0.0)
			var c: Color = SILK[clampi(int(tone), 0, 4)]
			# Dibujo: seis banderas y una puerta entre dos arboles.
			var v := Vector2(x - 136, y - 84)
			var arch := absf(v.x) < 26.0 and v.y > -34.0 and v.y < 38.0
			if arch:
				c = CLOTHS[0][2 if absf(v.x) > 20.0 or v.y < -28.0 else 0]
				if absf(v.x) < 4.0 and v.y > 4.0:
					c = CLOTHS[0][3]
			for k in 6:
				var fx := absf(x - (54.0 + 17.0 * k + (68.0 if k > 2 else 0.0)))
				if fx < 6.0 and y > 52 and y < 96 - int(fx):
					c = CLOTHS[0][2 if fx < 3.0 else 1]
				elif fx < 1.0 and y >= 90 and y < 118:
					c = WOOD[1]
			if y > 116 and y < 122 or y > 36 and y < 41:
				c = GOLD[1 + (x / 3) % 2]
			_put(Vector2i(x, y), c)
	_c(Vector2(34, 132), Vector2(238, 132), 3.4, 3.4, WOOD, 0.1)
	for k in 9:
		_thread(Vector2(20 + 29 * k, 180), Vector2(8 + 32 * k, 210), 3.0, 3)
	_web_at(Vector2(30, 40), Vector2(26, 26), 8, 4, 0.4)
	_web_at(Vector2(240, 44), Vector2(28, 28), 9, 4, 0.1)


# Tela del suelo que frena: tumbada, mas densa que las de adorno.
func _draw_floor_web() -> void:
	var c := Vector2(56, 42)
	for y in cell.y:
		for x in cell.x:
			var k := Vector2((x - c.x) / 50.0, (y - c.y) / 36.0).length() + 0.2 * (_noise(x * 0.16, y * 0.2) - 0.5)
			if k < 0.86 and (x + y) % 2 == 0:
				_put(Vector2i(x, y), Color(SILK[1], 0.55))
	_web_at(c, Vector2(52, 38), 13, 7, 0.15)
	_web_at(c, Vector2(50, 36), 13, 3, 0.4)


# --------------------------------------------------------------- LAS FORJAS
func _draw_furnace(u: float) -> void:
	# Cuerpo de ladrillo abombado.
	_p([Vector2(18, 202), Vector2(20, 120), Vector2(36, 84), Vector2(62, 66), Vector2(122, 66), Vector2(148, 84), Vector2(164, 120), Vector2(166, 202)], BRICK, 26.0, 0.15)
	for row in 17:
		var y := 72 + row * 8
		for x in range(20, 166):
			if _img.get_pixel(x, y).a > 0.0:
				_put(Vector2i(x, y), BRICK[0])
			if (x + (row % 2) * 9) % 18 == 0:
				for j in 8:
					if _inside(Vector2i(x, y + j)) and y + j < 202 and _img.get_pixel(x, y + j).a > 0.0:
						_put(Vector2i(x, y + j), BRICK[0])
	# Chimenea y zunchos de hierro.
	_box(70, 14, 44, 56, BRICK, 8.0, 0.2)
	_box(64, 8, 56, 11, IRON, 3.0, 0.1)
	_c(Vector2(24, 112), Vector2(160, 112), 4.0, 4.0, IRON)
	for x in [30, 52, 132, 154]:
		_d(Vector2(x, 111), Vector2(x, 111), 1.6, IRON[4])
	_box(10, 194, 164, 11, BASALT, 4.0, 0.2)
	# Boca en forma de cara de oni: cejas, colmillos y fuego dentro.
	_p([Vector2(52, 188), Vector2(50, 156), Vector2(62, 138), Vector2(92, 130), Vector2(122, 138), Vector2(134, 156), Vector2(132, 188)], IRON, 5.0, 0.1)
	_outline()
	for y in range(140, 187):
		for x in range(58, 127):
			var v := Vector2((x - 92.0) / 34.0, (y - 187.0) / 46.0)
			if absf(v.x) > 1.0 or v.y < -sqrt(maxf(0.0, 1.0 - v.x * v.x * 0.75)):
				continue
			var lick := _noise(x * 0.13 + 3.0, y * 0.09 + u * 5.0) * (1.0 - u) + _noise(x * 0.13 + 3.0, y * 0.09 + u * 5.0 - 5.0) * u
			_put(Vector2i(x, y), LAVA[clampi(int((1.25 + v.y * 0.9) * 3.6 + lick * 2.6 - 1.4), 0, 4)])
	for x in [66, 84, 100, 118]:
		_p([Vector2(x - 5, 141 + absf(x - 92) * 0.25), Vector2(x + 5, 141 + absf(x - 92) * 0.25), Vector2(x, 157)], BONE, 2.6)
	for side in [-1.0, 1.0]:
		_c(Vector2(92 + 16 * side, 128), Vector2(92 + 42 * side, 118), 4.4, 2.6, IRON)
		var eye := Vector2(92 + 26 * side, 131)
		_d(eye, eye, 4.2, LAVA[1])
		_d(eye, eye, 2.4 + 0.5 * sin(TAU * u), LAVA[3])
	for k in 9:
		var t := fposmod(u + _hash(k, 3), 1.0)
		_spark(Vector2(76 + 34 * _hash(k, 5) + 6 * sin(t * 6.0), 10 - t * 9.0), 1, LAVA[4], LAVA[2])


func _draw_anvil() -> void:
	_c(Vector2(50, 54), Vector2(50, 44), 19.0, 16.0, WOOD, 0.25)
	_p([Vector2(6, 18), Vector2(30, 14), Vector2(78, 14), Vector2(92, 20), Vector2(78, 28), Vector2(64, 30), Vector2(60, 40), Vector2(70, 46), Vector2(30, 46), Vector2(40, 40), Vector2(36, 30), Vector2(24, 28)], IRON, 6.0, 0.1)
	_d(Vector2(28, 16), Vector2(78, 16), 0.8, IRON[4])
	# Espada a medio forjar.
	_p([Vector2(28, 14), Vector2(74, 8), Vector2(86, 7), Vector2(76, 13), Vector2(30, 17)], LAVA, 3.0)
	_outline()
	for k in 4:
		_spark(Vector2(46 + 9 * k, 5 + 3 * (k % 2)), 1, LAVA[4], LAVA[2])


func _draw_slag() -> void:
	_paint(_cones([[Vector2(24, 48), Vector2(82, 50), 13.0, 11.0], [Vector2(40, 34), Vector2(62, 30), 14.0, 11.0]], 6.0, 2.6), BASALT, 14.0, 0.5)
	for y in cell.y:
		for x in cell.x:
			if _img.get_pixel(x, y).a > 0.0 and absf(_noise(x * 0.12, y * 0.15) - 0.5) < 0.035:
				_put(Vector2i(x, y), LAVA[clampi(int(1.0 + 3.5 * _noise(x * 0.05 + 8.0, y * 0.06)), 0, 4)])
	for q in [Vector2(30, 26), Vector2(74, 34)]:
		_p([q, q + Vector2(5, -14), q + Vector2(8, -13), q + Vector2(7, 2)], STEEL, 2.0)
	_outline()


# Crisol colgado de su tripode, lleno de metal.
func _draw_crucible(u: float) -> void:
	for x in [[52, 12, 52, 8], [48, 10, 14, 110], [56, 10, 90, 110]]:
		_c(Vector2(x[0], x[1]), Vector2(x[2], x[3]), 3.4, 3.4, IRON, 0.1)
	for y in range(14, 46, 6):
		_c(Vector2(52, y), Vector2(52, y + 3), 1.7, 1.7, IRON)
	_p([Vector2(22, 58), Vector2(26, 80), Vector2(38, 95), Vector2(66, 95), Vector2(78, 80), Vector2(82, 58)], IRON, 10.0, 0.1)
	_c(Vector2(24, 57), Vector2(80, 57), 5.0, 5.0, IRON)
	_c(Vector2(26, 54), Vector2(52, 44), 1.6, 1.6, IRON)
	_c(Vector2(78, 54), Vector2(52, 44), 1.6, 1.6, IRON)
	_outline()
	for y in range(52, 61):
		for x in range(26, 79):
			if Vector2((x - 52) / 26.0, (y - 56) / 4.4).length() < 1.0:
				_put(Vector2i(x, y), LAVA[clampi(int(2.2 + 2.6 * _noise(x * 0.16 + 4.0 * sin(TAU * u), y * 0.4 + 9.0)), 0, 4)])
	var drip := 8.0 + 5.0 * sin(TAU * u)
	_dark(_cones([[Vector2(70, 59), Vector2(71, 64 + drip), 2.4, 1.5]], 0.0, 0.0), LAVA[2])
	_dark(_cones([[Vector2(70, 59), Vector2(70.6, 60 + drip), 1.2, 0.6]], 0.0, 0.0), LAVA[4])
	for k in 5:
		var t := fposmod(u + _hash(k, 6), 1.0)
		_spark(Vector2(32 + 40 * _hash(k, 7), 50 - 26 * t), 1, LAVA[4], LAVA[1 + k % 2])


func _draw_basalt() -> void:
	for c in [[22, 118, 46], [66, 120, 34], [40, 124, 12], [56, 128, 62], [28, 130, 84], [74, 129, 88]]:
		var x: float = c[0]
		_p([Vector2(x - 11, c[1]), Vector2(x - 11, c[2] + 6), Vector2(x - 4, c[2]), Vector2(x + 7, c[2] + 1), Vector2(x + 11, c[2] + 7), Vector2(x + 11, c[1])], BASALT, 5.0, 0.25)
		_p([Vector2(x - 11, c[2] + 6), Vector2(x - 4, c[2]), Vector2(x + 7, c[2] + 1), Vector2(x + 11, c[2] + 7), Vector2(x + 2, c[2] + 11)], BASALT.slice(1), 3.0)
		_d(Vector2(x + 2, c[2] + 12), Vector2(x + 2, c[1] - 2), 0.6, BASALT[0])
	for k in 3:
		_d(Vector2(20 + 22 * k, 126 - 3 * k), Vector2(26 + 21 * k, 112 - 5 * k), 0.9, LAVA[1])
		_d(Vector2(26 + 21 * k, 112 - 5 * k), Vector2(22 + 21 * k, 102 - 5 * k), 0.6, LAVA[2])
	_outline()


func _draw_bellows(u: float) -> void:
	var lift := 9.0 * sin(TAU * u)
	_box(14, 70, 104, 9, WOOD, 3.0, 0.2)
	for x in [24.0, 104.0]:
		_c(Vector2(x, 82), Vector2(x, 72), 4.0, 4.0, WOOD)
	for i in 5:
		var y := 66.0 - i * (5.0 + lift * 0.22)
		_c(Vector2(28 + i, y), Vector2(98 - i, y), 4.6, 4.6, BRICK if i % 2 else CHAR, 0.1)
	var top := 66.0 - 5 * (5.0 + lift * 0.22)
	_p([Vector2(20, top), Vector2(104, top - 5), Vector2(112, top - 1), Vector2(104, top + 6), Vector2(20, top + 7)], WOOD, 3.0, 0.2)
	_c(Vector2(98, 62), Vector2(130, 70), 5.0, 2.6, IRON)
	_c(Vector2(20, top), Vector2(5, top - 12), 2.4, 2.4, WOOD)
	for x in [34, 62, 90]:
		_d(Vector2(x, top + 1), Vector2(x, top + 1), 1.4, GOLD[2])
	_outline()


# Boca de fuego en el suelo; las llamas las pone hazard.gd.
func _draw_vent(u: float) -> void:
	for i in 14:
		var a := TAU * i / 14.0
		var q := Vector2(40 + cos(a) * 29, 22 + sin(a) * 13)
		_c(q, q + Vector2(2, 0), 5.6 + 1.6 * _hash(i, 2), 5.0, BASALT, 0.3)
	_outline()
	for y in range(8, 36):
		for x in range(14, 67):
			var k := 1.0 - Vector2((x - 40) / 23.0, (y - 22) / 9.0).length()
			if k > 0.0:
				_put(Vector2i(x, y), LAVA[clampi(int(k * 3.0 + 1.6 * _noise(x * 0.2 + sin(TAU * u), y * 0.3 + cos(TAU * u)) - 0.3 + 0.3 * sin(TAU * u)), 0, 4)])


# Textura que se repite para los rios de lava: costra oscura con vetas vivas.
func _lava_tile() -> void:
	const N := 128
	var img := Image.create_empty(N, N, false, Image.FORMAT_RGB8)
	for y in N:
		for x in N:
			var bend := 9.0 * _loop_noise(x, y, 32.0, N, 5)
			var a := absf(_loop_noise(x + bend, y, 16.0, N, 11) - 0.5) * 2.0
			var b := absf(_loop_noise(x, y + bend, 32.0, N, 12) - 0.5) * 2.0
			var heat := 1.0 - minf(a * 1.5, b * 1.9) - 0.22 * _loop_noise(x, y, 4.0, N, 13)
			img.set_pixel(x, y, [Color8(74, 18, 24), Color8(122, 30, 28), Color8(184, 52, 30), Color8(236, 98, 36), Color8(255, 164, 62), Color8(255, 226, 132)][clampi(int(heat * 5.6 - 0.2), 0, 5)])
	_ok = img.save_png(OUT + "lava.png") == OK and _ok


# --------------------------------------------------------- CUMBRES BLANCAS
func _draw_snow_pine() -> void:
	_c(Vector2(76, 206), Vector2(76, 40), 7.0, 2.0, CHAR, 0.25)
	for side in [-1.0, 1.0]:
		_c(Vector2(76, 202), Vector2(76 + 16 * side, 207), 5.0, 1.0, CHAR, 0.2)
	for tier in range(6, -1, -1):
		var y := 34.0 + tier * 23.0
		var half := 15.0 + tier * 8.2
		var n := 5 + tier
		for i in n:
			var t := (i + 0.5) / n * 2.0 - 1.0
			var tip := Vector2(76 + half * t, y + 20.0 - 6.0 * absf(t) + 4.0 * _hash(i, tier))
			_paint(_cones([[Vector2(76 + half * t * 0.3, y - 6), tip, 6.4, 2.2]], 0.0, 1.6), FIR, 6.0, 0.45)
		# Nieve sobre las ramas.
		for i in n:
			var t := (i + 0.5) / n * 2.0 - 1.0
			var a := Vector2(76 + half * t * 0.35, y - 5)
			var b := Vector2(76 + half * t * 0.92, y + 11.0 - 6.0 * absf(t))
			_paint(_cones([[a, b, 5.0, 2.4]], 0.0, 1.8), SNOW.slice(0 if t > 0.2 else 1), 4.6, 0.3)
	_c(Vector2(76, 32), Vector2(76, 14), 6.0, 1.0, SNOW, 0.2)
	_outline()


func _shard(foot: Vector2, tip: Vector2, half: float, ramp: Array) -> void:
	var side := (tip - foot).normalized().orthogonal() * half
	var neck := foot.lerp(tip, 0.72)
	_p([foot - side * 0.7, neck - side, tip, neck + side, foot + side * 0.7], ramp, half * 0.9, 0.0)
	# Arista y cara en sombra.
	_d(foot + side * 0.15, neck + side * 0.1, 0.5, ICE[4])
	_d(neck + side * 0.1, tip, 0.4, ICE[4])


func _draw_crystal(u: float) -> void:
	for s in [[40, 96, 14, 40, 7.0], [70, 98, 96, 46, 7.0], [46, 100, 34, 16, 9.0], [62, 101, 72, 8, 10.0], [30, 103, 8, 74, 6.0], [80, 104, 102, 78, 6.0], [54, 106, 54, 44, 8.0]]:
		_shard(Vector2(s[0], s[1]), Vector2(s[2], s[3]), s[4], ICE)
	_paint(_cones([[Vector2(20, 103), Vector2(88, 103), 5.0, 5.0]], 0.0, 2.0), SNOW, 5.0, 0.3)
	_outline()
	for k in 4:
		var t := fposmod(u + k * 0.27, 1.0)
		if t < 0.5:
			_spark(Vector2([34, 72, 54, 92][k], [30, 24, 58, 60][k]), 2 + int(5.0 * sin(PI * t * 2.0)), Color.WHITE, ICE[3])


# Soldados que se quedaron esperando: 0 de pie con lanza, 1 sentado.
func _draw_frozen(kind: int) -> void:
	var y := 0.0 if kind == 0 else 22.0
	if kind == 0:
		_c(Vector2(58, 94), Vector2(55, 8), 1.6, 1.6, WOOD)
		_p([Vector2(52, 12), Vector2(55, 0), Vector2(58, 12)], STEEL, 2.0)
	for side in [-1.0, 1.0]:
		_c(Vector2(34 + 5 * side, 66 + y * 0.8), Vector2(34 + (8 if kind == 0 else 17) * side, 93), 5.0, 4.0, CLOTHS[2])
	_p([Vector2(22, 38 + y), Vector2(46, 38 + y), Vector2(48, 72 + y * 0.8), Vector2(20, 72 + y * 0.8)], CLOTHS[2], 7.0, 0.15)
	for k in 4:
		_d(Vector2(22, 45 + y + 7 * k), Vector2(46, 45 + y + 7 * k), 0.6, CLOTHS[2][0])
	for side in [-1.0, 1.0]:
		var hand := Vector2(55, 54) if kind == 0 and side > 0.0 else Vector2(34 + 12 * side, 68 + y)
		_c(Vector2(34 + 13 * side, 42 + y), hand, 5.0, 3.4, CLOTHS[2])
	_c(Vector2(34, 28 + y), Vector2(35, 32 + y), 7.0, 6.0, BONE)
	_dark(_cones([[Vector2(32, 29 + y), Vector2(38, 30 + y), 4.4, 3.8]], 0.0, 0.0), CHAR[0])
	_p([Vector2(16, 28 + y), Vector2(34, 14 + y), Vector2(53, 28 + y), Vector2(34, 25 + y)], COLDSTONE, 5.0)
	# Costra de hielo y nieve encima.
	for q in cell.y:
		for x in cell.x:
			var c := _img.get_pixel(x, q)
			if c.a > 0.0:
				_put(Vector2i(x, q), c.lerp(ICE[clampi(int(c.get_luminance() * 7.0) + 1, 0, 4)], 0.62))
	_paint(_cones([[Vector2(18, 95), Vector2(52, 95), 4.0, 4.0]], 0.0, 1.6), SNOW, 4.0, 0.3)
	_outline()
	_cap(SNOW, 6, 0.9, kind + 3)
	for k in 5:
		var at := Vector2(20 + 7 * k, 74 + y * 0.8)
		_p([at, at + Vector2(4, 0), at + Vector2(2, 7 + 5 * _hash(k, kind))], ICE.slice(2), 1.6)


# Campana de bronce bajo su tejadillo.
func _draw_bell() -> void:
	for x in [32.0, 176.0]:
		_c(Vector2(x - (6 if x < 100 else -6), 204), Vector2(x, 58), 6.0, 5.4, WOOD, 0.15)
		_box(x - (18 if x < 100 else 6), 198, 24, 10, COLDSTONE, 3.0, 0.2)
	_box(24, 64, 160, 9, WOOD, 3.0, 0.15)
	_box(28, 178, 152, 7, WOOD, 3.0, 0.15)
	_c(Vector2(104, 70), Vector2(104, 82), 4.0, 4.0, IRON)
	_p([Vector2(66, 164), Vector2(70, 118), Vector2(78, 94), Vector2(94, 82), Vector2(114, 82), Vector2(130, 94), Vector2(138, 118), Vector2(142, 164)], BRONZE, 24.0, 0.1)
	_c(Vector2(66, 164), Vector2(142, 164), 4.0, 4.0, BRONZE)
	for y in [104, 142]:
		_d(Vector2(72, y), Vector2(136, y), 0.9, BRONZE[0])
		_d(Vector2(72, y - 2), Vector2(120, y - 2), 0.5, BRONZE[4])
	for row in 3:
		for k in 5:
			var q := Vector2(82 + 11 * k, 112 + 10 * row)
			_c(q, q, 2.4, 2.4, BRONZE)
	_p([Vector2(6, 62), Vector2(30, 40), Vector2(60, 18), Vector2(148, 18), Vector2(178, 40), Vector2(202, 62), Vector2(104, 56)], CLOTHS[2], 12.0, 0.15)
	for k in 17:
		_d(Vector2(66 + k * 4.8, 21), Vector2(14 + k * 11.4, 58), 0.6, CLOTHS[2][0])
	_box(56, 10, 96, 10, COLDSTONE, 4.0, 0.15)
	_c(Vector2(174, 128), Vector2(146, 128), 4.0, 4.0, WOOD, 0.1)
	_outline()
	_cap(SNOW, 12, 0.95, 5)


func _draw_snow_rock() -> void:
	_p([Vector2(6, 66), Vector2(12, 40), Vector2(30, 22), Vector2(52, 26), Vector2(66, 14), Vector2(88, 28), Vector2(102, 66)], COLDSTONE, 13.0, 0.35)
	_d(Vector2(52, 26), Vector2(46, 60), 0.8, COLDSTONE[0])
	_d(Vector2(66, 40), Vector2(76, 62), 0.8, COLDSTONE[0])
	_outline()
	_cap(SNOW, 15, 1.0, 9)


# Trono de hielo de la Dama, con abanico de agujas detras.
func _draw_throne(u: float) -> void:
	for i in 13:
		var a := lerpf(-1.28, 1.28, i / 12.0)
		var long := 150.0 + 34.0 * cos(a * 1.3) - (16.0 if i % 2 else 0.0)
		var foot := Vector2(124 + 40 * a, 190)
		_shard(foot, foot + Vector2(sin(a) * long * 0.66, -cos(a * 0.8) * long), 9.0, ICE.slice(0, 4) if i % 2 else ICE)
	_box(74, 150, 100, 52, ICE, 10.0, 0.1)
	_box(88, 84, 72, 72, ICE.slice(0, 4), 8.0, 0.1)
	for side in [-1.0, 1.0]:
		_box(124 + 48 * side - 10, 128, 20, 70, ICE, 6.0, 0.1)
		_c(Vector2(124 + 48 * side, 124), Vector2(124 + 48 * side, 124), 10.0, 10.0, SNOW)
	_paint(_cones([[Vector2(26, 204), Vector2(222, 204), 8.0, 8.0]], 0.0, 2.4), SNOW, 8.0, 0.3)
	_paint(_cones([[Vector2(84, 150), Vector2(164, 150), 5.0, 5.0]], 0.0, 1.8), SNOW, 5.0, 0.3)
	_outline()
	# Copo tallado en el respaldo.
	for k in 6:
		var d := Vector2.from_angle(TAU * k / 6.0 + PI / 6.0)
		_d(Vector2(124, 116), Vector2(124, 116) + d * 20.0, 0.9, ICE[4])
		for s in [-1.0, 1.0]:
			_d(Vector2(124, 116) + d * 12.0, Vector2(124, 116) + d * 12.0 + d.rotated(0.9 * s) * 7.0, 0.7, ICE[4])
	for k in 7:
		if fposmod(u + k * 0.31, 1.0) < 0.4:
			_spark(Vector2(30 + 31 * k, 40 + 50 * _hash(k, 4)), 4, Color.WHITE, ICE[3])


# ------------------------------------------------------------------ matas
# Tres filas por zona: 0-2 bosque, 3-5 forjas, 6-8 cumbres.
func _draw_plant(kind: int, u: float) -> void:
	var foot := Vector2(20, 40)
	match kind:
		0, 1:
			# Helecho; el segundo, con hongos que brillan.
			for i in 7:
				var k := i / 6.0 * 2.0 - 1.0
				var tip := foot + Vector2(k * 16.0 + sin(TAU * u + k), -17.0 + 11.0 * absf(k))
				var mid := foot.lerp(tip, 0.55) + Vector2(0, -4)
				_d(foot, mid, 0.7, LEAF[1 + i % 3])
				_d(mid, tip, 0.5, LEAF[2 + i % 3])
				for j in 4:
					var q := mid.lerp(tip, j / 4.0)
					_d(q, q + Vector2(-2, 3), 0.5, LEAF[1 + (i + j) % 3])
					_d(q, q + Vector2(3, 2), 0.5, LEAF[2 + (i + j) % 3])
			if kind == 1:
				for q in [Vector2(-8, 0), Vector2(0, 1), Vector2(8, -1)]:
					var top: Vector2 = foot + q + Vector2(0, -9 - absf(q.x) * 0.4)
					_c(foot + q, top, 1.0, 0.8, BONE)
					_c(top + Vector2(-2, 0), top + Vector2(2, 0), 2.6, 2.6, GLOWSILK)
		2:
			for i in 6:
				var q := foot + Vector2(-12 + 5 * i, -1 - (i % 2) * 2)
				_c(q, q + Vector2(sin(TAU * u + i), -7 - 6 * _hash(i, 3)), 1.6, 0.8, SILK)
				_thread(q, q + Vector2(5, 0), -4.0, 3)
		3, 4:
			# Mata calcinada con brasas en las puntas.
			for i in 7:
				var k := i / 6.0 * 2.0 - 1.0
				var tip := foot + Vector2(k * 12.0, -9.0 - 9.0 * _hash(i, kind))
				_d(foot + Vector2(k * 5.0, 0), tip, 0.6, CHAR[1 + i % 2])
				if (i + kind) % 2 == 0:
					_d(tip, tip, 0.8, LAVA[2 + int(1.6 * (0.5 + 0.5 * sin(TAU * u + i)))])
		5:
			for q in [Vector2(-9, -3), Vector2(2, -5), Vector2(10, -2)]:
				_c(foot + q, foot + q + Vector2(1, -1), 4.0 - absf(q.x) * 0.1, 3.0, BASALT, 0.3)
			_d(foot + Vector2(-2, -4), foot + Vector2(5, -7), 0.7, LAVA[1 + int(1.9 * (0.5 + 0.5 * sin(TAU * u)))])
			_outline()
		6:
			# Hierba escarchada.
			for i in 9:
				var k := i / 8.0 * 2.0 - 1.0
				var tip := foot + Vector2(k * 13.0 + sin(TAU * u + k), -8.0 - 10.0 * _hash(i, 6))
				_d(foot + Vector2(k * 7.0, 0), tip, 0.5, ICE[1 + i % 3])
				_d(tip, tip, 0.6, SNOW[4])
		7:
			_paint(_cones([[foot + Vector2(-9, -2), foot + Vector2(9, -2), 5.0, 4.0], [foot + Vector2(-2, -5), foot + Vector2(1, -5), 6.0, 5.0]], 3.0, 1.0), SNOW, 6.0, 0.2)
		8:
			for q in [Vector2(-7, 0), Vector2(1, 0), Vector2(8, -1)]:
				var top: Vector2 = foot + q + Vector2(q.x * 0.3, -13 + absf(q.x) * 0.5)
				_shard(foot + q, top, 2.6, ICE)
			if u < 0.5:
				_spark(foot + Vector2(1, -15), 2, Color.WHITE, ICE[3])
