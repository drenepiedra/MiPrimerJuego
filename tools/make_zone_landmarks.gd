extends "res://tools/make_zone_props.gd"

# Piezas grandes y propias de cada zona, las que hacen que una sala se recuerde.
# Van a assets/world/zonas/, como las de make_zone_props.gd.
# Ejecutar: godot --headless --path . --script res://tools/make_zone_landmarks.gd
# (con "-- silk_tree" al final solo se rehace esa pieza)

const THATCH: Array[Color] = [Color8(28, 26, 34), Color8(48, 44, 46), Color8(74, 66, 58), Color8(104, 92, 74), Color8(138, 124, 96)]


func _initialize() -> void:
	outline = Color8(12, 10, 18)
	line = Color8(20, 17, 27)
	_sheet("silk_tree", Vector2i(264, 260), range(4), func(f) -> void: _draw_silk_tree(f / 4.0))
	_sheet("silk_hut", Vector2i(228, 176), [0], func(_f) -> void: _draw_silk_hut())
	_sheet("mushrooms", Vector2i(112, 92), range(4), func(f) -> void: _draw_mushrooms(f / 4.0))
	_sheet("great_sword", Vector2i(184, 252), range(4), func(f) -> void: _draw_great_sword(f / 4.0))
	_sheet("sword_grave", Vector2i(128, 100), [0], func(_f) -> void: _draw_sword_grave())
	_sheet("mine_cart", Vector2i(132, 88), range(4), func(f) -> void: _draw_mine_cart(f / 4.0))
	_sheet("frost_tree", Vector2i(200, 216), [0], func(_f) -> void: _draw_frost_tree())
	_sheet("snow_wagon", Vector2i(176, 136), [0], func(_f) -> void: _draw_snow_wagon())
	_sheet("ice_cliff", Vector2i(256, 156), range(4), func(f) -> void: _draw_ice_cliff(f / 4.0))
	_sheet("snow_rock", Vector2i(108, 80), [0], func(_f) -> void: _draw_boulder())
	quit(0 if _ok else 1)


func _tones(ramp: Array) -> Array[Color]:
	var tones: Array[Color] = []
	tones.assign(ramp)
	return tones


