extends "res://tools/boss_painter.gd"

# Dibuja la Aldea de los Faroles, animada: casas, farolas de piedra, santuario
# con sus estandartes, puesto de faroles, arces, plantas y los estandartes
# rotos del Campo. Todo va a assets/world/.
# Ejecutar: godot --headless --path . --script res://tools/make_village.gd
# (con "-- shrine lantern" al final solo se rehacen esas hojas)

const DIR := "res://assets/world/"

const WOOD: Array[Color] = [Color8(34, 21, 27), Color8(54, 34, 35), Color8(80, 53, 46), Color8(112, 77, 60), Color8(148, 107, 78), Color8(182, 140, 100)]
const DARKWOOD: Array[Color] = [Color8(24, 17, 25), Color8(38, 27, 35), Color8(56, 40, 45), Color8(78, 57, 57), Color8(104, 79, 72)]
const STONE: Array[Color] = [Color8(36, 34, 47), Color8(56, 53, 67), Color8(82, 78, 90), Color8(112, 106, 114), Color8(146, 139, 140), Color8(184, 177, 170)]
const ROOF: Array[Color] = [Color8(20, 22, 36), Color8(31, 35, 53), Color8(45, 51, 72), Color8(62, 71, 94), Color8(85, 97, 121), Color8(118, 131, 152)]
const THATCH: Array[Color] = [Color8(42, 32, 34), Color8(64, 49, 43), Color8(90, 71, 53), Color8(120, 97, 66), Color8(152, 127, 84), Color8(186, 160, 108)]
const COPPER: Array[Color] = [Color8(16, 34, 52), Color8(24, 54, 76), Color8(34, 80, 102), Color8(52, 112, 130), Color8(86, 150, 158), Color8(140, 194, 190)]
const PLASTER: Array[Color] = [Color8(86, 68, 68), Color8(120, 97, 86), Color8(154, 128, 108), Color8(186, 160, 132), Color8(212, 188, 156)]
const MOSS: Array[Color] = [Color8(26, 36, 40), Color8(38, 52, 48), Color8(54, 72, 54), Color8(76, 96, 62)]
const PAPER: Array[Color] = [Color8(178, 88, 44), Color8(226, 138, 60), Color8(250, 186, 94), Color8(255, 222, 144), Color8(255, 244, 206)]
const REDPAPER: Array[Color] = [Color8(104, 20, 30), Color8(164, 36, 36), Color8(214, 66, 44), Color8(246, 118, 62), Color8(255, 190, 116)]
const GOLD: Array[Color] = [Color8(94, 54, 24), Color8(150, 94, 34), Color8(208, 148, 52), Color8(246, 204, 96), Color8(255, 238, 170)]
const INDIGO: Array[Color] = [Color8(20, 24, 50), Color8(30, 38, 74), Color8(44, 58, 104), Color8(66, 86, 138), Color8(98, 122, 170)]
const RED: Array[Color] = [Color8(62, 13, 25), Color8(98, 22, 33), Color8(140, 33, 40), Color8(182, 52, 50), Color8(216, 88, 70)]
const CREAM: Array[Color] = [Color8(88, 76, 78), Color8(128, 113, 106), Color8(170, 154, 138), Color8(206, 192, 170), Color8(234, 224, 202)]
const MAPLE: Array[Color] = [Color8(58, 17, 33), Color8(98, 26, 36), Color8(144, 40, 38), Color8(190, 66, 42), Color8(224, 106, 52), Color8(246, 160, 78)]
const SPIRIT: Array[Color] = [Color8(20, 46, 116), Color8(30, 88, 184), Color8(56, 146, 232), Color8(116, 206, 255), Color8(200, 242, 255), Color8(255, 255, 255)]
const GREEN: Array[Color] = [Color8(26, 38, 36), Color8(40, 58, 42), Color8(60, 82, 48), Color8(88, 110, 58), Color8(124, 144, 78)]
const STRAW: Array[Color] = [Color8(58, 44, 40), Color8(88, 70, 50), Color8(122, 100, 66), Color8(158, 134, 88), Color8(194, 170, 118)]

var _ok := true
var _only: PackedStringArray


func _initialize() -> void:
	outline = Color8(13, 10, 19)
	line = Color8(24, 17, 26)
	_only = OS.get_cmdline_user_args()
	_sheet("house_a", Vector2i(288, 248), 6, _draw_home)
	_sheet("house_b", Vector2i(288, 304), 6, _draw_teahouse)
	_sheet("house_c", Vector2i(288, 248), 6, _draw_workshop)
	_sheet("lantern", Vector2i(64, 108), 8, _draw_lantern)
	_sheet("shrine", Vector2i(176, 184), 16, _draw_shrine, 8)
	_sheet("tower_gate", Vector2i(272, 264), 8, _draw_gate)
	_sheet("banner_red", Vector2i(96, 144), 8, func(u: float) -> void: _draw_banner(u, 0))
	_sheet("banner_white", Vector2i(96, 144), 8, func(u: float) -> void: _draw_banner(u, 1))
	_sheet("banner_blue", Vector2i(96, 144), 8, func(u: float) -> void: _draw_banner(u, 2))
	_sheet("paper_lanterns", Vector2i(248, 128), 8, _draw_string)
	_sheet("stall", Vector2i(152, 144), 6, _draw_stall)
	_sheet("maple", Vector2i(232, 236), 6, _draw_maple)
	_sheet("well", Vector2i(96, 112), 1, _draw_well)
	_sheet("fence", Vector2i(104, 64), 1, _draw_fence)
	_sheet("smoke", Vector2i(48, 96), 8, _draw_smoke)
	_sheet("plants", Vector2i(40, 44), 24, _draw_plant, 4)
	quit(0 if _ok else 1)


# Cada fotograma recibe su fase, de 0 a 1 (con filas, sigue contando: 1.25...).
func _sheet(file: String, size: Vector2i, frames: int, draw: Callable, cols := 0) -> void:
	if not _only.is_empty() and not file in _only:
		return
	cell = size
	if cols == 0:
		cols = frames
	_ok = _write_sheet(DIR + file + ".png", range(frames).map(func(f: int) -> float: return f / float(cols)), cols, draw) and _ok


# ------------------------------------------------------------------- atajos
func _c(a: Vector2, b: Vector2, ra: float, rb: float, ramp: Array[Color], grain := 0.0) -> void:
	_paint(_cones([[a, b, ra, rb]], 0.0, 0.0), ramp, maxf(ra, rb), grain)


func _p(pts: Array, ramp: Array[Color], bevel: float, grain := 0.0) -> void:
	_paint(_poly(PackedVector2Array(pts)), ramp, bevel, grain)


func _d(a: Vector2, b: Vector2, r: float, color: Color) -> void:
	_dark(_cones([[a, b, r, r]], 0.0, 0.0), color)


func _box(x: float, y: float, w: float, h: float, ramp: Array[Color], bevel := 2.5, grain := 0.0) -> void:
	_p([Vector2(x, y), Vector2(x + w, y), Vector2(x + w, y + h), Vector2(x, y + h)], ramp, bevel, grain)


func _tone(ramp: Array[Color], t: float) -> Color:
	return ramp[clampi(int(t), 0, ramp.size() - 1)]


func _dot(x: int, y: int, c: Color) -> void:
	if _inside(Vector2i(x, y)):
		_put(Vector2i(x, y), c)


# Relleno pixel a pixel: tone(x, y) da el tono dentro de la rampa.
func _fill(x: int, y: int, w: int, h: int, ramp: Array[Color], tone: Callable) -> void:
	for j in h:
		for i in w:
			_dot(x + i, y + j, _tone(ramp, tone.call(i, j)))


