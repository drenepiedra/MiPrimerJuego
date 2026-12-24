extends "res://tools/boss_painter.gd"

# Dibuja la hoja del Angel Celestial: serafin con armadura de oro, yelmo sin
# rostro, halo de rayos, cuatro alas de plumas y espada de luz. Mira a la
# izquierda y siempre vuela, asi que no pisa el suelo.
# Ejecutar: godot --headless --path . --script res://tools/make_angel_boss.gd
# y despues tools/build_sprite_frames.gd (alli se repiten la celda y las columnas).

const OUT := "res://assets/enemies/angel/angel.png"
const COLS := 6
const CENTER := Vector2(140, 134)

const FEATHER: Array[Color] = [
	Color8(84, 92, 148), Color8(124, 138, 190), Color8(172, 188, 224),
	Color8(214, 224, 242), Color8(242, 246, 252), Color8(255, 255, 255),
]
const FEATHER_FAR: Array[Color] = [
	Color8(62, 68, 118), Color8(88, 98, 152), Color8(124, 138, 190),
	Color8(166, 180, 218), Color8(200, 212, 236),
]
const ROBE: Array[Color] = [
	Color8(92, 82, 126), Color8(140, 130, 168), Color8(190, 182, 204),
	Color8(226, 220, 228), Color8(246, 242, 240), Color8(255, 253, 246),
]
const GOLD: Array[Color] = [
	Color8(92, 48, 34), Color8(146, 84, 36), Color8(200, 132, 42),
	Color8(238, 182, 66), Color8(254, 222, 118), Color8(255, 246, 196),
]
const BLUE: Array[Color] = [
	Color8(22, 38, 104), Color8(30, 66, 158), Color8(44, 108, 214),
	Color8(86, 160, 244), Color8(156, 212, 255),
]
const HOLY: Array[Color] = [
	Color8(214, 132, 40), Color8(248, 188, 66), Color8(255, 226, 124), Color8(255, 250, 214),
]


func _initialize() -> void:
	cell = Vector2i(280, 256)
	outline = Color8(24, 22, 52)
	line = Color8(58, 56, 104)
	_save_sheet(OUT, _poses(), COLS, _draw_pose)


# ---------------------------------------------------------------------- poses
func _pose(over := {}) -> Dictionary:
	var p := {
		"body": Vector2.ZERO, "lean": -0.08, "head": 0.0, "flap": 0.0, "lag": 0.0,
		# manos y angulo de la espada, relativos al cuerpo
		"sword": Vector2(-31, 2), "blade": 2.35, "hand": Vector2(29, -1),
		"phase": 0.0, "wind": 0.3, "halo": 1.0, "eyes": true, "light": 0.0, "burn": 0.0, "loose": 0.0,
	}
	p.merge(over, true)
	return p


func _poses() -> Array:
	var out := []
	# 0-7 vuelo: bate las alas y el cuerpo sube cuando bajan.
	for i in 8:
		out.append(_pose(_beat(i)))
	# 8-10 alza la espada.
	for i in 3:
		var t: float = [0.35, 0.75, 1.0][i]
		var a := lerpf(2.35, 4.95, t)
		out.append(_pose({
			"sword": Vector2(-31, 2).lerp(Vector2(-27, -53), t) + Vector2(-14, 0) * sin(t * PI), "blade": a,
			"hand": Vector2(29, -1).lerp(Vector2(35, -20), t), "flap": lerpf(0.2, 0.95, t), "lean": lerpf(-0.08, 0.02, t),
			"phase": i / 8.0, "light": t * 0.7, "halo": 1.0 + 0.2 * t, "body": Vector2(0, -2.0 * t),
		}))
	# 11-18 lluvia de espadas: vuela con la espada en alto y encendida.
	for i in 8:
		var b := _beat(i)
		b.merge({
			"sword": Vector2(-27, -53), "blade": 4.95 + 0.04 * sin(TAU * i / 4.0), "hand": Vector2(35, -20),
			"lean": 0.02, "light": 0.85 + 0.15 * sin(TAU * i / 4.0), "halo": 1.22,
		}, true)
		out.append(_pose(b))
	# 19 golpe recibido.
	out.append(_pose({"body": Vector2(6, 1), "lean": 0.2, "head": 0.25, "flap": -0.35, "lag": 0.5, "sword": Vector2(-36, -8), "blade": 2.8, "hand": Vector2(35, -14), "wind": -0.5, "halo": 0.85}))
	# 20-25 muerte: pliega las alas, se apaga y se vuelve luz y plumas.
	out.append(_pose({"body": Vector2(4, 0), "lean": 0.24, "head": 0.3, "flap": 0.5, "lag": 0.6, "sword": Vector2(-37, -12), "blade": 2.9, "hand": Vector2(36, -20), "halo": 0.9}))
	for k in 5:
		var t := k / 4.0
		out.append(_pose({
			"body": Vector2(3, 6 + 12.0 * t), "lean": lerpf(0.12, -0.2, minf(1.0, t * 2.0)), "head": lerpf(0.0, -0.4, minf(1.0, t * 2.0)),
			"flap": lerpf(-0.3, -1.1, t), "lag": 0.2, "sword": Vector2(-25, 12), "blade": 1.75, "hand": Vector2(24, 11),
			"phase": k / 8.0, "halo": [0.7, 0.45, 0.2, 0.0, 0.0][k], "eyes": k < 2, "burn": [0.0, 0.18, 0.36, 0.53, 0.7][k], "loose": 0.2 + 0.8 * t,
		}))
	return out