# ---------------------------------------------------------- BOSQUE DE SEDA
# Arbol viejo del que la Madre cuelga su despensa.
func _draw_silk_tree(u: float) -> void:
	var sway := 2.0 * sin(TAU * u)
	_paint(_cones([
		[Vector2(132, 236), Vector2(126, 182), 22.0, 15.0], [Vector2(126, 182), Vector2(138, 132), 15.0, 13.0], [Vector2(138, 132), Vector2(118, 82), 11.0, 6.0],
		[Vector2(128, 160), Vector2(78, 122), 9.0, 6.0], [Vector2(78, 122), Vector2(40, 104), 6.0, 3.0],
		[Vector2(138, 140), Vector2(188, 110), 9.0, 6.0], [Vector2(188, 110), Vector2(226, 100), 6.0, 3.0],
		[Vector2(122, 240), Vector2(74, 253), 12.0, 3.0], [Vector2(142, 240), Vector2(194, 253), 12.0, 3.0], [Vector2(132, 240), Vector2(140, 254), 14.0, 5.0],
	], 6.0, 1.4), _tones(CHAR), 13.0, 0.6)
	# Hueco del tronco, con dos ojos dentro.
	_dark(_cones([[Vector2(130, 196), Vector2(131, 212), 7.0, 8.0]], 1.0, 0.0), Color8(8, 7, 14))
	# Copa por racimos, de atras adelante.
	for ball in [[70, 80, 34, 0], [196, 74, 34, 0], [132, 44, 40, 0], [36, 98, 24, 1], [226, 96, 24, 1], [96, 62, 32, 1], [168, 58, 32, 1], [64, 102, 22, 2], [130, 74, 28, 2], [198, 100, 22, 2]]:
		var c := Vector2(ball[0] + sway * 0.4, ball[1])
		var r: float = ball[2]
		for i in 26:
			var a := TAU * _hash(i, ball[0])
			var at := c + Vector2.from_angle(a) * r * Vector2(1.05, 0.62) * sqrt(_hash(i + 40, ball[0]))
			var low := clampf((at.y - c.y) / r + 0.5, 0.0, 1.0)
			var tones := LEAF.slice(0, 4) if low > 0.55 else LEAF.slice(1)
			var tip := at + Vector2(6.0 * signf(cos(a)) + sway * 0.5, 7.0)
			_paint(_cones([[at, tip, 5.4, 1.2]], 0.0, 1.0), _tones(tones), 4.0, 0.25)
	_outline()
	# Velos de seda: cuelgan en picos, mas claros por arriba.
	for v in [[30, 112, 30, 40], [84, 116, 34, 52], [170, 110, 32, 46], [214, 112, 28, 34]]:
		for x in v[2]:
			var k: float = x / float(v[2])
			var long: float = v[3] * (0.45 + 0.55 * absf(sin(k * PI * 2.4 + v[0]))) * (0.7 + 0.5 * _hash(x, v[0]))
			for y in int(long):
				if x % 2 == 0 and (x % 4 == 0 or y < long * 0.6):
					var q := Vector2i(v[0] + x + int(sway * y / 40.0), v[1] + y - int(8.0 * sin(PI * k)))
					if _inside(q):
						_put(q, SILK[clampi(4 - int(4.0 * y / long), 1, 4)])
	# Capullos que cuelgan, uno con luz.
	for h in [[64, 128, 30, 9.0, 1], [104, 118, 44, 7.0, 0], [186, 120, 40, 10.0, 0], [216, 116, 26, 7.0, 1]]:
		var top := Vector2(h[0], h[1])
		var low := top + Vector2(sway * 0.9, h[2])
		_thread(top, low, 0.0, 3)
		var r: float = h[3]
		_paint(_cones([[low + Vector2(0, r * 0.4), low + Vector2(0, r * 1.7), r * 0.55, r], [low + Vector2(0, r * 1.7), low + Vector2(0, r * 2.9), r, r * 0.4]], 1.0, 0.5), SILK, r, 0.3)
		for i in 5:
			var y := low.y + r * (0.7 + 0.5 * i)
			_thread(Vector2(low.x - r * 0.7, y + 2), Vector2(low.x + r * 0.7, y - 1), 1.5, 1)
		if h[4] == 1:
			_dark(_cones([[low + Vector2(0, r * 1.5), low + Vector2(0, r * 2.0), r * 0.5, r * 0.5]], 0.0, 0.0), GLOWSILK[2])
			_dark(_cones([[low + Vector2(0, r * 1.6), low + Vector2(0, r * 1.8), r * 0.25, r * 0.25]], 0.0, 0.0), GLOWSILK[4])
	if u != 0.75:
		for x in [127, 128, 133, 134]:
			_put(Vector2i(x, 200), JADE[3])
	_web_at(Vector2(160, 214), Vector2(22, 24), 9, 4, 0.3)