# Oscurece lo ya pintado (sombra de aleros y salientes).
func _shade(x: int, y: int, w: int, h: int, strength: float) -> void:
	for j in h:
		for i in w:
			var q := Vector2i(x + i, y + j)
			if _inside(q) and _img.get_pixelv(q).a > 0.0:
				var k := strength * (1.0 - floorf(4.0 * j / h) / 4.0)
				_img.set_pixelv(q, _img.get_pixelv(q).lerp(Color8(20, 13, 28), k))


# Tablas con vetas: horizontales o verticales.
func _planks(x: int, y: int, w: int, h: int, step: int, across: bool, ramp: Array[Color]) -> void:
	_fill(x, y, w, h, ramp, func(i: int, j: int) -> float:
		var a := j if across else i
		var b := i if across else j
		var board := a / step
		var t := 1.7 + 1.2 * _hash(board + x, 5) + 1.3 * (_noise(b * 0.09 + board * 7, a * 0.9) - 0.5)
		if a % step == 0:
			t += 0.9
		elif a % step == step - 1:
			t = 0.0
		if (b + board * 23) % 47 == 3 and a % step == step / 2:
			t = 0.0  # clavo
		return t)


# ------------------------------------------------------------------- tejados
# Faldon con aleros curvados. thatch: paja en vez de tejas.
func _roof(cx: float, top: float, eave: float, half_top: float, half_low: float, lift: float, ramp: Array[Color], thatch := false) -> void:
	var rows := int((eave - top) / (11.0 if thatch else 7.0))
	for y in range(int(top - lift) - 1, int(eave) + 1):
		for x in range(int(cx - half_low), int(cx + half_low) + 1):
			var dx := x - cx
			var raise := lift * pow(absf(dx) / half_low, 3.4)
			var t := (y - top + raise) / (eave - top)
			if t < 0.0 or t > 1.0:
				continue
			var half := lerpf(half_top, half_low, 0.45 * t + 0.55 * t * t)
			if absf(dx) > half:
				continue
			var tone: float
			if thatch:
				var hang := t * rows + 0.35 * (_noise(x * 0.35, 3.0) - 0.5)
				tone = 1.6 + 2.0 * _noise(dx / half * 95.0, y * 0.09) + 1.2 * (0.5 - fposmod(hang, 1.0)) - 0.8 * dx / half
				if fposmod(hang, 1.0) > 0.88:
					tone -= 1.2
			else:
				var u := dx / half * 21.0
				var col := floori(u)
				var c := u - col
				var r := t * rows
				var f := fposmod(r, 1.0)
				tone = 2.1 + 1.3 * cos(TAU * (c - 0.34)) - 0.5 * dx / half + 0.9 * (_hash(col, floori(r)) - 0.5)
				if f > 0.84:
					tone -= 1.5
				elif f < 0.2 and c < 0.7:
					tone += 0.7
			var col_out := _tone(ramp, tone)
			if _noise(x * 0.05 + cx, y * 0.08 + top) + 0.7 * _noise(x * 0.45, y * 0.45) + 0.2 * t > 1.22:
				col_out = _tone(MOSS, tone - 0.4)
			_dot(x, y, col_out)
	# Canto del alero: paja cortada o remates redondos de teja.
	for x in range(int(cx - half_low), int(cx + half_low) + 1):
		var dx := x - cx
		var y0 := int(eave - lift * pow(absf(dx) / half_low, 3.4))
		if thatch:
			for j in 8:
				_dot(x, y0 + j, _tone(ramp, 3.4 - 0.45 * j + 1.6 * (_hash(x, 9) - 0.5)))
		else:
			var c := posmod(x, 6)
			for j in 5:
				var round := absf(c - 2.5) + absf(j - 2.0) < 3.1
				_dot(x, y0 + j, ramp[0] if not round else ramp[4 if c < 3 and j < 2 else (2 if j > 2 else 3)])


# Cumbrera con remates levantados.
func _ridge(cx: float, y: float, half: float, ramp: Array[Color]) -> void:
	_box(cx - half, y - 5, half * 2, 9, ramp, 4.0)
	for x in range(int(cx - half) + 3, int(cx + half) - 2, 7):
		_d(Vector2(x, y - 3), Vector2(x, y + 2), 0.5, ramp[1])
	for side: float in [-1.0, 1.0]:
		_c(Vector2(cx + half * side, y), Vector2(cx + (half + 7) * side, y - 8), 5.0, 2.2, ramp)
		_c(Vector2(cx + (half + 7) * side, y - 8), Vector2(cx + (half + 5) * side, y - 13), 2.0, 0.8, ramp)
		_c(Vector2(cx + half * side, y - 1), Vector2(cx + half * side, y), 2.4, 2.4, GOLD)


# ------------------------------------------------------------- piezas de casa
func _plaster(x: int, y: int, w: int, h: int) -> void:
	_fill(x, y, w, h, PLASTER, func(i: int, j: int) -> float:
		var t := 2.5 + 1.3 * (_noise((x + i) * 0.08, (y + j) * 0.1) - 0.5) + 0.5 * (_noise(i * 0.5, j * 0.5) - 0.5)
		if _noise((x + i) * 0.06 + 30.0, (y + j) * 0.07) > 0.8:
			t -= 1.0  # desconchones
		return t - 0.9 * smoothstep(0.6, 1.0, j / float(h)))


# Papel encendido con celosia. who: 0 nadie, 1 alguien pasa, 2 alguien sentado.
func _window(x: int, y: int, w: int, h: int, u: float, who := 0) -> void:
	_box(x - 3, y - 3, w + 6, h + 6, DARKWOOD, 2.5)
	var pulse := 0.25 * sin(TAU * u + x)
	_fill(x, y, w, h, PAPER, func(i: int, j: int) -> float:
		var v := Vector2((i - w * 0.5) / (w * 0.6), (j - h * 0.6) / (h * 0.75))
		return 4.5 + pulse - 2.6 * v.length() + 0.5 * (_noise(i * 0.4, j * 0.4) - 0.5))
	if who > 0:
		var at := Vector2(x + w * 0.5 + (sin(TAU * u) * w * 0.12 if who == 1 else 0.0), y + h)
		var tall := h * (0.62 if who == 1 else 0.44)
		var ink := Color8(136, 66, 44)
		for j in h:
			for i in w:
				var q := Vector2(x + i, y + j)
				var head := q.distance_to(at - Vector2(0, tall)) < 4.6 or q.distance_to(at - Vector2(-2, tall + 5)) < 2.4
				var down := q.y - at.y + tall - 5.0
				var body := down > 0.0 and absf(q.x - at.x) < minf(2.5 + 2.2 * down, 7.5) + 0.12 * down
				if head or body:
					_dot(x + i, y + j, ink)
	var step := 9
	for i in range(step, w - 2, step):
		for j in h:
			_dot(x + i, y + j, WOOD[1])
	for j in range(step, h - 2, step):
		for i in w:
			_dot(x + i, y + j, WOOD[1])
	_box(x - 5, y + h + 2, w + 10, 4, WOOD, 2.0)


# Puerta corredera con cortina que se mueve.
func _door(x: int, y: int, w: int, h: int, u: float, ramp: Array[Color], sign_: Callable) -> void:
	_window(x, y, w, h, u)
	_planks(x, y + h - 17, w, 17, 6, false, WOOD)
	for i in 3:
		var pw := w / 3.0
		_cloth(Vector2(x + pw * i + 0.5, y - 2), Vector2(pw - 1.5, 25), u + i * 0.13, 1.8, ramp, 0.0, sign_)
	_box(x - 5, y - 6, w + 10, 5, DARKWOOD, 2.2)