func _beat(i: int) -> Dictionary:
	var a := TAU * i / 8.0
	return {
		"flap": 0.12 + 0.62 * cos(a), "lag": 0.42 * sin(a), "body": Vector2(0, 3.5 * cos(a + 0.5)),
		"phase": i / 8.0, "wind": 0.3 + 0.12 * sin(a), "hand": Vector2(29, -1 + 1.5 * sin(a)),
	}


# --------------------------------------------------------------------- dibujo
func _draw_pose(p: Dictionary) -> void:
	var b := Transform2D(p["lean"], CENTER + p["body"])
	var head := b * Transform2D(p["head"], Vector2(-3, -36))
	# Alas: lejanas primero, siempre detras del cuerpo.
	_draw_wing(b * Vector2(-7, -16), -1.0, 0.56, 1.25 - 0.35 * p["flap"], p["lag"] * 0.6, FEATHER_FAR)
	_draw_wing(b * Vector2(10, -14), 1.0, 0.6, 1.25 - 0.35 * p["flap"], p["lag"] * 0.6, FEATHER_FAR)
	_draw_wing(b * Vector2(-8, -24), -1.0, 0.9, -0.55 * p["flap"], p["lag"], FEATHER)
	_draw_wing(b * Vector2(11, -23), 1.0, 1.0, -0.55 * p["flap"], p["lag"], FEATHER)
	if p["halo"] > 0.05:
		_draw_halo(head * Vector2(2, -11), p)
	_draw_robe(b, p)
	_draw_arm(b * Vector2(13, -24), b * p["hand"], 1.0)
	_draw_torso(b)
	_draw_sword(b * p["sword"], p["blade"] + p["lean"], p)
	_draw_arm(b * Vector2(-13, -24), b * p["sword"], -1.0)
	_draw_head(head, p)
	_outline()
	if p["light"] > 0.0:
		_draw_light(b * p["sword"], p["blade"] + p["lean"], p)
	if p["burn"] > 0.0:
		_dissolve(p["burn"], HOLY[3], HOLY[1])
	if p["loose"] > 0.0:
		_draw_loose(p)