# Cabaña de leñador que se trago el bosque.
func _draw_silk_hut() -> void:
	_box(34, 86, 160, 78, WOOD.slice(0, 4), 4.0, 0.2)
	for k in 12:
		_d(Vector2(46 + 13 * k, 90), Vector2(46 + 13 * k, 162), 0.6, WOOD[0])
	for x in [36.0, 112.0, 184.0]:
		_c(Vector2(x, 166), Vector2(x, 84), 5.0, 5.0, WOOD.slice(0, 4), 0.3)
	_box(28, 160, 172, 9, STONE.slice(0, 4), 3.0, 0.3)
	# Puerta rota y ventana con luz verde.
	_box(56, 104, 36, 56, [Color8(9, 8, 14), Color8(9, 8, 14)], 1.0)
	_p([Vector2(80, 108), Vector2(98, 112), Vector2(94, 164), Vector2(78, 160)], WOOD, 3.0, 0.3)
	_box(132, 104, 36, 28, [Color8(16, 40, 40), Color8(30, 84, 74), Color8(60, 140, 112)], 10.0)
	for k in 3:
		_d(Vector2(141 + 9 * k, 104), Vector2(141 + 9 * k, 131), 0.8, WOOD[0])
	_d(Vector2(132, 117), Vector2(168, 117), 0.8, WOOD[0])
	# Tejado de paja vencido por un lado.
	_p([Vector2(6, 98), Vector2(30, 66), Vector2(62, 26), Vector2(108, 16), Vector2(158, 30), Vector2(196, 62), Vector2(222, 96), Vector2(160, 88), Vector2(112, 94), Vector2(62, 90)], THATCH, 16.0, 0.5)
	for row in 5:
		for k in 30:
			var t := (k + _hash(k, row)) / 30.0
			var y := 34.0 + 14.0 * row + 10.0 * absf(t - 0.5) * (row * 0.3 + 1.0)
			var at := Vector2(lerpf(58.0 - 11.0 * row, 164.0 + 13.0 * row, t), y)
			if _inside(Vector2i(at)) and _img.get_pixelv(Vector2i(at)).a > 0.0:
				_d(at, at + Vector2((t - 0.5) * 8.0, 8.0), 0.5, THATCH[0 if k % 3 else 4])
	_c(Vector2(60, 26), Vector2(158, 30), 5.0, 5.0, WOOD, 0.3)
	_dark(_cones([[Vector2(146, 58), Vector2(160, 66), 9.0, 6.0]], 1.0, 2.0), Color8(10, 9, 15))
	for k in 3:
		_d(Vector2(138 + 9 * k, 50), Vector2(144 + 9 * k, 76), 1.2, WOOD[1])
	_outline()
	_cap(MOSS, 7, 0.75, 6)
	# Seda que baja del alero.
	for k in 34:
		var x := 14.0 + 6.0 * k
		var from := Vector2(x, 94.0 - 6.0 * sin(k * 0.4))
		_thread(from, from + Vector2(4.0 * (_hash(k, 2) - 0.5), 12.0 + 46.0 * _hash(k, 3)), 0.0, 1 + k % 3)
	_web_at(Vector2(196, 104), Vector2(28, 34), 10, 5, 0.2)
	_web_at(Vector2(66, 116), Vector2(16, 18), 8, 3, 0.5)
	for q in [Vector2(20, 160), Vector2(206, 158)]:
		_paint(_cones([[q, q + Vector2(3, -14), 9.0, 5.0]], 0.0, 1.4), SILK, 8.0, 0.4)


# Setas de luz: el sombrero respira.
func _draw_mushrooms(u: float) -> void:
	for m in [[34, 60, 20, 0.0], [82, 70, 15, 0.5], [58, 34, 27, 0.25], [18, 78, 9, 0.7], [100, 80, 8, 0.1]]:
		var glow := sin(TAU * (u + m[3]))
		var top := Vector2(m[0], m[1])
		var r: float = m[2]
		_c(Vector2(56 + (top.x - 56) * 0.7, 86), top, maxf(2.4, r * 0.24), maxf(1.8, r * 0.17), BONE.slice(0, 3), 0.15)
		# Laminas encendidas por debajo.
		_p([top + Vector2(-r, 0), top + Vector2(r, 0), top + Vector2(r * 0.5, r * 0.34), top + Vector2(-r * 0.5, r * 0.34)], [GLOWSILK[1], GLOWSILK[3]], 4.0)
		for k in int(r / 2.0):
			var x := top.x - r + 4.0 * k + 2.0
			_d(Vector2(x, top.y), Vector2(lerpf(x, top.x, 0.45), top.y + r * 0.32), 0.4, GLOWSILK[4 if glow > 0.0 else 2])
		_p([top + Vector2(-r - 2, 1), top + Vector2(-r * 0.86, -r * 0.42), top + Vector2(-r * 0.4, -r * 0.78), top + Vector2(r * 0.3, -r * 0.8), top + Vector2(r * 0.84, -r * 0.44), top + Vector2(r + 2, 1)], [Color8(24, 62, 74), Color8(38, 104, 104), Color8(66, 156, 134), Color8(126, 210, 168)], r * 0.62, 0.12)
		for k in int(r / 3.0):
			var q := top + Vector2(r * 1.4 * (_hash(k, m[0]) - 0.5), -r * (0.2 + 0.45 * _hash(k + 9, m[0])))
			_dark(_cones([[q, q + Vector2(1.4, 0), 1.0 + r * 0.05, 1.0 + r * 0.04]], 0.0, 0.0), GLOWSILK[3])
	_paint(_cones([[Vector2(18, 86), Vector2(98, 87), 3.6, 3.4]], 0.0, 2.0), MOSS, 4.0, 0.4)
	_outline()
	for k in 6:
		var t := fposmod(u + k / 6.0, 1.0)
		var q := Vector2i(14 + int(86 * _hash(k, 4)), 66 - int(54 * t))
		if t < 0.8 and _inside(q):
			_put(q, GLOWSILK[4 - int(t * 3.0)])