# Tela que ondea: se mancha pixel a pixel en el espacio del paño, asi el dibujo
# se mueve con ella. mark(tx, ty) da un color, o transparente para dejar la tela.
func _cloth(at: Vector2, size: Vector2, u: float, amp: float, ramp: Array[Color], tear: float, mark := Callable()) -> void:
	var nx := int(size.x * 2.0)
	var ny := int(size.y * 2.0)
	for iy in ny:
		var ty := iy / float(ny)
		for ix in nx:
			var tx := ix / float(nx)
			if tear > 0.0:
				var hem := 1.0 - tear * (0.75 * _noise(tx * 7.0 + at.x, 2.0) + 0.5 * _noise(tx * 19.0, 8.0))
				if ty > hem or (ty > 0.42 and _noise(tx * 5.0 + 3.0, ty * 9.0 + tear * 40.0) > 0.86):
					continue
			var wave := TAU * u - ty * 4.4 - tx * 2.4
			var q := at + Vector2(tx * size.x + sin(wave) * amp * ty, ty * size.y + cos(wave) * 0.35 * amp * tx)
			var tone := 2.1 + 1.25 * cos(wave + 0.7) * minf(1.0, ty * 2.5 + 0.25) + 0.7 * (_noise(tx * size.x * 0.4, ty * size.y * 0.12) - 0.5)
			if tx < 0.06 or tx > 0.94 or ty > 0.97:
				tone -= 1.0
			var c := _tone(ramp, tone)
			if mark.is_valid():
				var m: Color = mark.call(tx, ty)
				if m.a > 0.0:
					c = m.lerp(ramp[0], clampf(0.42 - 0.16 * tone, 0.0, 0.5))
			_dot(int(q.x), int(q.y), c)


func _no_mark(_tx: float, _ty: float) -> Color:
	return Color(0, 0, 0, 0)


# Farol de papel con costillas, colgado de su punto alto.
func _paper_lantern(at: Vector2, half: Vector2, u: float, ramp: Array[Color], swing := 1.6) -> void:
	var tip := at + Vector2(sin(TAU * u) * swing, 5.0)
	_d(at, tip, 0.4, DARKWOOD[1])
	var mid := tip + Vector2(sin(TAU * u) * swing * 0.6, half.y + 2)
	for y in range(-int(half.y), int(half.y) + 1):
		for x in range(-int(half.x), int(half.x) + 1):
			var v := Vector2(x, y) / (half + Vector2(0.4, 0.4))
			var bulge := pow(absf(v.x), 2.0) + pow(absf(v.y), 3.0)
			if bulge > 1.0:
				continue
			var tone := 4.7 - 3.2 * bulge - 0.5 * v.x + 0.2 * sin(TAU * u)
			if posmod(y + int(half.y), 3) == 2:
				tone -= 1.1
			_dot(int(mid.x) + x, int(mid.y) + y, _tone(ramp, tone))
	for side: float in [-1.0, 1.0]:
		_d(mid + Vector2(-half.x * 0.45, (half.y + 0.6) * side), mid + Vector2(half.x * 0.45, (half.y + 0.6) * side), 1.0, DARKWOOD[1])
	_d(mid + Vector2(0, half.y + 2), mid + Vector2(-sin(TAU * u) * swing * 0.6, half.y + 6), 0.5, RED[3])


func _foundation(x: int, y: int, w: int) -> void:
	for row in 2:
		var i := x - row * 5
		var k := 0
		while i < x + w:
			var sw := 13 + int(8.0 * _hash(k, row + w))
			var a := maxi(i, x)
			var b := mini(i + sw - 1, x + w)
			if b - a > 2:
				_box(a, y + row * 7, b - a, 7, STONE, 3.0, 0.16)
			i += sw
			k += 1


func _pot(x: float, y: float, kind: int) -> void:
	for i in 7:
		var a := -PI * (0.12 + 0.76 * i / 6.0)
		var tip := Vector2(x, y - 9) + Vector2.from_angle(a) * (9.0 + 3.0 * _hash(i, kind))
		_c(Vector2(x, y - 8), tip, 1.8, 1.3, GREEN)
		if (i + kind) % 2 == 0:
			_c(tip, tip, 2.0, 2.0, RED if kind % 2 else CREAM)
	_p([Vector2(x - 6, y - 9), Vector2(x + 6, y - 9), Vector2(x + 4, y), Vector2(x - 4, y)], [RED, INDIGO, STONE][kind % 3], 3.5)


func _barrel(x: float, y: float) -> void:
	_p([Vector2(x - 8, y - 20), Vector2(x + 8, y - 20), Vector2(x + 9, y - 10), Vector2(x + 8, y), Vector2(x - 8, y), Vector2(x - 9, y - 10)], WOOD, 8.0, 0.14)
	for k in [4, 15]:
		_d(Vector2(x - 8, y - k), Vector2(x + 8, y - k), 0.9, DARKWOOD[1])
		_d(Vector2(x - 7, y - k - 1), Vector2(x + 1, y - k - 1), 0.4, STRAW[3])
	_d(Vector2(x - 6, y - 20), Vector2(x + 6, y - 20), 0.9, WOOD[4])


# Pilares, alero en sombra y zocalo comunes a las casas.
func _frame_walls(x: int, y: int, w: int, h: int, posts: Array) -> void:
	_plaster(x, y, w, h)
	_planks(x, y + h - 21, w, 21, 7, false, WOOD)
	_box(x, y + h - 24, w, 4, DARKWOOD, 2.0)
	for px in posts:
		_box(px, y, 8, h, WOOD, 3.4, 0.14)


# --------------------------------------------------------------------- casas
# Casa de familia: caquis a secar, leña y macetas.
func _draw_home(u: float) -> void:
	_foundation(34, 230, 220)
	_frame_walls(38, 146, 212, 78, [38, 104, 168, 242])
	_window(54, 164, 41, 34, u, 2)
	_window(184, 164, 48, 34, u)
	_door(116, 156, 46, 66, u, INDIGO, func(tx: float, ty: float) -> Color:
		return CREAM[4] if absf(Vector2(tx - 0.5, (ty - 0.55) * 1.8).length() - 0.3) < 0.09 else Color(0, 0, 0, 0))
	_planks(30, 222, 228, 9, 5, true, WOOD)
	_shade(38, 140, 212, 26, 0.72)
	# Caquis colgados del alero.
	for i in 3:
		var x := 236.0 + 5.0 * i
		var sway := sin(TAU * u + i)
		_d(Vector2(x, 142), Vector2(x + sway, 176), 0.4, STRAW[1])
		for k in 4:
			_c(Vector2(x + sway * k / 4.0, 151 + 8 * k), Vector2(x + sway * k / 4.0, 152 + 8 * k), 2.6, 2.4, [MAPLE[2], MAPLE[3], MAPLE[4], MAPLE[5]] as Array[Color])
	_roof(144, 58, 140, 78, 138, 11, ROOF)
	# Hastial: triangulo de madera bajo la cumbrera.
	_p([Vector2(96, 82), Vector2(144, 36), Vector2(192, 82)], WOOD, 5.0, 0.1)
	_p([Vector2(108, 79), Vector2(144, 45), Vector2(180, 79)], DARKWOOD, 3.0)
	for k in 5:
		_d(Vector2(120 + 12 * k, 78), Vector2(120 + 12 * k, 78 - 22 + absf(k - 2) * 9), 0.9, WOOD[3])
	_c(Vector2(144, 58), Vector2(144, 58), 5.0, 5.0, GOLD)
	for side: float in [-1.0, 1.0]:
		for k in 13:
			var a := Vector2(144 + side * 4.6 * k, 32 + 4.1 * k)
			_c(a, a + Vector2(side * 4, 4), 4.2, 4.2, ROOF)
	_ridge(144, 32, 26, ROOF)
	_paper_lantern(Vector2(108, 146), Vector2(6, 8), u, PAPER)
	_paper_lantern(Vector2(172, 146), Vector2(6, 8), u + 0.3, PAPER)
	# Leña apilada y macetas.
	for row in 4:
		for i in 5 - row:
			var at := Vector2(46 + 9 * i + 4.5 * row, 238 - 8 * row)
			_c(at, at, 4.6, 4.6, WOOD)
			_d(at, at, 1.6, WOOD[4])
	_pot(196, 243, 0)
	_pot(213, 244, 1)
	_pot(230, 243, 2)
	_outline()