# Ala: brazo de dos huesos con tres capas de plumas y canto de oro.
# rot gira el ala entera (negativo = arriba); lag retrasa las puntas.
func _draw_wing(at: Vector2, side: float, size: float, rot: float, lag: float, ramp: Array[Color]) -> void:
	var far := ramp == FEATHER_FAR
	var elbow := Vector2(25, 0).rotated(-0.75 + rot) * size
	var wrist := elbow + Vector2(33, 0).rotated(-0.35 + rot + lag * 0.3) * size
	# Remeras: abanico desde la muneca, de la inferior a la superior.
	for i in 9:
		var t := i / 8.0
		var root := elbow.lerp(wrist, 0.45 + 0.55 * t)
		var ang := lerpf(1.62, -0.42, t) + rot + lag * (0.35 + 0.35 * t)
		_feather(at, side, root, ang, lerpf(42, 62, sin(t * PI * 0.62)) * size, 6.0 * size, ramp)
	# Secundarias: cuelgan del antebrazo hacia el cuerpo.
	for i in 6:
		var t := i / 5.0
		var root := Vector2(6, 2).lerp(elbow.lerp(wrist, 0.4), t)
		_feather(at, side, root, lerpf(1.95, 1.5, t) + rot * 0.8 + lag * 0.3, lerpf(26, 40, t) * size, 6.0 * size, ramp)
	# Coberteras cortas.
	for i in 9:
		var t := i / 8.0
		var root := Vector2(5, 0).lerp(elbow, minf(1.0, t * 2.0)).lerp(wrist, maxf(0.0, t * 2.0 - 1.0))
		_feather(at, side, root, lerpf(1.8, 0.35, t) + rot + lag * 0.3, lerpf(16, 25, t) * size, 5.2 * size, ramp)
	# Canto del ala, con placas de oro en las grandes.
	var m := func(v: Vector2) -> Vector2: return at + Vector2(v.x * side, v.y)
	_paint(_cones([[m.call(Vector2.ZERO), m.call(elbow), 5.0 * size, 5.6 * size], [m.call(elbow), m.call(wrist), 5.6 * size, 3.6 * size]], 3.0, 0.0),
		FEATHER_FAR if far else GOLD, 5.0, 0.0)
	if not far:
		_paint(_cones([[m.call(elbow), m.call(elbow * 1.02), 5.6, 4.8]], 0.0, 0.0), BLUE, 5.0, 0.0)


func _feather(at: Vector2, side: float, root: Vector2, ang: float, length: float, width: float, ramp: Array[Color]) -> void:
	var dir := Vector2.from_angle(ang)
	var tip := root + dir * length + dir.orthogonal() * length * 0.1
	var mid := root + dir * length * 0.62
	var pts := []
	for v in [root, mid, tip]:
		pts.append(at + Vector2(v.x * side, v.y))
	_paint(_cones([[pts[0], pts[1], width * 0.55, width], [pts[1], pts[2], width, 1.0]], 0.0, 0.0), ramp, maxf(4.0, width), 0.05)


func _draw_halo(c: Vector2, p: Dictionary) -> void:
	var k: float = p["halo"]
	var radius := 20.0 * minf(1.0, 0.7 + 0.3 * k)
	for i in 16:
		var dir := Vector2.from_angle(TAU * i / 16.0 + 0.1)
		var long: float = (15.0 if i % 2 == 0 else 7.0) * k * (0.92 + 0.12 * sin(TAU * p["phase"] + i))
		_paint(_cones([[c + dir * radius, c + dir * (radius + long), 2.3, 0.3]], 0.0, 0.0), GOLD, 2.4, 0.0)
	for y in range(-28, 29):
		for x in range(-28, 29):
			var d := absf(Vector2(x, y).length() - radius)
			var q := Vector2i(c) + Vector2i(x, y)
			if d < 3.0 and _inside(q):
				_put(q, HOLY[3] if d < 1.0 else (HOLY[2] if d < 2.0 else GOLD[2]))


# Tunica: tiras de tela que ondean y se fundirian en pliegues.
func _draw_robe(b: Transform2D, p: Dictionary) -> void:
	var a: float = TAU * p["phase"]
	for layer in 2:
		for i in (6 if layer == 0 else 5):
			var t := i / (5.0 if layer == 0 else 4.0)
			var wave := sin(a - t * 2.6 + layer) * 3.0
			var x0 := lerpf(-9, 10, t)
			var hem := lerpf(-23, 27, t) + 22.0 * float(p["wind"]) + wave
			var long: float = (68.0 if layer == 0 else 55.0) + [0, 8, 2, 10, 3, 6][i]
			var pts := [Vector2(x0, 2), Vector2(lerpf(x0, hem, 0.42) - 2.0, long * 0.45), Vector2(hem, long)]
			_paint(_cones([[b * pts[0], b * pts[1], 5.0, 8.0], [b * pts[1], b * pts[2], 8.0, 1.6]], 0.0, 0.0),
				([FEATHER_FAR[0], FEATHER_FAR[1], FEATHER_FAR[2], FEATHER_FAR[3]] as Array[Color]) if layer == 0 else ROBE, 8.0, 0.04)
	# Estola azul con remate de oro.
	var sw := sin(a) * 2.0
	var end := Vector2(3.0 + 16.0 * float(p["wind"]) + sw, 57)
	_paint(_cones([[b * Vector2(-2, 0), b * Vector2(-1, 26), 5.0, 5.8], [b * Vector2(-1, 26), b * end, 5.8, 5.4]], 0.0, 0.0), BLUE, 5.5, 0.0)
	_paint(_cones([[b * (end + Vector2(-5, 0)), b * (end + Vector2(5, 0)), 2.4, 2.4], [b * end, b * (end + Vector2(1, 10)), 4.0, 0.4]], 0.0, 0.0), GOLD, 4.0, 0.0)


