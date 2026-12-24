extends "res://tools/boss_painter.gd"

# La gente de la Aldea de los Faroles, 12 fotogramas en reposo cada uno:
#  - hana.png   farolera: kimono de flores, moño con adorno y su farol en una caña
#  - tobei.png  soldado viejo, sentado en un tronco con su pipa y la segunda bandera
#  - gata.png   la gata del pueblo
# Miran a la derecha. Todo va a assets/characters/aldea/.
# Ejecutar: godot --headless --path . --script res://tools/make_villagers.gd

const DIR := "res://assets/characters/aldea/"
const FRAMES := 12

const SKIN: Array[Color] = [Color8(150, 92, 78), Color8(202, 142, 112), Color8(236, 188, 152), Color8(250, 216, 184)]
const OLDSKIN: Array[Color] = [Color8(112, 70, 58), Color8(156, 104, 78), Color8(194, 140, 104), Color8(220, 172, 134)]
const PLUM: Array[Color] = [Color8(58, 26, 56), Color8(88, 38, 74), Color8(124, 54, 92), Color8(162, 78, 110), Color8(200, 116, 134)]
const TEAL: Array[Color] = [Color8(18, 40, 54), Color8(28, 62, 76), Color8(42, 90, 100), Color8(72, 126, 128)]
const HAIR: Array[Color] = [Color8(20, 16, 28), Color8(34, 27, 42), Color8(56, 46, 66), Color8(92, 80, 104)]
const GOLD: Array[Color] = [Color8(94, 54, 24), Color8(150, 94, 34), Color8(208, 148, 52), Color8(246, 204, 96)]
const WHITE: Array[Color] = [Color8(128, 124, 138), Color8(178, 174, 182), Color8(222, 218, 216), Color8(248, 246, 240)]
const STRAW: Array[Color] = [Color8(66, 48, 40), Color8(100, 77, 52), Color8(142, 114, 72), Color8(184, 154, 98), Color8(218, 192, 132)]
const WOOD: Array[Color] = [Color8(44, 28, 32), Color8(72, 47, 42), Color8(106, 72, 56), Color8(144, 104, 76)]
const NAVY: Array[Color] = [Color8(20, 26, 46), Color8(32, 42, 70), Color8(48, 64, 98), Color8(74, 96, 132)]
const RED: Array[Color] = [Color8(72, 16, 28), Color8(114, 28, 36), Color8(160, 44, 44), Color8(204, 78, 62)]
const PAPER: Array[Color] = [Color8(226, 138, 60), Color8(250, 186, 94), Color8(255, 222, 144), Color8(255, 246, 212)]
const INK := Color8(30, 18, 28)


func _initialize() -> void:
	outline = Color8(13, 9, 18)
	line = Color8(30, 18, 30)
	var phases := range(FRAMES).map(func(f: int) -> float: return f / float(FRAMES))
	cell = Vector2i(104, 104)
	var ok := _write_sheet(DIR + "hana.png", phases, FRAMES, _draw_hana)
	ok = _write_sheet(DIR + "tobei.png", phases, FRAMES, _draw_tobei) and ok
	cell = Vector2i(56, 48)
	ok = _write_sheet(DIR + "gata.png", phases, FRAMES, _draw_cat) and ok
	quit(0 if ok else 1)


func _c(a: Vector2, b: Vector2, ra: float, rb: float, ramp: Array[Color], grain := 0.0) -> void:
	_paint(_cones([[a, b, ra, rb]], 0.0, 0.0), ramp, maxf(ra, rb), grain)


func _p(pts: Array, ramp: Array[Color], bevel: float, grain := 0.0) -> void:
	_paint(_poly(_smooth(Transform2D.IDENTITY, pts)), ramp, bevel, grain)


func _d(a: Vector2, b: Vector2, r: float, color: Color) -> void:
	_dark(_cones([[a, b, r, r]], 0.0, 0.0), color)