# ------------------------------------------------------------- LAS FORJAS
# La espada que el Maestro nunca termino, clavada y encadenada.
func _draw_great_sword(u: float) -> void:
	# Hoja recta, clavada de punta: filo derecho aun al rojo.
	_p([Vector2(70, 74), Vector2(114, 74), Vector2(114, 214), Vector2(98, 236), Vector2(78, 226), Vector2(70, 200)], IRON, 9.0, 0.12)
	_p([Vector2(74, 74), Vector2(86, 74), Vector2(86, 214), Vector2(76, 206)], STEEL.slice(0, 3), 4.0, 0.1)
	_d(Vector2(94, 78), Vector2(94, 206), 1.6, IRON[0])
	for y in range(80, 226):
		var beat := 0.5 + 0.5 * sin(TAU * u - y * 0.05)
		var wide := int(5.0 + 3.0 * _noise(y * 0.13, 4.0) + 1.5 * beat)
		for x in wide:
			var q := Vector2i(113 - x, y)
			if _img.get_pixelv(q).a > 0.0:
				_put(q, LAVA[clampi(int((1.0 - x / float(wide)) * 4.0 + beat * 0.9), 0, 4)])
	for y in [98, 126, 154, 182]:  # marcas del maestro
		_d(Vector2(78, y), Vector2(83, y - 6), 0.9, LAVA[2])
		_d(Vector2(83, y - 6), Vector2(80, y + 8), 0.9, LAVA[2])
	_p([Vector2(44, 62), Vector2(60, 56), Vector2(124, 56), Vector2(140, 62), Vector2(134, 76), Vector2(50, 76)], GOLD, 6.0, 0.15)
	_c(Vector2(92, 56), Vector2(92, 18), 7.0, 6.0, OLDRED, 0.1)
	for k in 6:
		_d(Vector2(86, 20 + 6 * k), Vector2(98, 25 + 6 * k), 0.9, GOLD[1])
	_c(Vector2(92, 12), Vector2(92, 13), 8.0, 8.0, GOLD, 0.1)
	# Peñasco partido por la hoja.
	_p([Vector2(16, 246), Vector2(24, 216), Vector2(48, 200), Vector2(70, 212), Vector2(84, 226), Vector2(108, 214), Vector2(134, 198), Vector2(160, 218), Vector2(170, 246)], BASALT, 12.0, 0.45)
	_d(Vector2(84, 226), Vector2(78, 246), 1.4, LAVA[1])
	_d(Vector2(86, 226), Vector2(92, 244), 0.8, LAVA[3])
	# Cadenas de lado a lado.
	for c in [[Vector2(52, 72), Vector2(20, 236), 10.0], [Vector2(132, 72), Vector2(166, 236), -10.0], [Vector2(30, 206), Vector2(140, 152), 6.0]]:
		var n := int((c[0] as Vector2).distance_to(c[1]) / 7.0)
		for i in n:
			var t := (i + 0.5) / n
			var q: Vector2 = (c[0] as Vector2).lerp(c[1], t) + Vector2(c[2] * sin(PI * t), 0)
			var d: Vector2 = ((c[1] as Vector2) - c[0]).normalized() * 2.6
			if i % 2 == 0:
				_c(q - d, q + d, 2.8, 2.8, IRON.slice(1))
				_d(q - d * 0.5, q + d * 0.5, 0.8, IRON[0])
			else:
				_c(q - d, q + d, 1.5, 1.5, IRON.slice(2))
	_outline()
	for k in 7:
		var t := fposmod(u + _hash(k, 2), 1.0)
		_spark(Vector2(114 + 8 * _hash(k, 3) + 6 * t, 210 - 120 * _hash(k, 5) - 26 * t), 1, LAVA[4], LAVA[1 + k % 2])