# Casa de te: dos plantas, faroles rojos y alguien que pasa tras el papel.
func _draw_teahouse(u: float) -> void:
	_foundation(34, 286, 220)
	_frame_walls(38, 206, 212, 74, [38, 100, 176, 242])
	_window(52, 222, 41, 32, u, 1)
	_window(191, 222, 44, 32, u + 0.4, 2)
	_door(112, 214, 60, 64, u, RED, func(tx: float, ty: float) -> Color:
		var v := Vector2(tx - 0.5, (ty - 0.55) * 1.6)
		return CREAM[4] if v.length() < 0.26 and not (absf(v.x) < 0.07) else Color(0, 0, 0, 0))
	_planks(30, 278, 228, 9, 5, true, WOOD)
	_shade(38, 200, 212, 26, 0.72)
	_roof(144, 162, 200, 98, 140, 11, ROOF)
	# Planta alta con balcon.
	_frame_walls(66, 104, 156, 62, [66, 118, 162, 214])
	_window(80, 116, 32, 26, u + 0.2)
	_window(130, 116, 28, 26, u + 0.5, 2)
	_window(176, 116, 32, 26, u + 0.7)
	_shade(66, 98, 156, 22, 0.7)
	for y in [147, 158]:
		_box(58, y, 172, 4, RED, 2.0)
	for i in 15:
		_box(60 + 12 * i, 149, 3, 14, RED, 1.6)
	_roof(144, 36, 98, 62, 108, 10, ROOF)
	_ridge(144, 32, 62, ROOF)
	for i in 5:
		_paper_lantern(Vector2(56 + 44 * i, 203 if i in [1, 2, 3] else 197), Vector2(7, 9), u + 0.17 * i, REDPAPER, 1.8)
	# Letrero vertical y toneles.
	_box(246, 212, 16, 50, DARKWOOD, 3.0, 0.1)
	_box(248, 215, 12, 44, CREAM, 2.0, 0.1)
	for k in 3:
		var y := 220.0 + 13 * k
		_d(Vector2(251, y), Vector2(257, y), 0.8, RED[1])
		_d(Vector2(254, y - 2), Vector2(254, y + 7), 0.8, RED[1])
		_d(Vector2(251, y + 7 - k), Vector2(257, y + 4 + k), 0.8, RED[1])
	_barrel(52, 299)
	_barrel(72, 300)
	_barrel(62, 281)
	_pot(228, 299, 1)
	_outline()


# Taller de faroles: techo de paja y faroles de todos los tamaños.
func _draw_workshop(u: float) -> void:
	_foundation(34, 230, 220)
	_frame_walls(38, 150, 212, 74, [38, 112, 180, 242])
	_window(56, 166, 46, 32, u, 1)
	_door(124, 158, 50, 64, u, GREEN, func(tx: float, ty: float) -> Color:
		return PAPER[3] if Vector2((tx - 0.5) * 1.5, (ty - 0.55) * 1.5).length() < 0.3 else Color(0, 0, 0, 0))
	_window(192, 166, 44, 32, u + 0.5)
	_planks(30, 222, 228, 9, 5, true, WOOD)
	_shade(38, 144, 212, 30, 0.75)
	_roof(144, 44, 142, 60, 138, 6, THATCH, true)
	# Cumbrera de bambu atada.
	_c(Vector2(82, 42), Vector2(206, 42), 7.0, 7.0, THATCH, 0.2)
	for i in 6:
		var x := 90.0 + 21.6 * i
		_c(Vector2(x - 7, 53), Vector2(x + 7, 31), 2.2, 2.0, WOOD)
		_c(Vector2(x + 7, 53), Vector2(x - 7, 31), 2.2, 2.0, WOOD)
	for i in 7:
		var size: Vector2 = [Vector2(6, 8), Vector2(8, 7), Vector2(5, 11), Vector2(9, 10)][i % 4]
		_paper_lantern(Vector2(46 + 33 * i, 149), size, u + 0.21 * i, [PAPER, REDPAPER, PAPER][i % 3])
	# Cañas de bambu y faroles a medio hacer en el suelo.
	for i in 5:
		_c(Vector2(236 + 4 * i, 243), Vector2(246 + 3.4 * i, 176 + 5 * i), 1.9, 1.7, STRAW, 0.1)
	for i in 2:
		_paper_lantern(Vector2(52 + 24 * i, 219), Vector2(9 - 2 * i, 9), 0.0, PAPER if i else REDPAPER, 0.0)
	_pot(100, 243, 1)
	_outline()


# ------------------------------------------------------------------- farolas
# Farol de piedra: base, fuste con anillo, caja de luz y sombrero curvado.
func _draw_lantern(u: float) -> void:
	_box(12, 96, 40, 9, STONE, 3.5, 0.2)
	_box(17, 88, 30, 9, STONE, 3.5, 0.2)
	_p([Vector2(25, 90), Vector2(27, 62), Vector2(37, 62), Vector2(39, 90)], STONE, 5.5, 0.16)
	_c(Vector2(26, 76), Vector2(38, 76), 2.2, 2.2, STONE)
	_p([Vector2(14, 56), Vector2(50, 56), Vector2(43, 66), Vector2(21, 66)], STONE, 4.0, 0.14)
	for i in 4:
		_d(Vector2(20 + 8 * i, 59), Vector2(22 + 7 * i, 63), 0.6, STONE[1])
	# Caja de luz con la llama detras de la celosia.
	_fill(19, 36, 26, 20, PAPER, func(i: int, j: int) -> float:
		var v := Vector2((i - 12.5) / 15.0, (j - 12.0) / 13.0)
		return 4.4 - 3.0 * v.length() + 0.3 * sin(TAU * u))
	var tip := Vector2(32 + 1.6 * sin(TAU * u), 38 + 1.4 * cos(TAU * u * 2.0))
	_dark(_cones([[Vector2(32, 52), tip, 4.4, 0.6]], 0.0, 0.0), PAPER[3])
	_dark(_cones([[Vector2(32, 52), tip.lerp(Vector2(32, 52), 0.35), 2.6, 0.6]], 0.0, 0.0), Color8(255, 252, 236))
	for x in [18, 27, 36, 45]:
		_box(x - 1, 35, 3, 22, STONE, 1.6)
	_box(17, 45, 30, 2, STONE, 1.2)
	_p([Vector2(1, 34), Vector2(5, 28), Vector2(17, 23), Vector2(25, 13), Vector2(39, 13), Vector2(47, 23), Vector2(59, 28), Vector2(63, 34), Vector2(54, 37), Vector2(10, 37)], STONE, 7.0, 0.16)
	_d(Vector2(12, 36), Vector2(52, 36), 0.7, PAPER[1])  # luz bajo el ala
	_c(Vector2(27, 13), Vector2(37, 13), 2.4, 2.4, STONE)
	_c(Vector2(32, 9), Vector2(32, 3), 4.0, 0.8, STONE)
	# Musgo sobre el ala y al pie.
	for y in range(12, 104):
		for x in range(2, 62):
			if _solid[y * cell.x + x] == 1 and (y < 32 or y > 86) and _noise(x * 0.1 + 4.0, y * 0.14) + 0.7 * _noise(x * 0.5, y * 0.5) > 1.05:
				_dot(x, y, _tone(MOSS, 3.2 - x / 26.0))
	_outline()