func _dot(at: Vector2, c: Color) -> void:
	if _inside(Vector2i(at)):
		_put(Vector2i(at), c)


# Flor bordada: solo sobre tela ya pintada.
func _bloom(at: Vector2, petal: Color, heart: Color) -> void:
	for o in [Vector2(-1, 0), Vector2(1, 0), Vector2(0, -1), Vector2(0, 1)]:
		_dot(at + o, petal)
	_dot(at, heart)


# Los pies quedan en y = 78.
func _draw_hana(u: float) -> void:
	var breath := 0.8 * sin(TAU * u)
	var sway := sin(TAU * u - 0.8)
	var b := Vector2(46, 40 + breath)  # pecho
	# Lazo del obi, detras.
	_p([b + Vector2(-9, 8), b + Vector2(-18, 3), b + Vector2(-20, 10), b + Vector2(-17, 17), b + Vector2(-9, 13)], GOLD, 4.0)
	_p([b + Vector2(-11, 12), b + Vector2(-17, 16), b + Vector2(-16 + sway, 27), b + Vector2(-11 + sway, 25)], GOLD, 3.0)
	# Manga de atras.
	_p([b + Vector2(-7, -4), b + Vector2(-12, 6), b + Vector2(-14 + sway * 0.6, 20), b + Vector2(-7 + sway * 0.6, 22), b + Vector2(-4, 6)], PLUM, 5.0)
	# Falda en dos capas, con el bajo asomando, y sandalias.
	for x in [40.0, 49.0]:
		_c(Vector2(x, 76), Vector2(x + 5, 76.4), 2.4, 2.0, WHITE)
		_d(Vector2(x - 2, 78), Vector2(x + 7, 78), 0.7, WOOD[1])
	_p([b + Vector2(-8, 12), b + Vector2(8, 12), Vector2(56, 58), Vector2(57 + sway * 0.6, 74), Vector2(46, 76), Vector2(35 + sway * 0.6, 75), Vector2(37, 58)], WHITE, 6.0)
	_p([b + Vector2(-8, 12), b + Vector2(8, 12), Vector2(55, 58), Vector2(56 + sway * 0.6, 71), Vector2(47, 73), Vector2(36 + sway * 0.6, 73), Vector2(37, 58)], PLUM, 8.0)
	_d(b + Vector2(3, 14), Vector2(50 + sway * 0.4, 72), 0.6, PLUM[0])
	_d(b + Vector2(4, 14), Vector2(51 + sway * 0.4, 72), 0.4, PLUM[4])
	# Torso, solapas y obi.
	_p([b + Vector2(-8, -5), b + Vector2(0, -8), b + Vector2(7, -5), b + Vector2(8, 6), b + Vector2(-8, 6)], PLUM, 6.0)
	_d(b + Vector2(-3, -7), b + Vector2(3, 3), 1.1, WHITE[2])
	_d(b + Vector2(6, -6), b + Vector2(2, 3), 1.1, WHITE[3])
	_d(b + Vector2(-5, -6), b + Vector2(1, 4), 0.6, TEAL[2])
	_p([b + Vector2(-9, 4), b + Vector2(9, 4), b + Vector2(9, 14), b + Vector2(-9, 14)], TEAL, 5.0)
	for i in 4:
		_bloom(b + Vector2(-6 + 4.4 * i, 7 + 4 * (i % 2)), GOLD[3], GOLD[1])
	_d(b + Vector2(-9, 9), b + Vector2(9, 9), 0.7, RED[3])
	_c(b + Vector2(4, 9), b + Vector2(4, 9), 1.8, 1.8, RED)
	for q in [Vector2(39, 60), Vector2(44, 67), Vector2(40, 71), Vector2(54, 62), Vector2(53, 69), Vector2(47, 58), Vector2(37, 66)]:
		_bloom(q + Vector2(sway * 0.4, 0), Color8(240, 196, 200), GOLD[3])
	_draw_hana_head(b + Vector2(1, -17), u, sway)
	# Caña con el farol, y la manga que la sostiene.
	var hand := b + Vector2(17, 3)
	_c(hand + Vector2(-5, 9), hand + Vector2(9, -19), 1.2, 0.9, STRAW)
	_p([b + Vector2(4, -4), b + Vector2(11, -1), hand + Vector2(1, 1), hand + Vector2(1, 8 + sway), hand + Vector2(-4, 18 + sway), hand + Vector2(-9, 15), b + Vector2(5, 5)], PLUM, 5.0)
	_d(hand + Vector2(0, 2), hand + Vector2(-4, 17 + sway), 0.6, WHITE[2])
	_bloom(b + Vector2(9, 8), Color8(240, 196, 200), GOLD[3])
	_bloom(b + Vector2(12, 14), Color8(240, 196, 200), GOLD[3])
	_c(hand, hand + Vector2(1.5, 0), 2.3, 2.1, SKIN)
	_draw_lantern(hand + Vector2(9, -19), u)
	_outline()