func _draw_torso(b: Transform2D) -> void:
	_paint(_cones([[b * Vector2(0, -14), b * Vector2(1, 1), 9.0, 8.0]], 0.0, 0.0), ROBE, 9.0, 0.0)
	# Peto.
	_paint(_poly(_smooth(b, [Vector2(-15, -29), Vector2(-3, -31), Vector2(14, -29), Vector2(14, -17), Vector2(8, -6), Vector2(-1, -3), Vector2(-10, -7), Vector2(-15, -18)])), GOLD, 9.0, 0.0)
	_dark(_cones([[b * Vector2(-3, -27), b * Vector2(-2, -6), 0.5, 0.5], [b * Vector2(-13, -16), b * Vector2(-3, -11), 0.5, 0.4], [b * Vector2(-3, -11), b * Vector2(12, -16), 0.4, 0.5]], 0.0, 0.0), GOLD[1])
	# Gema.
	_paint(_cones([[b * Vector2(-3, -20), b * Vector2(-3, -18), 4.2, 3.6]], 0.0, 0.0), BLUE, 3.8, 0.0)
	# Cinturon y faldar de placas.
	for i in 4:
		var x := -10.5 + i * 7.2
		_paint(_cones([[b * Vector2(x, 3), b * Vector2(x * 1.25, 14), 4.6, 2.6]], 0.0, 0.0), GOLD, 4.6, 0.0)
	_paint(_cones([[b * Vector2(-9, 1), b * Vector2(11, 1), 3.6, 3.6]], 0.0, 0.0), GOLD, 3.6, 0.0)


func _draw_arm(shoulder: Vector2, hand: Vector2, side: float) -> void:
	var elbow := _joint(shoulder, hand, 17.0, 17.0, -side)
	_paint(_cones([[shoulder, elbow, 6.2, 5.2]], 0.0, 0.0), ROBE, 6.0, 0.0)
	_paint(_cones([[elbow, hand, 5.8, 4.0]], 0.0, 0.0), GOLD, 5.0, 0.0)
	_paint(_cones([[hand, hand + (hand - elbow).normalized() * 3.0, 4.2, 3.6]], 0.0, 0.0), ROBE, 4.0, 0.0)
	# Hombrera de dos laminas.
	_paint(_cones([[shoulder + Vector2(side * 2, 3), shoulder + Vector2(side * 6, 6), 7.4, 5.0]], 0.0, 0.0), GOLD, 6.5, 0.0)
	_paint(_cones([[shoulder + Vector2(0, -2), shoulder + Vector2(side * 7, -1), 7.4, 4.4]], 0.0, 0.0), GOLD, 6.5, 0.0)