# Cuerda con faroles de papel entre dos postes.
func _draw_string(u: float) -> void:
	for x in [16.0, 232.0]:
		_c(Vector2(x, 122), Vector2(x, 14), 3.4, 2.8, WOOD, 0.12)
		_c(Vector2(x - 8, 17), Vector2(x + 8, 17), 2.0, 2.0, WOOD)
		_box(x - 7, 118, 14, 7, STONE, 3.0, 0.1)
		_c(Vector2(x, 11), Vector2(x, 8), 2.6, 1.4, GOLD)
	var at := func(t: float) -> Vector2: return Vector2(lerpf(16, 232, t), 18 + 88.0 * t * (1.0 - t) + sin(TAU * u) * 1.2 * sin(PI * t))
	for i in 24:
		_d(at.call(i / 24.0), at.call((i + 1) / 24.0), 0.8, STRAW[1])
	for i in 6:
		_paper_lantern(at.call((i + 0.7) / 6.4), Vector2(8, 10) if i % 2 else Vector2(10, 8), u + 0.16 * i, REDPAPER if i % 3 == 1 else PAPER, 2.0)
	_outline()


# ----------------------------------------------------------------- santuario
# Fila 0 dormido, fila 1 encendido (donde se guardo por ultima vez).
func _draw_shrine(u: float) -> void:
	var lit := u >= 1.0
	u = fposmod(u, 1.0)
	var cloth: Array[Color] = INDIGO if lit else STONE
	for side: float in [-1.0, 1.0]:
		var x := 88.0 + 70.0 * side
		_c(Vector2(x, 176), Vector2(x, 12), 2.4, 1.9, RED, 0.08)
		_box(x - 8, 172, 16, 8, STONE, 3.0, 0.14)
		_c(Vector2(x, 10), Vector2(x, 5), 3.2, 1.0, GOLD)
		var from := x - 9.0
		_c(Vector2(from - 2, 19), Vector2(from + 20, 19), 1.5, 1.5, WOOD)
		_cloth(Vector2(from, 20), Vector2(18, 92), u + (0.0 if side < 0.0 else 0.35), 4.6, cloth, 0.0, func(tx: float, ty: float) -> Color:
			var trim := tx < 0.13 or tx > 0.87 or ty < 0.03 or ty > 0.95
			if trim:
				return GOLD[2] if lit else STONE[4]
			# Llama del juramento, tres veces.
			var v := Vector2((tx - 0.5) * 18.0, fposmod(ty * 92.0 - 10.0, 27.0) - 14.0)
			var fat := 4.6 * sqrt(maxf(0.0, (v.y + 10.0) / 14.0))
			if ty > 0.1 and ty < 0.94 and v.y > -10.0 and v.y < 6.0 and absf(v.x + 0.8 * sin(v.y * 0.6)) < (fat if v.y < 2.0 else fat * (6.0 - v.y) / 4.0):
				return (SPIRIT[4] if absf(v.x) < fat * 0.45 else SPIRIT[2]) if lit else STONE[1]
			return Color(0, 0, 0, 0))
	# Tres escalones de piedra.
	_box(28, 168, 120, 12, STONE, 4.0, 0.18)
	_box(38, 156, 100, 13, STONE, 4.0, 0.18)
	_box(66, 160, 44, 18, STONE, 3.0, 0.14)
	_box(66, 168, 44, 11, STONE, 3.0, 0.14)
	# Capilla abierta.
	_box(46, 84, 84, 74, DARKWOOD, 4.0, 0.08)
	_fill(56, 92, 64, 62, [Color8(10, 10, 24), Color8(16, 20, 44), SPIRIT[0], Color8(26, 68, 150), SPIRIT[1], SPIRIT[2]] as Array[Color], func(i: int, j: int) -> float:
		var v := Vector2((i - 31.5) / 34.0, (j - 24.0) / 36.0)
		return (5.0 if lit else 1.8) - 4.4 * v.length() + 0.35 * sin(TAU * u) + 0.7 * (_noise(i * 0.2, j * 0.16 - u * 0.0) - 0.5))
	for x in [48, 122]:
		_box(x, 82, 8, 74, RED, 3.4, 0.08)
		for y in [86, 148]:
			_box(x - 1, y, 10, 5, GOLD, 2.0)
	_draw_jizo(Vector2(88, 152), lit, u)
	# Tejado de cobre con la cuerda sagrada.
	_shade(46, 80, 84, 18, 0.6)
	_roof(88, 38, 78, 30, 68, 12, COPPER)
	_ridge(88, 35, 30, COPPER)
	_p([Vector2(66, 82), Vector2(88, 60), Vector2(110, 82), Vector2(104, 86), Vector2(88, 70), Vector2(72, 86)], COPPER, 4.0)
	_c(Vector2(88, 76), Vector2(88, 77), 4.2, 4.2, GOLD)
	for i in 16:
		var a := Vector2(50 + 4.8 * i, 92 + 7.0 * sin(PI * i / 16.0))
		_c(a, a + Vector2(4, 1), 2.8, 2.8, STRAW)
		_d(a + Vector2(0, 2), a + Vector2(3, -2), 0.5, STRAW[1])
	for i in 4:
		var at := Vector2(60 + 18.6 * i, 97 + 4.0 * sin(PI * (i + 0.6) / 4.2))
		var sway := sin(TAU * u + i * 1.3)
		for k in 3:
			_p([at + Vector2(-2 + (k % 2) * 3 + sway * k * 0.5, 5 * k), at + Vector2(2 + (k % 2) * 3 + sway * k * 0.5, 5 * k), at + Vector2(3 + (k % 2) * 3 + sway * k * 0.5, 5 * k + 6), at + Vector2(-1 + (k % 2) * 3 + sway * k * 0.5, 5 * k + 6)], [CREAM[2], CREAM[3], CREAM[4], Color.WHITE] as Array[Color], 1.5)
	_outline()
	# Velas y chispas, sin contorno.
	for i in 6:
		var at := Vector2([42, 49, 57, 119, 127, 134][i], [156, 157, 156, 156, 157, 156][i])
		var tall: float = [7, 10, 5, 6, 10, 7][i]
		_dark(_cones([[at, at - Vector2(0, tall), 2.0, 1.8]], 0.0, 0.0), CREAM[3])
		_dark(_cones([[at + Vector2(1.4, 0), at + Vector2(1.4, -tall)  , 0.6, 0.6]], 0.0, 0.0), CREAM[1])
		if lit:
			var flame := at - Vector2(0, tall + 3)
			var up := flame + Vector2(sin(TAU * u + i * 1.7), -6.0 - 1.6 * cos(TAU * u + i))
			_dark(_cones([[flame, up, 2.4, 0.4]], 0.0, 0.0), SPIRIT[2])
			_dark(_cones([[flame, flame.lerp(up, 0.6), 1.3, 0.4]], 0.0, 0.0), SPIRIT[4])
	if lit:
		for i in 9:
			var rise := fposmod(u + _hash(i, 3), 1.0)
			var q := Vector2(40 + 96 * _hash(i, 4) + 4.0 * sin(TAU * (rise + _hash(i, 5))), 150 - 120 * rise)
			if rise < 0.9:
				_spark(q, 1 if i % 3 else 2, SPIRIT[4], SPIRIT[2])