func _draw_hana_head(at: Vector2, u: float, sway: float) -> void:
	_c(at + Vector2(0, 7), at + Vector2(0, 11), 2.6, 2.8, SKIN)
	_c(at + Vector2(-5, 1), at + Vector2(-6, 7), 5.0, 2.6, HAIR)
	_c(at + Vector2(1, 1), at + Vector2(2, 3), 7.8, 6.6, SKIN)
	# Flequillo, melena recogida y moño.
	_p([at + Vector2(-9, 2), at + Vector2(-8, -7), at + Vector2(1, -11), at + Vector2(9, -7), at + Vector2(10, -1), at + Vector2(6, -4), at + Vector2(1, -3), at + Vector2(-3, -1), at + Vector2(-4, 5), at + Vector2(-7, 8)], HAIR, 6.0)
	_c(at + Vector2(-5, -12), at + Vector2(-3, -13), 5.6, 5.0, HAIR)
	_d(at + Vector2(-8, -14), at + Vector2(-4, -17), 0.6, HAIR[3])
	_d(at + Vector2(-3, -8), at + Vector2(4, -9), 0.6, HAIR[3])
	_c(at + Vector2(8.4, -1), at + Vector2(8.6, 5), 1.4, 0.5, HAIR)
	# Horquilla con flor y cuentas que cuelgan.
	_d(at + Vector2(-13, -9), at + Vector2(2, -16), 0.7, GOLD[3])
	for i in 5:
		var q := at + Vector2(1, -11) + Vector2.from_angle(TAU * i / 5.0) * 2.4
		_d(q, q, 1.4, Color8(250, 218, 214) if i % 2 else Color8(232, 158, 168))
	_dot(at + Vector2(1, -11), GOLD[3])
	for i in 3:
		_dot(at + Vector2(4 + sway * i * 0.5, -8 + 2 * i), GOLD[3] if i < 2 else RED[3])
	# Cara: parpadea una vez por vuelta.
	var closed := u > 0.8 and u < 0.95
	for x in [1.0, 6.0]:
		var e := at + Vector2(x, 2)
		if closed:
			_d(e + Vector2(-1, 1), e + Vector2(1, 1), 0.4, INK)
		else:
			_d(e, e + Vector2(0, 1.6), 0.8, INK)
			_dot(e + Vector2(0, 0), Color8(190, 120, 90))
		_d(e + Vector2(-1, -3), e + Vector2(1, -3), 0.3, HAIR[1])
	_d(at + Vector2(-1, 5), at + Vector2(0, 5), 0.6, Color8(236, 142, 130))
	_d(at + Vector2(7, 5), at + Vector2(8, 5), 0.5, Color8(236, 142, 130))
	_d(at + Vector2(3, 6.4), at + Vector2(4.4, 6.4), 0.5, Color8(180, 54, 60))