# Tumulo de espadas devueltas.
func _draw_sword_grave() -> void:
	for s in [[24, 80, -0.32, 44, 0], [44, 84, -0.12, 62, 1], [66, 80, 0.06, 74, 2], [86, 84, 0.2, 56, 0], [106, 80, 0.42, 40, 1], [54, 88, -0.45, 38, 2], [78, 90, 0.36, 36, 1]]:
		var foot := Vector2(s[0], s[1])
		var up := Vector2(sin(s[2]), -cos(s[2]))
		var side := up.orthogonal()
		var grip: Vector2 = foot + up * s[3] * 0.66
		var rust: Array = [STEEL, IRON.slice(1), STEEL.slice(0, 3)][s[4]]
		_p([foot - side * 2.6, grip - side * 3.0, grip + side * 3.0, foot + side * 2.6], rust, 2.6, 0.2)
		_d(foot + side * 0.4, grip + side * 0.4, 0.4, rust[0])
		_c(grip - side * 7.0, grip + side * 7.0, 1.9, 1.9, GOLD)
		_c(grip + up * 2.0, foot + up * s[3], 2.3, 2.0, [OLDRED, CLOTHS[2], CHAR][s[4]])
	_paint(_cones([[Vector2(24, 86), Vector2(104, 87), 11.0, 10.0], [Vector2(48, 80), Vector2(84, 79), 12.0, 10.0]], 6.0, 2.4), BASALT, 12.0, 0.5)
	_p([Vector2(56, 78), Vector2(76, 76), Vector2(80, 96), Vector2(54, 96)], IRON_PLATE, 3.0, 0.2)
	for y in [82, 87, 91]:
		_d(Vector2(60, y), Vector2(74 - y % 3 * 3, y), 0.6, IRON[0])
	_outline()


const IRON_PLATE: Array[Color] = [Color8(48, 40, 46), Color8(78, 66, 68), Color8(112, 96, 92), Color8(150, 132, 120)]


# Vagoneta con mineral encendido sobre un tramo de via.
func _draw_mine_cart(u: float) -> void:
	for k in 6:
		_box(6 + 21 * k, 76, 12, 8, WOOD.slice(0, 4), 2.0, 0.3)
	_c(Vector2(3, 78), Vector2(128, 78), 1.8, 1.8, IRON.slice(1))
	for q in [[40, 32, 13], [62, 24, 15], [86, 28, 13], [52, 38, 11], [76, 38, 12], [98, 38, 8], [30, 40, 7]]:
		var c := Vector2(q[0], q[1])
		var r: float = q[2]
		_p([c + Vector2(-r, 2), c + Vector2(-r * 0.6, -r * 0.7), c + Vector2(r * 0.3, -r * 0.9), c + Vector2(r, -r * 0.1), c + Vector2(r * 0.7, r), c + Vector2(-r * 0.7, r)], BASALT, 5.0, 0.4)
	for y in range(10, 46):
		for x in cell.x:
			if _img.get_pixel(x, y).a > 0.0 and absf(_noise(x * 0.16, y * 0.2 + 3.0) - 0.5) < 0.05:
				_put(Vector2i(x, y), LAVA[clampi(int(1.6 + 2.4 * _noise(x * 0.1, y * 0.1) + sin(TAU * u + x * 0.1)), 0, 4)])
	_p([Vector2(18, 42), Vector2(112, 42), Vector2(102, 70), Vector2(28, 70)], IRON, 6.0, 0.2)
	_c(Vector2(16, 42), Vector2(114, 42), 3.0, 3.0, IRON.slice(1), 0.1)
	for x in [38, 65, 92]:
		_d(Vector2(x, 46), Vector2(lerpf(x, 65, 0.12), 68), 1.6, IRON[1])
		for y in [50, 64]:
			_dark(_cones([[Vector2(x, y), Vector2(x, y), 1.2, 1.2]], 0.0, 0.0), IRON[4])
	for x in [40.0, 90.0]:
		_c(Vector2(x, 70), Vector2(x, 70), 9.0, 9.0, IRON.slice(0, 4))
		_c(Vector2(x, 70), Vector2(x, 70), 3.6, 3.6, IRON.slice(2))
	_outline()
	for k in 4:
		var t := fposmod(u + k * 0.25, 1.0)
		_spark(Vector2(36 + 18 * k, 24 - 18 * t), 1, LAVA[4], LAVA[2])