# Guardian de piedra con babero rojo; encendido, le arde el halo.
func _draw_jizo(foot: Vector2, lit: bool, u: float) -> void:
	if lit:
		for i in 14:
			var a := PI + PI * i / 13.0
			var from := foot + Vector2(0, -32) + Vector2.from_angle(a) * 13.0
			var tip := from + Vector2.from_angle(a) * (7.0 + 4.0 * sin(TAU * u + i * 2.3)) + Vector2(0, -4)
			_dark(_cones([[from, tip, 4.4, 0.6]], 0.0, 0.0), SPIRIT[3 if i % 2 else 2])
		_dark(_cones([[foot + Vector2(0, -32), foot + Vector2(0, -31), 14.0, 14.0]], 0.0, 0.0), SPIRIT[4])
	_p([foot + Vector2(-17, 2), foot + Vector2(-13, -6), foot + Vector2(13, -6), foot + Vector2(17, 2)], STONE, 4.0, 0.1)
	_p([foot + Vector2(-13, -5), foot + Vector2(-11, -18), foot + Vector2(-7, -24), foot + Vector2(7, -24), foot + Vector2(11, -18), foot + Vector2(13, -5)], STONE, 8.0, 0.14)
	_c(foot + Vector2(0, -33), foot + Vector2(0, -31), 9.4, 9.0, STONE, 0.06)
	_p([foot + Vector2(-8, -24), foot + Vector2(8, -24), foot + Vector2(11, -14), foot + Vector2(0, -8), foot + Vector2(-11, -14)], RED, 4.0)
	_d(foot + Vector2(-8, -14), foot + Vector2(8, -14), 0.4, RED[4])
	for x: float in [-4.0, 4.0]:
		_d(foot + Vector2(x - 1.6, -31), foot + Vector2(x + 1.6, -31), 0.7, SPIRIT[2] if lit else STONE[0])
	_d(foot + Vector2(-1.4, -26.4), foot + Vector2(1.4, -26.4), 0.5, STONE[0])
	_c(foot + Vector2(-3, -10), foot + Vector2(3, -10), 2.6, 2.6, STONE)


# Portal de la torre: sillares, torii y un remolino violeta que no para.
func _draw_gate(u: float) -> void:
	_fill(30, 74, 212, 184, STONE, func(i: int, j: int) -> float:
		var row := j / 15
		var x := i + (row % 2) * 13
		var col := x / 26
		var a := x % 26
		var b := j % 15
		if a == 0 or b == 0:
			return 0.0
		var t := 1.5 + 1.1 * _hash(col, row + 3) + 0.9 * (_noise(i * 0.22, j * 0.22) - 0.5) - 0.9 * absf(i - 106) / 106.0
		if a == 1 or b == 1:
			t += 0.9
		elif a == 25 or b == 14:
			t -= 0.8
		if absf(_noise(i * 0.05 + 7.0, j * 0.04) - 0.5) < 0.012:
			t = 0.0  # grietas
		return t)
	for y in range(74, 258):
		for x in range(30, 242):
			if _noise(x * 0.06 + 2.0, y * 0.08) + 0.7 * _noise(x * 0.5, y * 0.5) + 0.3 * (y - 74) / 184.0 > 1.24:
				_dot(x, y, _tone(MOSS, 2.6 - (x % 7) * 0.2))
	# Arco: dovelas y remolino.
	var mid := Vector2(136, 176)
	var night: Array[Color] = [Color8(10, 6, 22), Color8(22, 11, 44), Color8(42, 20, 82), Color8(76, 38, 136), Color8(126, 72, 200), Color8(188, 136, 246), Color8(236, 214, 255)]
	for y in range(100, 256):
		for x in range(76, 197):
			var v := Vector2(x, y) - mid
			var edge := absf(v.x) if v.y > 0.0 else v.length()
			if edge > 58.0:
				continue
			if edge > 46.0:
				var joint := fposmod(v.y if v.y > 0.0 else v.angle() * 50.0, 17.0)
				_dot(x, y, STONE[0] if joint < 1.2 or edge > 57.0 else _tone(STONE, 3.6 - 0.02 * (v.x + v.y) - 0.12 * absf(edge - 51.0)))
				continue
			var w := v * Vector2(1.0, 0.72) - Vector2(0, 8)
			var r := w.length()
			# Dos brazos que giran media vuelta por ciclo.
			var arm := 0.5 + 0.5 * cos(2.0 * (w.angle() + r * 0.11) - TAU * u)
			var tone := 1.0 + 3.4 * arm * arm * (1.0 - r / 88.0) + 2.4 * maxf(0.0, 1.0 - r / 17.0) + 0.9 * (_noise(x * 0.25, y * 0.25) - 0.5)
			_dot(x, y, _tone(night, tone))
	# Torii rojo por delante.
	for side: float in [-1.0, 1.0]:
		var x := 136.0 + 74.0 * side
		_p([Vector2(x - 9, 74), Vector2(x + 9, 74), Vector2(x + 11, 252), Vector2(x - 11, 252)], RED, 8.0, 0.1)
		_box(x - 14, 238, 28, 20, STONE, 5.0, 0.18)
		for y in [92, 226]:
			_box(x - 11, y, 22, 6, GOLD, 2.4)
	_box(36, 92, 200, 12, RED, 4.0, 0.06)
	_p([Vector2(6, 48), Vector2(60, 58), Vector2(212, 58), Vector2(266, 48), Vector2(256, 74), Vector2(16, 74)], RED, 7.0, 0.06)
	for y in range(30, 64):
		for x in range(2, 271):
			var bend := 16.0 * pow(absf(x - 136) / 134.0, 2.6)
			var t := (y - 42 + bend) / 15.0
			if t >= 0.0 and t <= 1.0:
				_dot(x, y, _tone(ROOF, 4.6 - 3.4 * t - (1.4 if x % 7 == 0 else 0.0)))
	# Placa, cuerda y papeles.
	_box(122, 66, 28, 36, DARKWOOD, 3.0)
	_box(125, 69, 22, 30, GOLD, 3.0)
	for stroke in [[129, 76, 143, 76], [136, 72, 136, 95], [130, 86, 142, 86], [130, 95, 142, 95]]:
		_d(Vector2(stroke[0], stroke[1]), Vector2(stroke[2], stroke[3]), 0.9, DARKWOOD[0])
	for i in 24:
		var a := Vector2(66 + 5.9 * i, 106 + 10.0 * sin(PI * i / 24.0))
		_c(a, a + Vector2(5, 1), 3.4, 3.4, STRAW)
		_d(a + Vector2(0, 2), a + Vector2(3, -3), 0.5, STRAW[1])
	for i in 5:
		var at := Vector2(80 + 27.0 * i, 112 + 9.0 * sin(PI * (i + 0.5) / 5.0))
		var sway := 1.4 * sin(TAU * u + i)
		for k in 3:
			_box(roundf(at.x - 3 + (k % 2) * 4 + sway * k * 0.5), at.y + 6 * k, 6, 7, [CREAM[2], CREAM[3], CREAM[4], Color.WHITE] as Array[Color], 1.6)
	_outline()