func _draw_lantern(top: Vector2, u: float) -> void:
	var swing := sin(TAU * u) * 1.8
	var mid := top + Vector2(swing, 13)
	_d(top, mid - Vector2(0, 8), 0.4, WOOD[0])
	for y in range(-7, 8):
		for x in range(-6, 7):
			var bulge := pow(absf(x) / 6.4, 2.0) + pow(absf(y) / 7.4, 3.0)
			if bulge <= 1.0:
				var tone := 3.9 - 2.9 * bulge - (0.9 if posmod(y, 3) == 2 else 0.0)
				_dot(mid + Vector2(x, y), PAPER[clampi(int(tone), 0, 3)])
	for y in [-8.0, 8.0]:
		_d(mid + Vector2(-3, y), mid + Vector2(3, y), 1.0, WOOD[0])
	_d(mid + Vector2(0, 9), mid + Vector2(-swing * 0.5, 14), 0.5, RED[3])


# Sentado en un tronco, fumando; la segunda bandera descansa en su hombro.
func _draw_tobei(u: float) -> void:
	var breath := 0.8 * sin(TAU * u)
	var b := Vector2(46, 48 + breath)
	# Asta con lo que queda de la bandera.
	_c(Vector2(24, 80), Vector2(34, 12), 1.6, 1.4, WOOD, 0.1)
	_p([Vector2(31, 5), Vector2(35, 0), Vector2(37, 6), Vector2(35, 12)], WHITE, 2.4)
	for iy in 60:
		var ty := iy / 60.0
		for ix in 36:
			var tx := ix / 36.0
			if ty > 1.0 - 0.5 * _noise(tx * 5.0, 3.0):
				continue
			var wave := TAU * u - ty * 3.4 - tx * 2.4
			var q := Vector2(33 - ty * 4.0 - tx * 18.0 + sin(wave) * 2.4 * tx, 15 + ty * 32 + cos(wave) * tx)
			var c := RED[clampi(int(1.8 + 1.3 * cos(wave + 0.6)), 0, 3)]
			if absf(Vector2((tx - 0.5) * 18.0, ty * 32.0 - 11.0).length() - 5.0) < 1.0:
				c = WHITE[2]
			_dot(q, c)
	# Tronco.
	_c(Vector2(30, 72), Vector2(62, 72), 7.0, 7.0, WOOD, 0.24)
	_c(Vector2(63, 72), Vector2(63, 72), 6.4, 6.4, STRAW)
	_d(Vector2(63, 72), Vector2(63, 72), 2.4, STRAW[1])
	_d(Vector2(63, 72), Vector2(63, 72), 1.0, STRAW[3])
	# Piernas dobladas, con vendas y sandalias.
	for leg in [[Vector2(43, 65), Vector2(59, 62), Vector2(60, 77)], [Vector2(46, 67), Vector2(66, 65), Vector2(68, 78)]]:
		_c(leg[0], leg[1], 6.4, 5.0, NAVY)
		_c(leg[1], leg[2], 4.4, 3.0, NAVY)
		_c(leg[1].lerp(leg[2], 0.5), leg[2], 3.4, 2.8, WHITE)
		for k in 3:
			var q: Vector2 = leg[1].lerp(leg[2], 0.52 + 0.18 * k)
			_d(q + Vector2(-3, 1), q + Vector2(3, -1), 0.4, WHITE[0])
		_c(leg[2] + Vector2(0, 1), leg[2] + Vector2(6, 1), 2.2, 1.8, STRAW)
	# Cuerpo y restos de la armadura.
	_p([b + Vector2(-10, -6), b + Vector2(0, -10), b + Vector2(9, -6), b + Vector2(11, 8), b + Vector2(9, 19), b + Vector2(-9, 20), b + Vector2(-11, 8)], NAVY, 9.0)
	for k in 3:
		_c(b + Vector2(2, 0 + 5 * k), b + Vector2(9, 1 + 5 * k), 2.6, 2.4, RED)
	_d(b + Vector2(-9, 15), b + Vector2(10, 15), 1.2, STRAW[1])
	# Capa de paja en tres vueltas.
	for row in 3:
		for i in 9:
			var a := lerpf(-11.0, 4.0, i / 8.0)
			var top := b + Vector2(a * (0.75 + 0.13 * row), -8 + 5 * row)
			var low := b + Vector2(a * (1.12 + 0.2 * row) - 2.5 + 0.6 * sin(TAU * u + i), 5 + 7 * row + 3.0 * _hash(i, row))
			_c(top, low, 2.4, 0.9, STRAW, 0.34)
	_draw_tobei_head(b + Vector2(3, -15), u)
	# Brazo con la pipa.
	var hand := b + Vector2(17, -4 + 0.5 * sin(TAU * u))
	_c(b + Vector2(5, -3), b + Vector2(13, 6), 4.2, 3.6, NAVY)
	_c(b + Vector2(13, 6), hand, 3.6, 2.6, NAVY)
	_c(hand, hand + Vector2(1, -1), 2.5, 2.3, OLDSKIN)
	_c(b + Vector2(9, -9), hand + Vector2(8, -1), 0.9, 0.9, WOOD)
	_c(hand + Vector2(8, -2), hand + Vector2(8, -4), 1.9, 2.2, GOLD)
	_outline()
	# Brasa y humo, sin contorno.
	var bowl := hand + Vector2(8, -7)
	_d(bowl, bowl, 1.0, Color8(255, 170, 80) if sin(TAU * u) > -0.2 else Color8(196, 74, 44))
	for i in 4:
		var t := (i + u) / 4.0
		var q := bowl + Vector2(4.0 * sin(TAU * t * 1.2) + 4.0 * t, -4 - 30.0 * t)
		var r := 1.4 + 3.2 * t
		for y in range(-5, 6):
			for x in range(-5, 6):
				if Vector2(x, y).length() < r and _inside(Vector2i(q) + Vector2i(x, y)):
					_img.set_pixelv(Vector2i(q) + Vector2i(x, y), Color(0.78, 0.76, 0.84, 0.6 * (1.0 - t)))