func _draw_sword(hand: Vector2, ang: float, p: Dictionary) -> void:
	var dir := Vector2.from_angle(ang)
	var n := dir.orthogonal()
	var glow: float = p["light"]
	var tip := hand + dir * (62.0 + 6.0 * glow)
	var w := 3.8 + 0.8 * glow
	_dark(_poly(PackedVector2Array([hand + n * w, hand + dir * 48 + n * w * 0.9, tip, hand + dir * 48 - n * w * 0.9, hand - n * w])), HOLY[1])
	_dark(_poly(PackedVector2Array([hand + n * w * 0.62, hand + dir * 46 + n * w * 0.55, tip - dir * 5, hand + dir * 46 - n * w * 0.55, hand - n * w * 0.62])), HOLY[2])
	_dark(_cones([[hand, tip - dir * 12, w * 0.25, w * 0.2]], 0.0, 0.0), HOLY[3])
	_paint(_cones([[hand, hand - dir * 11, 1.9, 1.9], [hand - dir * 12, hand - dir * 12.5, 3.0, 2.6]], 0.0, 0.0), GOLD, 3.0, 0.0)
	_paint(_cones([[hand + dir * 5, hand + dir * 8 + n * 11, 2.8, 1.4], [hand + dir * 5, hand + dir * 8 - n * 11, 2.8, 1.4]], 0.0, 0.0), GOLD, 3.0, 0.0)


# Yelmo: visor oscuro en T con luz dentro y dos aletas de oro.
func _draw_head(h: Transform2D, p: Dictionary) -> void:
	_paint(_cones([[h * Vector2(2, 1), h * Vector2(1, -5), 6.0, 6.0]], 0.0, 0.0), GOLD, 5.0, 0.0)
	_paint(_cones([[h * Vector2(9, -14), h * Vector2(18, -27), 4.0, 0.5], [h * Vector2(9, -11), h * Vector2(20, -19), 3.4, 0.5]], 0.0, 0.0), GOLD, 3.6, 0.0)
	_paint(_poly(_smooth(h, [Vector2(-10, -18), Vector2(-4, -25), Vector2(5, -24), Vector2(11, -16), Vector2(11, -6), Vector2(5, 1), Vector2(-4, 5), Vector2(-9, 0), Vector2(-12, -9)])), ROBE, 9.0, 0.0)
	# Diadema.
	_paint(_cones([[h * Vector2(-12, -15), h * Vector2(-4, -17), 2.4, 2.4], [h * Vector2(-4, -17), h * Vector2(11, -14), 2.4, 2.2], [h * Vector2(-5, -18), h * Vector2(-6, -29), 3.0, 0.5]], 0.0, 0.0), GOLD, 3.0, 0.0)
	# Visor.
	_dark(_poly(PackedVector2Array([h * Vector2(-13, -11), h * Vector2(-5, -9), h * Vector2(5, -12), h * Vector2(4, -7), h * Vector2(-3, -5), h * Vector2(-4, 3), h * Vector2(-6, 3), h * Vector2(-7, -5), h * Vector2(-12, -7)])), outline)
	if p["eyes"]:
		_dark(_cones([[h * Vector2(-11, -9), h * Vector2(-8, -7.5), 0.9, 1.1], [h * Vector2(-2, -7.5), h * Vector2(3, -9.5), 1.1, 0.9]], 0.0, 0.0), HOLY[2] if p["light"] < 0.3 else HOLY[3])


# Destellos que suben por la espada encendida.
func _draw_light(hand: Vector2, ang: float, p: Dictionary) -> void:
	var dir := Vector2.from_angle(ang)
	_spark(hand + dir * 64.0, int(5.0 + 7.0 * p["light"]), HOLY[3], HOLY[1])
	for i in 6:
		var u := fposmod(p["phase"] * 2.0 + _hash(i, 3), 1.0)
		var off := (_hash(i, 9) - 0.5) * 26.0
		_spark(hand + dir * (70.0 * u) + dir.orthogonal() * off, 2 if u < 0.6 else 1, HOLY[3], HOLY[1])


# Plumas y motas que se sueltan al morir.
func _draw_loose(p: Dictionary) -> void:
	var t: float = p["loose"]
	for i in 12:
		var dir := Vector2.from_angle(TAU * i / 12.0 + _hash(i, 2))
		var at := CENTER + dir * Vector2(1.2, 0.8) * lerpf(24, 92, t) * (0.6 + 0.5 * _hash(i, 4)) + Vector2(4.0 * sin(t * 7.0 + i), 16.0 * t)
		if i % 3 == 2:
			_spark(at + Vector2(0, -50.0 * t), 3, HOLY[3], HOLY[1])
		else:
			_feather(at, 1.0, Vector2.ZERO, i + t * 2.5, 13.0, 3.2, FEATHER)