# --------------------------------------------------------------- estandartes
# Bandera rota de los clanes: el paño ondea, el asta no.
func _draw_banner(u: float, kind: int) -> void:
	var ramp: Array[Color] = [RED, CREAM, INDIGO][kind]
	var ink: Color = [CREAM[4], RED[2], CREAM[4]][kind]
	var trim: Color = [GOLD[2], INDIGO[2], GOLD[2]][kind]
	_c(Vector2(24, 140), Vector2(22, 8), 2.6, 2.0, WOOD, 0.14)
	for y in [38, 72, 106]:
		_d(Vector2(21, y), Vector2(26, y + 1), 0.9, STRAW[3])
	_c(Vector2(18, 15), Vector2(72, 13), 1.8, 1.5, WOOD, 0.1)
	_c(Vector2(22, 7), Vector2(22, 1), 2.8, 0.5, GOLD)
	_cloth(Vector2(26, 17), Vector2(44, 100), u, 6.5, ramp, 0.3, func(tx: float, ty: float) -> Color:
		if tx > 0.06 and tx < 0.13 or tx > 0.87 and tx < 0.94 or ty > 0.03 and ty < 0.055:
			return trim
		var v := Vector2((tx - 0.5) * 44.0, ty * 100.0 - 34.0)
		var r := v.length()
		if absf(r - 14.0) < 1.9:
			return ink
		match kind:
			0:
				if r < 12.0 and absf(absf(v.x) * 1.1 - v.y - 3.0) < 2.3 or r < 12.0 and absf(absf(v.x) * 1.1 - v.y + 5.0) < 1.6:
					return ink
			1:
				if absf(v.x) < 7.5 and absf(fposmod(v.y + 2.5, 6.0) - 2.5) < 1.4 and absf(v.y) < 8.5:
					return ink
			2:
				if r < 5.6 or (r < 11.0 and absf(fposmod(v.angle(), TAU / 6.0) - TAU / 12.0) < 0.16):
					return ink
		# Trazos de pincel bajo el emblema.
		if ty > 0.53 and ty < 0.74 and absf(v.x) < 8.0 and (absf(v.x) < 1.5 or absf(fposmod(v.y, 7.0) - 3.0) < 1.1):
			return ink.lerp(ramp[2], 0.35)
		return Color(0, 0, 0, 0))
	for i in 4:
		_c(Vector2(30 + 12 * i, 14), Vector2(30 + 12 * i, 18), 1.6, 1.4, STRAW)
	_d(Vector2(72, 14), Vector2(72 + 2.0 * sin(TAU * u), 26), 0.6, RED[3])
	_c(Vector2(72 + 2.0 * sin(TAU * u), 27), Vector2(72 + 3.0 * sin(TAU * u - 0.6), 33), 1.6, 2.2, RED)
	_outline()


# -------------------------------------------------------------------- puesto
func _draw_stall(u: float) -> void:
	for x in [16, 128]:
		_box(x, 40, 7, 98, WOOD, 3.0, 0.14)
	_fill(23, 58, 105, 46, DARKWOOD, func(i: int, j: int) -> float: return 0.6 + 1.2 * _noise(i * 0.1, j * 0.3) + 0.012 * j)
	# Estante con faroles y mostrador.
	_box(22, 80, 107, 4, WOOD, 2.0)
	for i in 5:
		var at := Vector2(33 + 21 * i, 64)
		_paper_lantern(at - Vector2(0, 5), Vector2(6, 6 - i % 2), u * 0.0, PAPER if i % 2 else REDPAPER, 0.0)
	_box(8, 100, 136, 8, WOOD, 3.0, 0.1)
	_planks(12, 107, 128, 32, 8, false, WOOD)
	_cloth(Vector2(40, 106), Vector2(72, 22), u, 1.2, INDIGO, 0.0, func(tx: float, ty: float) -> Color:
		var v := Vector2(fposmod(tx * 6.0, 1.0) - 0.5, (ty - 0.5) * 1.6)
		return CREAM[3] if absf(v.length() - 0.34) < 0.08 else Color(0, 0, 0, 0))
	for i in 4:  # rollos de papel y tintero
		_c(Vector2(24 + 5 * i, 97 - (i % 2) * 3), Vector2(36 + 5 * i, 98 - (i % 2) * 3), 2.4, 2.4, CREAM)
	_c(Vector2(118, 97), Vector2(118, 93), 4.4, 4.0, INDIGO)
	_c(Vector2(120, 92), Vector2(127, 80), 0.9, 0.7, STRAW)
	# Toldo a rayas.
	for y in 34:
		var t := y / 33.0
		for x in range(int(18 - 14 * t), int(134 + 14 * t)):
			var k := (x - 76.0) / (58.0 + 14.0 * t)
			var stripe := floori((k + 1.0) * 5.5)
			var drop := 3.0 * absf(sin(PI * (k + 1.0) * 5.5)) * t
			var tone := 3.3 - 1.4 * t + 0.6 * sin(TAU * u + k * 5.0) * t - 0.6 * k
			for j in 2:  # sin huecos donde la tela cae
				_dot(x, 18 + y + int(drop) - j, _tone(RED if stripe % 2 else CREAM, tone))
	for i in 11:
		var x := 11.0 + 13.0 * i
		_p([Vector2(x - 6.5, 51), Vector2(x + 6.5, 51), Vector2(x + 5 + sin(TAU * u + i), 60), Vector2(x + sin(TAU * u + i), 63), Vector2(x - 5 + sin(TAU * u + i), 60)], CREAM if i % 2 else RED, 3.0)
	_c(Vector2(16, 18), Vector2(136, 18), 3.0, 3.0, WOOD, 0.1)
	_paper_lantern(Vector2(24, 60), Vector2(8, 11), u, REDPAPER, 1.8)
	_paper_lantern(Vector2(128, 60), Vector2(8, 11), u + 0.4, REDPAPER, 1.8)
	_outline()


# --------------------------------------------------------------- vegetacion
func _draw_maple(u: float) -> void:
	_paint(_cones([
		[Vector2(116, 228), Vector2(110, 176), 13.0, 9.0], [Vector2(110, 176), Vector2(126, 132), 9.0, 7.0], [Vector2(126, 132), Vector2(120, 80), 7.0, 3.0],
		[Vector2(112, 170), Vector2(72, 122), 6.5, 4.0], [Vector2(72, 122), Vector2(46, 104), 4.0, 2.0], [Vector2(124, 140), Vector2(166, 104), 5.5, 3.0],
		[Vector2(166, 104), Vector2(194, 98), 3.0, 1.5], [Vector2(114, 222), Vector2(88, 231), 8.0, 2.0], [Vector2(118, 222), Vector2(146, 231), 8.0, 2.0], [Vector2(116, 226), Vector2(120, 232), 8.0, 3.0],
	], 5.0, 0.6), DARKWOOD, 9.0, 0.26)
	# Copa: nubes de hojas, de atras adelante.
	var clouds := [
		[116, 52, 50, 36], [66, 78, 42, 30], [170, 76, 44, 30], [92, 40, 34, 24], [146, 38, 36, 24], [40, 104, 30, 20], [198, 102, 28, 20], [118, 86, 48, 28],
		[78, 106, 34, 20], [160, 106, 36, 20], [118, 24, 28, 18], [54, 64, 26, 18], [184, 60, 26, 18], [116, 116, 30, 14],
	]
	for n in clouds.size():
		var c: Array = clouds[n]
		var half := Vector2(c[2], c[3])
		var mid := Vector2(c[0], c[1] + 6) + Vector2(sin(TAU * u + n * 1.9) * 1.7, cos(TAU * u + n) * 0.8).round()
		for y in range(-int(half.y) - 3, int(half.y) + 4):
			for x in range(-int(half.x) - 3, int(half.x) + 4):
				var v := Vector2(x, y) / half
				var leaf := _noise((x + n * 31) * 0.42, (y + n * 17) * 0.5)
				var d := v.length() + 0.42 * (leaf - 0.5)
				if d > 1.0:
					continue
				var clump := _noise((x + n * 13) * 0.13, (y + n * 7) * 0.17)
				var tone := 2.3 - 1.5 * v.y - 0.8 * v.x + 2.1 * (leaf - 0.5) + 2.0 * (clump - 0.5)
				if d > 0.86 and v.y > 0.1:
					tone -= 1.1
				_dot(int(mid.x) + x, int(mid.y) + y, _tone(MAPLE, tone))
	_outline()