func _draw_tobei_head(at: Vector2, u: float) -> void:
	_c(at + Vector2(-5, 2), at + Vector2(-5, 8), 4.6, 2.8, WHITE, 0.2)
	_c(at + Vector2(0, 1), at + Vector2(2, 3), 7.4, 6.4, OLDSKIN)
	_c(at + Vector2(9, 3), at + Vector2(9.4, 4), 1.9, 2.0, OLDSKIN)
	# Barba larga y bigote.
	var sway := sin(TAU * u - 1.0)
	_p([at + Vector2(-4, 5), at + Vector2(3, 7), at + Vector2(9, 6), at + Vector2(9, 13), at + Vector2(6 + sway * 0.6, 21), at + Vector2(3 + sway, 25), at + Vector2(0, 17), at + Vector2(-4, 11)], WHITE, 5.0, 0.3)
	_c(at + Vector2(6, 6), at + Vector2(1, 9), 1.8, 0.8, WHITE)
	_c(at + Vector2(7, 6), at + Vector2(12, 9), 1.8, 0.8, WHITE)
	# Cejas pobladas, ojos entornados y una cicatriz.
	var closed := u > 0.45 and u < 0.62
	for x in [2.0, 7.0]:
		_d(at + Vector2(x - 1, 2.4 if closed else 2.0), at + Vector2(x + 1, 2.4 if closed else 2.0), 0.4 if closed else 0.7, INK)
		_d(at + Vector2(x - 2, -0.8), at + Vector2(x + 1.6, -0.2), 0.8, WHITE[3])
	_d(at + Vector2(3, -2), at + Vector2(1, 5), 0.3, Color8(118, 58, 54))
	# Sombrero de paja trenzada, con la cuerda bajo la barbilla.
	_d(at + Vector2(-6, 0), at + Vector2(-2, 9), 0.5, RED[2])
	_paint(_poly(PackedVector2Array([at + Vector2(-20, 0), at + Vector2(-9, -9), at + Vector2(1, -16), at + Vector2(4, -16), at + Vector2(13, -9), at + Vector2(22, -1), at + Vector2(12, 1), at + Vector2(-8, 2)])), STRAW, 9.0, 0.2)
	for k in 4:
		var t := (k + 1) / 5.0
		_d(at + Vector2(lerpf(1, -18, t), lerpf(-15, 0, t)), at + Vector2(lerpf(4, 20, t), lerpf(-15, -1, t)), 0.3, STRAW[1])
	for k in 5:
		_d(at + Vector2(2, -15), at + Vector2(-14 + 8 * k, 0), 0.2, STRAW[1])