# -------------------------------------------------------- CUMBRES BLANCAS
func _draw_frost_tree() -> void:
	var limbs := [
		[Vector2(100, 206), Vector2(94, 146), 12.0, 9.0], [Vector2(94, 146), Vector2(108, 96), 9.0, 6.0], [Vector2(108, 96), Vector2(98, 50), 6.0, 3.0], [Vector2(98, 50), Vector2(108, 16), 3.0, 0.9],
		[Vector2(95, 146), Vector2(56, 106), 6.0, 4.0], [Vector2(56, 106), Vector2(22, 98), 4.0, 1.0], [Vector2(56, 106), Vector2(44, 66), 3.4, 1.0], [Vector2(48, 80), Vector2(26, 62), 2.0, 0.7],
		[Vector2(106, 104), Vector2(146, 78), 5.0, 3.2], [Vector2(146, 78), Vector2(180, 84), 3.0, 0.9], [Vector2(146, 78), Vector2(158, 40), 2.8, 0.8], [Vector2(152, 60), Vector2(174, 48), 1.8, 0.6],
		[Vector2(101, 64), Vector2(74, 34), 3.0, 0.8], [Vector2(96, 204), Vector2(68, 211), 8.0, 1.6], [Vector2(104, 204), Vector2(136, 211), 8.0, 1.6],
	]
	_paint(_cones(limbs, 3.0, 0.7), _tones([Color8(30, 28, 46), Color8(48, 46, 68), Color8(72, 70, 94), Color8(106, 106, 130)]), 8.0, 0.4)
	_outline()
	_cap(SNOW, 7, 1.0, 12)
	# Carambanos en las ramas.
	for q in [[30, 100, 16], [40, 102, 24], [50, 106, 12], [36, 74, 11], [120, 98, 18], [132, 90, 13], [152, 82, 24], [162, 84, 14], [172, 85, 18], [84, 50, 13], [156, 62, 10]]:
		_p([Vector2(q[0] - 2.4, q[1]), Vector2(q[0] + 2.4, q[1]), Vector2(q[0] + 0.4, q[1] + q[2])], ICE.slice(2), 1.8)
	_paint(_cones([[Vector2(66, 208), Vector2(134, 208), 5.0, 5.0]], 0.0, 2.2), SNOW, 6.0, 0.3)


# Carro de suministros que no llego, con su bandera azul helada.
func _draw_snow_wagon() -> void:
	_c(Vector2(140, 108), Vector2(146, 8), 2.4, 1.8, WOOD.slice(0, 4))
	_p([Vector2(146, 10), Vector2(108, 14), Vector2(112, 30), Vector2(100, 40), Vector2(114, 52), Vector2(110, 62), Vector2(144, 58)], CLOTHS[2], 6.0, 0.15)
	_c(Vector2(126, 34), Vector2(126, 35), 7.0, 7.0, SNOW.slice(1, 4))
	_c(Vector2(126, 34), Vector2(126, 35), 3.4, 3.4, CLOTHS[2])
	_c(Vector2(36, 104), Vector2(4, 126), 2.6, 2.2, WOOD)
	# Fardos y toldo.
	_paint(_cones([[Vector2(52, 66), Vector2(52, 78), 16.0, 14.0]], 0.0, 0.6), _tones(BONE.slice(0, 3)), 12.0, 0.25)
	_paint(_cones([[Vector2(84, 58), Vector2(86, 78), 19.0, 16.0]], 0.0, 0.6), _tones(WOOD.slice(1)), 13.0, 0.25)
	for y in [60, 72]:
		_d(Vector2(66, y), Vector2(104, y), 0.9, BONE[2])
	_p([Vector2(30, 80), Vector2(136, 72), Vector2(140, 100), Vector2(36, 108)], WOOD, 4.0, 0.3)
	for k in 3:
		_d(Vector2(31, 86 + 7 * k), Vector2(138, 78 + 7 * k), 0.6, WOOD[0])
	_c(Vector2(28, 80), Vector2(140, 72), 2.8, 2.8, WOOD.slice(1), 0.2)
	_wheel(Vector2(112, 108), 20.0)
	# Rueda suelta, medio enterrada.
	_wheel(Vector2(40, 116), 15.0)
	_paint(_cones([[Vector2(18, 129), Vector2(154, 129), 6.0, 5.0], [Vector2(40, 126), Vector2(66, 128), 10.0, 6.0], [Vector2(118, 126), Vector2(144, 128), 9.0, 5.0]], 5.0, 1.8), SNOW, 8.0, 0.3)
	_outline()
	_cap(SNOW, 9, 1.0, 21)
	for k in 9:
		var x := 36.0 + 11.0 * k + 4.0 * _hash(k, 8)
		var y := 107.0 - 0.07 * (x - 36.0)
		if absf(x - 112.0) > 16.0:
			_p([Vector2(x - 2, y), Vector2(x + 2, y), Vector2(x, y + 6 + 9 * _hash(k, 6))], ICE.slice(2), 1.6)