# Filas: hierba, hierba con flores, hierba seca, plumero, lirio rojo, hortensia.
func _draw_plant(u: float) -> void:
	var kind := int(u)
	u = fposmod(u, 1.0)
	var foot := Vector2(20, 41)
	var ramp: Array[Color] = [GREEN, GREEN, STRAW, STRAW, GREEN, GREEN][kind]
	var stems: int = [11, 9, 11, 9, 5, 0][kind]
	for i in stems:
		var k := (i + 0.5) / stems * 2.0 - 1.0
		var tall: float = [15.0, 15.0, 17.0, 20.0, 24.0, 0.0][kind] * (0.65 + 0.5 * _hash(i, kind)) * (1.0 - 0.3 * absf(k))
		var sway := sin(TAU * u + k * 1.4) * tall * 0.09
		var a := foot + Vector2(k * 7.0, -absf(k))
		var b := a + Vector2(k * 4.0 + sway * 0.4, -tall * 0.6)
		var tip := a + Vector2(k * 9.0 + sway, -tall)
		var shade: Color = ramp[1 + (i * 2) % 3]
		_d(a, b, 0.8 if kind < 3 else 0.5, shade)
		_d(b, tip, 0.4, ramp[mini(4, 2 + (i * 2) % 3)])
		if kind == 1 and i % 3 == 1:
			_d(tip - Vector2(1, 0), tip + Vector2(1, 0), 0.6, CREAM[4])
			_d(tip - Vector2(0, 1), tip + Vector2(0, 1), 0.6, CREAM[4])
			_d(tip, tip, 0.4, GOLD[2])
		elif kind == 3 and i % 2 == 0:
			_c(tip, tip + Vector2(3.0 + sway, -9), 2.4, 0.8, [STRAW[1], STRAW[2], STRAW[3], CREAM[2]] as Array[Color], 0.3)
		elif kind == 4:
			# Lirio de los muertos: petalos vueltos y estambres largos.
			for p in 9:
				var out := Vector2.from_angle(PI + PI * p / 8.0)
				_d(tip, tip + out * 4.6 + Vector2(0, -1), 0.7, RED[2 + p % 3])
				_d(tip, tip + out * 7.6 + Vector2(0, -3), 0.2, RED[4])
	if kind == 5:
		_paint(_cones([[foot + Vector2(-7, -8), foot + Vector2(7, -8), 9.0, 9.0], [foot + Vector2(0, -14), foot + Vector2(1, -14), 9.0, 9.0]], 3.0, 1.4), GREEN, 9.0, 0.5)
		for i in 6:
			var at: Vector2 = foot + [Vector2(-10, -11), Vector2(-3, -20), Vector2(7, -18), Vector2(11, -8), Vector2(1, -10), Vector2(-6, -5)][i] + Vector2(roundf(0.7 * sin(TAU * u + i)), 0)
			_c(at, at, 4.2, 4.2, [INDIGO[2], INDIGO[3], INDIGO[4], Color8(150, 164, 206), Color8(204, 206, 230)] as Array[Color], 0.5)
	if kind in [0, 1, 2]:
		return
	_outline()


func _draw_fence(_u: float) -> void:
	for i in 13:
		var x := 4.0 + 8.0 * i
		var top := 14.0 + 5.0 * _hash(i, 6)
		_c(Vector2(x, 60), Vector2(x, top), 3.2, 3.0, STRAW, 0.12)
		_d(Vector2(x - 2, 34 + i % 3 * 7), Vector2(x + 2, 34 + i % 3 * 7), 0.5, STRAW[0])
		_d(Vector2(x, top - 2), Vector2(x + 1, top - 2), 0.8, STRAW[0])
	for y in [25, 48]:
		_c(Vector2(0, y), Vector2(104, y), 2.4, 2.4, WOOD, 0.1)
		for i in 6:
			_d(Vector2(8 + 16 * i, y - 3), Vector2(12 + 16 * i, y + 3), 0.8, CREAM[2])
	_outline()


func _draw_well(_u: float) -> void:
	for x in [14, 74]:
		_box(x, 28, 7, 58, WOOD, 3.2, 0.14)
	for y in range(-11, 12):
		for x in range(-34, 35):
			if Vector2(x / 34.0, y / 11.0).length() < 1.0:
				_dot(48 + x, 76 + y, Color8(10, 11, 24) if y < 2 else (Color8(84, 118, 150) if _noise(x * 0.12, y) > 0.72 else Color8(26, 42, 68)))
	for row in 2:
		for i in 9:
			var a := PI * (i + 0.5 * row) / 8.0
			if a > PI:
				continue
			var at := Vector2(48 + cos(a) * 36, 80 + sin(a) * 11 + 11 * row)
			_c(at + Vector2(-2.5, 0), at + Vector2(2.5, 0), 5.8, 5.8, STONE, 0.18)
	for y in range(70, 108):
		for x in range(6, 90):
			if _solid[y * cell.x + x] == 1 and y > 84 and _noise(x * 0.1 + 8.0, y * 0.16) + 0.7 * _noise(x * 0.5, y * 0.5) > 0.98:
				_dot(x, y, _tone(MOSS, 3.4 - (y - 84) * 0.09))
	_c(Vector2(18, 44), Vector2(78, 44), 3.0, 3.0, WOOD, 0.12)
	for i in 5:
		_c(Vector2(42 + 3 * i, 41), Vector2(43 + 3 * i, 47), 1.6, 1.6, STRAW)
	_d(Vector2(50, 47), Vector2(50, 60), 0.8, STRAW[3])
	_p([Vector2(42, 60), Vector2(58, 60), Vector2(56, 73), Vector2(44, 73)], WOOD, 5.0, 0.1)
	_d(Vector2(43, 64), Vector2(57, 64), 0.8, DARKWOOD[1])
	_roof(48, 8, 32, 20, 46, 7, ROOF)
	_ridge(48, 7, 18, ROOF)
	_outline()


# Humo de chimenea en bocanadas que suben y se abren.
func _draw_smoke(u: float) -> void:
	for i in range(4, -1, -1):
		var t := (i + u) / 5.0
		var mid := Vector2(16 + 18 * t + 3.0 * sin(TAU * t * 1.3), 90 - 78 * t)
		var r := 3.0 + 9.0 * t
		for y in range(-13, 14):
			for x in range(-13, 14):
				var d := Vector2(x, y).length() / r + 0.5 * (_noise(x * 0.3 + i * 9, y * 0.3) - 0.5)
				if d < 1.0 - 0.45 * t and _inside(Vector2i(mid) + Vector2i(x, y)):
					var c := Color8(112, 108, 128) if x + y < 0 else Color8(76, 74, 96)
					c.a = 0.55 * (1.0 - t)
					_img.set_pixelv(Vector2i(mid) + Vector2i(x, y), c)