# Gata tricolor sentada: mueve la cola, una oreja y parpadea.
func _draw_cat(u: float) -> void:
	var fur: Array[Color] = [Color8(142, 128, 130), Color8(196, 184, 176), Color8(234, 226, 214), Color8(252, 248, 240)]
	var ginger: Array[Color] = [Color8(130, 66, 38), Color8(182, 100, 50), Color8(222, 142, 74)]
	var black: Array[Color] = [Color8(26, 22, 34), Color8(44, 38, 54), Color8(70, 62, 82)]
	var tail := [Vector2(18, 40), Vector2(10, 38), Vector2(7 + 1.5 * sin(TAU * u), 30), Vector2(10 + 4.0 * sin(TAU * u), 22)]
	for i in 3:
		_c(tail[i], tail[i + 1], 2.8 - 0.3 * i, 2.5 - 0.3 * i, black if i == 2 else ginger)
	var y := 0.5 * sin(TAU * u)
	_p([Vector2(18, 42), Vector2(17, 32), Vector2(22, 24 + y), Vector2(30, 22 + y), Vector2(34, 30), Vector2(35, 42)], fur, 7.0)
	_c(Vector2(21, 31), Vector2(22, 34), 4.6, 4.2, ginger)
	_c(Vector2(27, 26 + y), Vector2(27, 27 + y), 3.0, 2.4, black)
	_c(Vector2(23, 40), Vector2(26, 41), 4.0, 3.0, fur)
	for x in [31.0, 35.0]:
		_c(Vector2(x, 32), Vector2(x, 41), 2.2, 2.0, fur)
		_c(Vector2(x, 42), Vector2(x + 1.5, 42), 1.9, 1.7, fur)
	var h := Vector2(33, 17 + y)
	var flick := 1.6 if u > 0.6 and u < 0.75 else 0.0
	_paint(_poly(PackedVector2Array([h + Vector2(-7, -3), h + Vector2(-7 - flick, -12 + flick), h + Vector2(-1, -6)])), black, 2.0, 0.0)
	_paint(_poly(PackedVector2Array([h + Vector2(2, -6), h + Vector2(7, -12), h + Vector2(8, -3)])), ginger, 2.0, 0.0)
	_c(h, h + Vector2(1, 1), 7.4, 6.4, fur)
	_c(h + Vector2(-4, -4), h + Vector2(-3, -3), 3.0, 2.6, black)
	_c(h + Vector2(5, -4), h + Vector2(5, -4), 2.4, 2.2, ginger)
	for x in [-1.0, 5.0]:
		if u > 0.25 and u < 0.4:
			_d(h + Vector2(x - 1, 1), h + Vector2(x + 1, 1), 0.3, INK)
		else:
			_d(h + Vector2(x, 0), h + Vector2(x, 1.4), 0.8, Color8(150, 196, 92))
			_dot(h + Vector2(x, 1), INK)
	_dot(h + Vector2(2, 3), Color8(222, 130, 128))
	_c(Vector2(29, 25 + y), Vector2(36, 25 + y), 1.2, 1.2, [RED[1], RED[2], RED[3]] as Array[Color])
	_dot(Vector2(34, 27 + y), GOLD[3])
	_outline()