# Cascada helada para apoyar en el borde de una sala.
func _draw_ice_cliff(u: float) -> void:
	_p([Vector2(8, 148), Vector2(14, 70), Vector2(40, 32), Vector2(92, 18), Vector2(150, 12), Vector2(210, 28), Vector2(240, 66), Vector2(248, 148)], COLDSTONE, 22.0, 0.45)
	for k in 26:
		var t := (k + 0.5) / 26.0
		var x := lerpf(20.0, 236.0, t)
		var top := 34.0 + 60.0 * pow(absf(t - 0.5) * 2.0, 2.2) - 10.0 * _hash(k, 5)
		var long := 40.0 + 74.0 * _hash(k, 7) * (1.0 - 0.4 * absf(t - 0.5))
		var half := 4.0 + 5.0 * _hash(k, 9)
		_p([Vector2(x - half, top), Vector2(x + half, top), Vector2(x + half * 0.7, top + long * 0.6), Vector2(x, minf(top + long, 146.0)), Vector2(x - half * 0.7, top + long * 0.6)], ICE.slice(k % 2), half * 0.9, 0.05)
		_d(Vector2(x - half * 0.3, top + 4), Vector2(x - half * 0.2, top + long * 0.55), 0.5, ICE[4])
	for k in 7:
		var x := 28.0 + 33.0 * k
		_shard(Vector2(x, 150), Vector2(x + 14.0 * (_hash(k, 3) - 0.5), 122 - 16 * _hash(k, 4)), 6.0, ICE)
	_paint(_cones([[Vector2(12, 149), Vector2(244, 149), 5.0, 5.0]], 0.0, 2.4), SNOW, 6.0, 0.3)
	_outline()
	_cap(SNOW, 14, 1.0, 31)
	for k in 6:
		var t := fposmod(u + k * 0.19, 1.0)
		if t < 0.5:
			_spark(Vector2(36 + 36 * k, 56 + 40 * _hash(k, 1)), 2 + int(4.0 * sin(PI * t * 2.0)), Color.WHITE, ICE[3])


# Roca partida en caras: luz arriba a la izquierda, sombra a la derecha.
func _draw_boulder() -> void:
	var face := func(pts: Array, tone: int) -> void:
		_p(pts, COLDSTONE.slice(maxi(0, tone - 1), tone + 1), 3.0, 0.3)
	face.call([Vector2(8, 72), Vector2(14, 48), Vector2(30, 38), Vector2(42, 74)], 3)
	face.call([Vector2(30, 38), Vector2(50, 20), Vector2(62, 44), Vector2(56, 74), Vector2(40, 74)], 4)
	face.call([Vector2(50, 20), Vector2(70, 18), Vector2(82, 42), Vector2(62, 46)], 3)
	face.call([Vector2(62, 44), Vector2(82, 40), Vector2(84, 74), Vector2(54, 74)], 2)
	face.call([Vector2(70, 18), Vector2(90, 38), Vector2(101, 72), Vector2(82, 74), Vector2(80, 40)], 1)
	_d(Vector2(36, 52), Vector2(44, 64), 0.6, COLDSTONE[0])
	_d(Vector2(68, 52), Vector2(74, 66), 0.6, COLDSTONE[0])
	_paint(_cones([[Vector2(10, 73), Vector2(98, 73), 4.0, 4.0]], 0.0, 2.0), SNOW, 5.0, 0.3)
	_outline()
	_cap(SNOW, 10, 0.95, 9)
