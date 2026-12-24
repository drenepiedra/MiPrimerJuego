extends "res://tools/figure_painter.gd"

# Dibuja a los enemigos normales de la torre: cieno.png, trasgo.png,
# cultista.png y murcielago.png en assets/enemies/torre/. Miran a la derecha y
# tienen los pies 24 px por debajo del centro de la celda (FEET_Y de enemy.gd).
# La daga y el baculo son rigidos: siempre la misma forma, girada.
# Ejecutar: godot --headless --path . --script res://tools/make_tower_enemies.gd
# y despues tools/build_sprite_frames.gd (alli se repiten las celdas y columnas).

const OUT := "res://assets/enemies/torre/"
const COLS := 8
const CELL := 112
const GROUND := 80.0

const PURPLE: Array[Color] = [Color8(44, 18, 62), Color8(74, 30, 98), Color8(112, 44, 138), Color8(156, 66, 172), Color8(204, 104, 200)]
const SLIME: Array[Color] = [Color8(18, 48, 40), Color8(26, 86, 52), Color8(46, 138, 58), Color8(98, 194, 62), Color8(182, 240, 92), Color8(236, 255, 176)]
const SKIN: Array[Color] = [Color8(28, 56, 40), Color8(44, 88, 48), Color8(72, 128, 56), Color8(112, 168, 68), Color8(166, 208, 96)]
const LEATHER: Array[Color] = [Color8(46, 28, 30), Color8(78, 48, 40), Color8(116, 74, 50), Color8(160, 110, 68)]
const STEEL: Array[Color] = [Color8(84, 94, 116), Color8(142, 154, 174), Color8(206, 216, 226), Color8(252, 254, 255)]
const BONE: Array[Color] = [Color8(98, 84, 88), Color8(150, 134, 124), Color8(204, 190, 166), Color8(242, 234, 212)]
const WOOD: Array[Color] = [Color8(52, 32, 32), Color8(88, 56, 44), Color8(128, 86, 58), Color8(172, 124, 82)]
const FUR: Array[Color] = [Color8(38, 20, 48), Color8(62, 32, 70), Color8(94, 46, 92), Color8(134, 68, 114), Color8(182, 102, 140)]
const WING: Array[Color] = [Color8(48, 22, 66), Color8(72, 32, 92), Color8(104, 46, 120), Color8(146, 68, 150)]
const GOLD: Array[Color] = [Color8(98, 58, 26), Color8(158, 100, 36), Color8(214, 156, 56), Color8(250, 214, 110)]
const ARCANE: Array[Color] = [Color8(74, 32, 150), Color8(126, 64, 226), Color8(184, 126, 255), Color8(230, 204, 255), Color8(255, 255, 255)]
const DARK := Color8(20, 10, 28)
const RED := Color8(255, 74, 84)
const AMBER := Color8(255, 196, 64)


func _initialize() -> void:
	outline = Color8(14, 8, 20)
	line = Color8(26, 14, 34)
	cell = Vector2i(CELL, CELL)
	center = Vector2(CELL, CELL) * 0.5
	DirAccess.make_dir_recursive_absolute(OUT)
	var ok := _write_sheet(OUT + "cieno.png", _slime_poses(), COLS, _draw_slime)
	ok = _write_sheet(OUT + "trasgo.png", _goblin_poses(), COLS, _draw_goblin) and ok
	ok = _write_sheet(OUT + "cultista.png", _mage_poses(), COLS, _draw_mage) and ok
	ok = _write_sheet(OUT + "murcielago.png", _bat_poses(), COLS, _draw_bat) and ok
	quit(0 if ok else 1)


# ------------------------------------------------------------------- cieno
# 0-5 reposo, 6-13 saltitos, 14-16 se encoge, 17-19 salta, 20 golpe, 21-25 muerte.
func _slime_poses() -> Array:
	var base := {"w": 1.0, "h": 1.0, "lift": 0.0, "phase": 0.0, "look": 0.0, "open": 1.0, "mouth": 0.35, "lean": 0.0, "burn": 0.0}
	var out := []
	for i in 6:
		var a := TAU * i / 6.0
		out.append(_merge(base, {"w": 1.0 + 0.04 * sin(a), "h": 1.0 - 0.05 * sin(a), "phase": i / 6.0, "open": 0.1 if i == 4 else 1.0}))
	for i in 8:
		var h: float = [0.8, 0.94, 1.14, 1.12, 1.04, 1.06, 0.84, 0.76][i]
		out.append(_merge(base, {"w": 2.0 - h - 0.02, "h": h, "lift": [0, 2, 9, 13, 12, 6, 0, 0][i], "phase": i / 8.0, "lean": [0.0, 0.1, 0.14, 0.08, 0.0, -0.06, 0.0, 0.0][i], "look": 1.0}))
	for i in 3:
		var t := (i + 1) / 3.0
		out.append(_merge(base, {"w": 1.0 + 0.24 * t, "h": 1.0 - 0.36 * t, "phase": 0.1 * i, "look": 2.0, "mouth": 0.35 + 0.3 * t, "lean": -0.08 * t}))
	for i in 3:
		out.append(_merge(base, {"w": [0.82, 0.88, 1.24][i], "h": [1.24, 1.14, 0.7][i], "lift": [10, 14, 0][i], "phase": 0.3 + 0.2 * i, "look": 2.0, "mouth": 1.0, "lean": [0.24, 0.16, 0.0][i]}))
	out.append(_merge(base, {"w": 1.14, "h": 0.86, "phase": 0.4, "look": -2.0, "open": 0.35, "mouth": 0.9, "lean": -0.16}))
	for i in 5:
		out.append(_merge(base, {"w": [1.2, 1.36, 1.5, 1.6, 1.6][i], "h": [0.74, 0.5, 0.32, 0.22, 0.2][i], "phase": 0.2 * i, "open": [0.6, 0.3, 0.0, 0.0, 0.0][i], "mouth": 0.4, "burn": [0.0, 0.0, 0.16, 0.42, 0.66][i]}))
	return out


func _draw_slime(p: Dictionary) -> void:
	var w: float = p["w"]
	var h: float = p["h"]
	var a: float = TAU * p["phase"]
	var foot := Vector2(0, GROUND - center.y - p["lift"])
	var b := Transform2D(p["lean"], Vector2(w, h), 0.0, center + foot)
	# Cuerpo de baba verde, ancho abajo.
	var blobs := []
	for k in [[-19, -7, 8.0], [19, -7, 8.0], [-10, -9, 10.0], [10, -9, 10.0], [0, -18, 15.0], [0, -26, 13.0]]:
		blobs.append([b * Vector2(k[0], k[1]), b * Vector2(k[0], k[1]), k[2] * lerpf(1.0, minf(w, h), 0.5), k[2] * lerpf(1.0, minf(w, h), 0.5)])
	var body := _cones(blobs, 9.0, 0.0)
	_paint(body, SLIME, 13.0, 0.0)
	# Manto morado que escurre por encima.
	var hood := [Vector2(-22, -12 + sin(a)), Vector2(-24, -24), Vector2(-15, -38), Vector2(0, -44), Vector2(14, -39), Vector2(23, -26), Vector2(22, -13 - sin(a)),
		Vector2(17, -20), Vector2(12, -26 + sin(a + 1.0)), Vector2(5, -28), Vector2(-3, -28), Vector2(-7, -21), Vector2(-11, -14 + 1.5 * sin(a + 2.0)), Vector2(-16, -20)]
	_curve(b, hood, PURPLE, 9.0, 0.1)
	for s in [[-13, -33, 2.6], [-5, -39, 2.0], [12, -34, 2.2], [-19, -23, 1.8]]:
		_dab(b, Vector2(s[0], s[1]), Vector2(s[0], s[1]), s[2], PURPLE[1])
		_dab(b, Vector2(s[0] - 0.8, s[1] - 0.8), Vector2(s[0] - 0.8, s[1] - 0.8), s[2] - 1.3, PURPLE[4])
	if h > 0.4:
		_slime_face(b, p)
	# Burbujas y gotas de baba.
	for i in 4:
		var k := fposmod(p["phase"] + i * 0.27, 1.0)
		var x: float = [-15, 14, -4, 20][i]
		_cone(b, Vector2(x, -5 - 6.0 * k), Vector2(x, -5 - 6.0 * k), 1.0 + 1.6 * sin(PI * k), 1.0 + 1.6 * sin(PI * k), [SLIME[3], SLIME[4], SLIME[5], SLIME[5]] as Array[Color])
	if p["lift"] > 4.0:
		for i in 3:
			_cone(_at(foot + Vector2([-12, 2, 11][i], 5 + [3, 6, 2][i] * 0.8)), Vector2.ZERO, Vector2(0, -4), 1.8, 0.6, SLIME)
	_outline()
	for i in 3:
		var k := fposmod(p["phase"] + i / 3.0, 1.0)
		var at := b * Vector2([-20, 6, 21][i], -34 - 16.0 * k)
		if _inside(Vector2i(at)) and h > 0.5:
			_img.set_pixelv(Vector2i(at), SLIME[4])
			_img.set_pixelv(Vector2i(at) + Vector2i(1, 0), SLIME[3])
	if p["burn"] > 0.0:
		_dissolve(p["burn"], SLIME[5], SLIME[3])


func _slime_face(b: Transform2D, p: Dictionary) -> void:
	var eye := Vector2(4, -23)
	_dab(b, eye, eye, 9.4, DARK)
	if p["open"] > 0.2:
		_cone(b, eye, eye, 8.2, 8.2, [Color8(164, 190, 96), Color8(214, 232, 140), Color8(244, 252, 204), Color8(255, 255, 240)] as Array[Color])
		var iris := eye + Vector2(1.4 + p["look"], 0.6)
		_dab(b, iris, iris, 4.6, SLIME[1])
		_dab(b, iris, iris, 3.8, SLIME[3])
		_dab(b, iris + Vector2(0, -1.6), iris + Vector2(0, 1.6), 1.6, DARK)
		_dab(b, iris + Vector2(-2, -2.4), iris + Vector2(-2, -2.4), 0.9, Color.WHITE)
	if p["open"] < 0.9:
		_shape(b, [eye + Vector2(-10, -9), eye + Vector2(10, -9), eye + Vector2(10, 1), eye + Vector2(0, 3), eye + Vector2(-10, 1)], PURPLE, 4.0)
	# Parpado siempre un poco caido: mirada de mal humor.
	_shape(b, [eye + Vector2(-10, -10), eye + Vector2(9, -10), eye + Vector2(9.5, -3.5), eye + Vector2(0, -5.5), eye + Vector2(-10, -6)], PURPLE, 3.0)
	var m: float = 2.0 + 5.5 * p["mouth"]
	_shape(b, [Vector2(-8, -11), Vector2(16, -11), Vector2(13, -11 + m), Vector2(4, -10 + m * 1.2), Vector2(-5, -11 + m)], [DARK, DARK, Color8(46, 14, 44)] as Array[Color], 2.0)
	for x in [-5, 1, 7, 12]:
		_shape(b, [Vector2(x - 1.8, -11.5), Vector2(x + 1.8, -11.5), Vector2(x, -7.5)], BONE, 1.2)


# ------------------------------------------------------------------- trasgo
# 0-5 reposo, 6-13 correr, 14-16 arma el golpe, 17-20 tajo, 21 golpe, 22-27 muerte.
func _goblin_poses() -> Array:
	var base := {"hip": Vector2(0, 11), "lean": 0.12, "tilt": 0.0, "ff": Vector2(6, 24), "fb": Vector2(-7, 24), "hand": Vector2(16, 5), "ang": -0.75, "off": Vector2(-12, 8), "ear": 0.0, "wind": 0.0, "mouth": 0.3, "eyes": 1.0, "burn": 0.0, "phase": 0.0}
	var out := []
	for i in 6:
		var a := TAU * i / 6.0
		out.append(_merge(base, {"hip": Vector2(0, 11 + 0.9 * sin(a)), "hand": Vector2(16, 5 + 1.2 * sin(a - 0.7)), "off": Vector2(-12, 8 + sin(a - 1.0)), "ear": 0.08 * sin(a), "wind": 0.15 * sin(a), "phase": i / 6.0}))
	for i in 8:
		var u := i / 8.0
		out.append(_merge(base, {"hip": Vector2(2, 9.5 + 1.8 * cos(TAU * u * 2.0)), "lean": 0.34, "tilt": -0.16, "ff": _run_step(u), "fb": _run_step(u + 0.5),
			"hand": Vector2(12 + 6.0 * sin(TAU * u), 6), "ang": -0.35, "off": Vector2(-10 - 6.0 * sin(TAU * u), 4), "ear": -0.32 + 0.1 * sin(TAU * u * 2.0), "wind": 1.0 + 0.2 * sin(TAU * u * 2.0), "phase": u}))
	for i in 3:
		var t := (i + 1) / 3.0
		out.append(_merge(base, {"hip": Vector2(-3 * t, 11 + 2 * t), "lean": 0.12 - 0.3 * t, "ff": Vector2(10, 24), "fb": Vector2(-10, 24), "hand": Vector2(16, 5).lerp(Vector2(-9, -20), t), "ang": lerpf(-0.75, -2.5, t), "off": Vector2(-12, 8).lerp(Vector2(13, 2), t), "ear": 0.2 * t, "mouth": 0.3 + 0.6 * t, "eyes": 1.0 + 0.4 * t}))
	for i in 4:
		out.append(_merge(base, {"hip": Vector2([5, 6, 6, 3][i], 12), "lean": [0.42, 0.48, 0.44, 0.24][i], "tilt": -0.2, "ff": Vector2(15, 24), "fb": Vector2(-13, 24), "hand": Vector2([24, 25, 20, 17][i], [-6, 7, 13, 9][i]), "ang": [-0.55, 0.5, 1.15, 0.2][i], "off": Vector2(-15, 0), "ear": -0.3, "wind": [1.3, 1.0, 0.6, 0.3][i], "mouth": 1.0, "eyes": 1.5}))
	out.append(_merge(base, {"hip": Vector2(-4, 10), "lean": -0.34, "tilt": -0.24, "hand": Vector2(15, -8), "ang": -1.6, "off": Vector2(-15, -4), "ear": 0.4, "wind": -0.7, "mouth": 0.9, "eyes": 0.4}))
	for i in 6:
		out.append(_merge(base, {"hip": Vector2(-4, [13, 17, 20, 20, 20, 20][i]), "lean": [-0.3, 0.1, 0.75, 1.1, 1.1, 1.1][i], "tilt": [-0.2, 0.2, 0.3, 0.3, 0.3, 0.3][i], "ff": Vector2(8, 24), "fb": Vector2(-14, 24), "hand": Vector2([14, 17, 20, 22, 22, 22][i], [2, 14, 20, 21, 21, 21][i]), "ang": 0.05, "off": Vector2(-10, 18), "ear": 0.4, "mouth": 0.5, "eyes": [0.6, 0.4, 0.0, 0.0, 0.0, 0.0][i], "burn": [0.0, 0.0, 0.0, 0.2, 0.44, 0.68][i]}))
	return out


func _run_step(u: float) -> Vector2:
	u = fposmod(u, 1.0)
	if u < 0.45:
		return Vector2(lerpf(12, -12, u / 0.45), 24)
	var k := (u - 0.45) / 0.55
	return Vector2(lerpf(-12, 12, smoothstep(0.0, 1.0, k)), 24 - 9.0 * sin(PI * k))


func _draw_goblin(p: Dictionary) -> void:
	var b := _at(p["hip"], p["lean"])
	var root := _at(Vector2.ZERO)
	var a: float = TAU * p["phase"]
	var wind: float = p["wind"]
	_goblin_leg(b * Vector2(-4, 0), root * p["fb"])
	_goblin_arm(b * Vector2(-7, -13), root * p["off"])
	# Capa corta hecha jirones, detras.
	for i in 4:
		var x := -9.0 + 4.0 * i
		_cone(b, Vector2(x * 0.6, -16), Vector2(x - 6.0 - 9.0 * wind, 4.0 - 3.0 * absf(wind) + sin(a * 2.0 + i)), 4.4, 1.0, PURPLE, 0.1)
	_goblin_leg(b * Vector2(4, 0), root * p["ff"])
	_shape(b, [Vector2(-8, -16), Vector2(7, -16), Vector2(9, -6), Vector2(7, 3), Vector2(-7, 3), Vector2(-9, -6)], LEATHER, 5.0, 0.1)
	_dab(b, Vector2(-7, -14), Vector2(6, -3), 1.0, LEATHER[0])
	_cone(b, Vector2(-8, 1), Vector2(8, 1), 1.7, 1.7, WOOD)
	_cone(b, Vector2(2, 1), Vector2(2, 1), 2.2, 2.2, GOLD)
	for i in 3:
		_cone(b, Vector2(-5 + 5 * i, 3), Vector2(-6 + 6 * i - 2.0 * wind, 8 + i % 2), 2.4, 0.8, LEATHER)
	_goblin_head(b * Transform2D(p["tilt"], Vector2(3, -24)), p)
	# Daga curva y brazo delantero.
	var hand: Vector2 = root * p["hand"]
	var w := Transform2D(p["ang"], hand)
	_curve(w, [Vector2(4, -2.6), Vector2(13, -4.4), Vector2(22, -3.4), Vector2(29, 1.6), Vector2(20, 1.6), Vector2(12, 1.8), Vector2(4, 2.4)], STEEL, 2.6)
	_dab(w, Vector2(6, -0.4), Vector2(21, -1.2), 0.5, STEEL[0])
	_cone(w, Vector2(3.4, -4), Vector2(3.4, 4), 1.3, 1.3, GOLD)
	_cone(w, Vector2(-4, 0), Vector2(2.5, 0), 1.5, 1.5, WOOD)
	_goblin_arm(b * Vector2(6, -13), hand)
	_outline()
	if p["burn"] > 0.0:
		_dissolve(p["burn"], Color8(236, 204, 255), PURPLE[4])


func _goblin_leg(from: Vector2, foot: Vector2) -> void:
	var knee := _joint(from, foot, 7.5, 7.5, 1.0)
	_paint(_cones([[from, knee, 3.8, 3.0]], 0.0, 0.0), PURPLE, 3.6, 0.0)
	_paint(_cones([[knee, foot + Vector2(0, -2), 2.8, 2.4]], 0.0, 0.0), SKIN, 2.6, 0.0)
	_paint(_cones([[foot + Vector2(-1.5, -2), foot + Vector2(5, -1), 2.9, 2.0]], 0.0, 0.0), LEATHER, 2.6, 0.0)


func _goblin_arm(from: Vector2, hand: Vector2) -> void:
	var to := from + (hand - from).limit_length(25.0)
	var elbow := _joint(from, to, 12.5, 12.5, -1.0)
	_paint(_cones([[from, elbow, 3.2, 2.5]], 0.0, 0.0), SKIN, 2.8, 0.0)
	_paint(_cones([[elbow, hand, 2.4, 2.0]], 0.0, 0.0), SKIN, 2.2, 0.0)
	_paint(_cones([[elbow.lerp(hand, 0.45), elbow.lerp(hand, 0.8), 2.9, 2.7]], 0.0, 0.0), LEATHER, 2.4, 0.0)
	_paint(_cones([[hand, hand, 3.0, 3.0]], 0.0, 0.0), SKIN, 2.6, 0.0)


func _goblin_head(h: Transform2D, p: Dictionary) -> void:
	# Oreja de atras, cabeza ancha, nariz ganchuda y capucha.
	_ear(h * Transform2D(PI + 0.35 + p["ear"], Vector2(-8, -1)), -1.0)
	_paint(_cones([[h * Vector2(-2, -2), h * Vector2(4, 0), 11.0, 10.5], [h * Vector2(4, 4), h * Vector2(8, 6), 7.0, 5.0]], 4.0, 0.0), SKIN, 9.0, 0.0)
	var m: float = p["mouth"]
	_shape(h, [Vector2(0, 5.5), Vector2(13, 4.5), Vector2(11.5, 6 + 4 * m), Vector2(5, 7.5 + 4.5 * m), Vector2(1, 6.5 + 2 * m)], [DARK, DARK, Color8(92, 24, 40)] as Array[Color], 2.0)
	for q in [[2.5, 5.2, 3.0], [6.0, 5.0, 2.2], [10.5, 4.8, 3.0]]:
		_shape(h, [Vector2(q[0] - 1.3, q[1]), Vector2(q[0] + 1.3, q[1]), Vector2(q[0], q[1] + q[2])], BONE, 1.0)
	for x in [1.5, 9.5]:
		_dab(h, Vector2(x - 1.4, -2.4), Vector2(x + 1.8, -1.6), 2.0, DARK)
		if p["eyes"] > 0.1:
			_dab(h, Vector2(x - 0.8, -2.0), Vector2(x + 1.4, -1.6), 0.6 + 0.7 * minf(1.0, p["eyes"]), AMBER)
			_dab(h, Vector2(x + 0.8, -1.8), Vector2(x + 0.8, -1.8), 0.6, RED if p["eyes"] > 1.2 else DARK)
	_cone(h, Vector2(6, -1), Vector2(12.5, 3), 2.0, 2.5, SKIN)
	_dab(h, Vector2(-1.5, -5.4), Vector2(3.5, -3.6), 1.0, SKIN[0])
	_dab(h, Vector2(8, -3.8), Vector2(12, -5.2), 1.0, SKIN[0])
	var w: float = p["wind"]
	_curve(h, [Vector2(13, -6), Vector2(7, -13), Vector2(-3, -16), Vector2(-13 - 3 * w, -13), Vector2(-19 - 6 * w, -5), Vector2(-13, 4), Vector2(-9, 8), Vector2(-6, 1), Vector2(-3, -5), Vector2(4, -7)], PURPLE, 6.0, 0.08)
	_dab(h, Vector2(-4, -5), Vector2(11, -7.2), 0.6, PURPLE[4])
	_ear(h * Transform2D(-2.62 - p["ear"], Vector2(-5, 1)), 1.0)


func _ear(t: Transform2D, side: float) -> void:
	_curve(t, [Vector2(0, -4), Vector2(9, -6), Vector2(23, -2 * side), Vector2(10, 4), Vector2(0, 4)], SKIN, 3.0)
	_dab(t, Vector2(5, -0.6), Vector2(14, -0.8), 1.0, SKIN[0])
	_cone(t, Vector2(13, 3), Vector2(13, 4.5), 1.0, 1.0, GOLD)


# ------------------------------------------------------------------ cultista
# 0-5 reposo, 6-11 se desliza, 12-17 conjuro, 18 golpe, 19-24 muerte.
func _mage_poses() -> Array:
	var base := {"body": Vector2(0, 0), "lean": 0.04, "tilt": 0.0, "staff": Vector2(19, 3), "ang": -PI * 0.5 + 0.06, "off": Vector2(-9, 5), "orb": 5.0, "wind": 0.0, "eyes": 1.0, "burn": 0.0, "phase": 0.0, "drop": 0.0}
	var out := []
	for i in 6:
		var a := TAU * i / 6.0
		out.append(_merge(base, {"body": Vector2(0, sin(a)), "staff": Vector2(19, 3 + sin(a - 0.6)), "orb": 5.0 + 0.6 * sin(a * 2.0), "wind": 0.12 * sin(a), "phase": i / 6.0}))
	for i in 6:
		var a := TAU * i / 6.0
		out.append(_merge(base, {"body": Vector2(2, 1.5 * sin(a) - 1.0), "lean": 0.2, "staff": Vector2(21, 2 + sin(a)), "ang": -PI * 0.5 + 0.26, "wind": 1.0 + 0.15 * sin(a), "phase": i / 6.0}))
	for i in 6:
		out.append(_merge(base, {"body": Vector2([0, -2, -3, 4, 4, 2][i], [0, -1, -2, 0, 0, 0][i]), "lean": [0.0, -0.1, -0.14, 0.22, 0.2, 0.1][i], "tilt": [0.0, -0.1, -0.16, 0.05, 0.05, 0.0][i], "staff": Vector2([17, 14, 13, 24, 23, 20][i], [-2, -7, -9, -3, -1, 2][i]), "ang": -PI * 0.5 + [0.0, -0.16, -0.22, 0.62, 0.5, 0.2][i], "off": Vector2([-10, -16, -18, -16, -14, -10][i], [0, -12, -16, -4, 0, 4][i]), "orb": [6.0, 7.5, 9.0, 8.0, 5.5, 5.0][i], "wind": [0.0, -0.4, -0.6, 1.2, 0.8, 0.3][i], "eyes": [1.0, 1.3, 1.6, 1.6, 1.3, 1.0][i], "phase": i / 6.0}))
	out.append(_merge(base, {"body": Vector2(-4, 0), "lean": -0.26, "tilt": -0.2, "staff": Vector2(15, -2), "ang": -PI * 0.5 - 0.3, "off": Vector2(-16, -8), "orb": 3.0, "wind": -0.8, "eyes": 0.5, "phase": 0.4}))
	for i in 6:
		out.append(_merge(base, {"body": Vector2(-2, [2, 7, 13, 17, 18, 18][i]), "lean": [-0.15, 0.05, 0.12, 0.16, 0.16, 0.16][i], "tilt": [-0.2, 0.25, 0.4, 0.5, 0.5, 0.5][i], "staff": Vector2([17, 20, 23, 24, 24, 24][i], [2, 8, 14, 19, 20, 20][i]), "ang": -PI * 0.5 + [0.1, 0.5, 1.0, 1.4, 1.5, 1.5][i], "off": Vector2(-12, 10), "orb": [6.0, 4.0, 2.0, 0.0, 0.0, 0.0][i], "drop": [0.0, 0.2, 0.5, 0.7, 0.75, 0.75][i], "eyes": [0.8, 0.5, 0.2, 0.0, 0.0, 0.0][i], "burn": [0.0, 0.0, 0.1, 0.26, 0.46, 0.68][i], "phase": i / 6.0}))
	return out


func _draw_mage(p: Dictionary) -> void:
	var b := _at(p["body"], p["lean"])
	var a: float = TAU * p["phase"]
	var wind: float = p["wind"]
	var fall: float = 1.0 - p["drop"]
	var staff := Transform2D(p["ang"], center + p["staff"])
	_mage_sleeve(b * Vector2(-7, -14), center + p["off"] + Vector2(p["body"]))
	# Tunica en tiras largas; la del centro va encima.
	for k in [0, 5, 1, 4, 2, 3]:
		var t: float = k / 5.0
		var x := lerpf(-7, 7, t)
		var hem := lerpf(-17, 16, t) - 9.0 * wind + 1.6 * sin(a - t * 3.0)
		var long: float = (24.0 + [-1, 1, 0, 1, 0, -2][k]) * maxf(fall, 0.3) - 3.0 * absf(wind) * (1.0 - t)
		_paint(_cones([[b * Vector2(x, -13), b * Vector2(lerpf(x, hem, 0.45), 4 * fall), 5.4, 6.0], [b * Vector2(lerpf(x, hem, 0.45), 4 * fall), b * Vector2(hem, long - 3.0), 6.0, 3.6]], 0.0, 0.0), PURPLE, 5.6, 0.1)
		_dab(b, Vector2(hem - 2.0, long - 2.6), Vector2(hem + 2.0, long - 2.6), 0.9, GOLD[2 if k % 2 else 3])
	# Estola con runas encendidas.
	_shape(b, [Vector2(-1, -13), Vector2(6, -13), Vector2(8 - 3 * wind, 12 * fall), Vector2(4 - 3 * wind, 16 * fall), Vector2(0 - 3 * wind, 12 * fall)], [DARK, Color8(46, 24, 70), Color8(66, 34, 96)] as Array[Color], 3.0)
	for i in 3:
		var lit: Color = ARCANE[2 if fposmod(p["phase"] * 3.0 - i, 3.0) < 1.6 else 1]
		var at := Vector2(3.2 - wind * i * 0.8, (-8.0 + 7.5 * i) * fall)
		_dab(b, at + Vector2(-1.5, 0), at + Vector2(1.5, 0), 0.6, lit)
		_dab(b, at + Vector2(0, -2), at + Vector2(0, 2), 0.5, lit)
	_cone(b, Vector2(-9, -16), Vector2(9, -16), 4.6, 4.4, PURPLE, 0.08)
	_cone(b, Vector2(3, -13.5), Vector2(3, -13.5), 2.4, 2.4, GOLD)
	_mage_head(b * Transform2D(p["tilt"], Vector2(2, -25)), p)
	# Baculo: vara nudosa con garra que sujeta el orbe.
	_cone(staff, Vector2(-26 * maxf(fall, 0.7), 0), Vector2(24, 0), 1.5, 1.7, WOOD, 0.2)
	for s in [-1.0, 1.0]:
		_cone(staff, Vector2(23, 0), Vector2(28, 5.5 * s), 1.7, 1.3, GOLD)
		_cone(staff, Vector2(28, 5.5 * s), Vector2(35, 4.6 * s), 1.3, 0.5, GOLD)
	_mage_sleeve(b * Vector2(7, -14), staff.origin)
	_outline()
	if p["orb"] > 0.5:
		var at := staff * Vector2(31, 0)
		_orb(at, p["orb"], ARCANE, p["phase"])
		if p["orb"] > 7.0:
			for i in 4:
				_spark(at + Vector2.from_angle(a + TAU * i / 4.0) * (p["orb"] + 3.0), 1, ARCANE[4], ARCANE[2])
	if p["burn"] > 0.0:
		_dissolve(p["burn"], ARCANE[3], ARCANE[1])


func _mage_sleeve(from: Vector2, hand: Vector2) -> void:
	var to := from + (hand - from).limit_length(22.0)
	var elbow := _joint(from, to, 11.0, 11.5, -1.0)
	_paint(_cones([[to.lerp(hand, 0.5), hand, 2.2, 2.6]], 0.0, 0.0), BONE, 2.4, 0.0)
	_paint(_cones([[from, elbow, 4.2, 4.2], [elbow, elbow.lerp(to, 0.75), 4.2, 5.6]], 0.0, 0.0), PURPLE, 4.6, 0.08)


func _mage_head(h: Transform2D, p: Dictionary) -> void:
	_curve(h, [Vector2(13, -1), Vector2(9, -11), Vector2(1, -17), Vector2(-9, -18 - p["wind"]), Vector2(-15 - 3.0 * p["wind"], -11), Vector2(-12, 0), Vector2(-9, 10), Vector2(3, 13), Vector2(11, 8)], PURPLE, 8.0, 0.08)
	_curve(h, [Vector2(11.5, -1), Vector2(7, -9), Vector2(0, -9), Vector2(-4, 0), Vector2(0, 9), Vector2(8, 9)], [DARK, DARK, Color8(34, 16, 46)] as Array[Color], 3.0)
	# Mascara de hueso.
	_curve(h, [Vector2(10, -4), Vector2(5, -7), Vector2(0, -4), Vector2(0, 3), Vector2(4, 8.5), Vector2(8, 7), Vector2(10.5, 2)], BONE, 4.5)
	for x in [2.4, 7.8]:
		_dab(h, Vector2(x, -0.8), Vector2(x + 0.4, 0.4), 1.7, DARK)
		if p["eyes"] > 0.1:
			_dab(h, Vector2(x + 0.3, -0.2), Vector2(x + 0.3, -0.2), 0.5 + 0.5 * p["eyes"], ARCANE[2 if p["eyes"] < 1.2 else 3])
	_dab(h, Vector2(5.4, 2.6), Vector2(5.4, 3.4), 0.6, DARK)
	for x in [3.6, 5.4, 7.2]:
		_dab(h, Vector2(x, 5.6), Vector2(x, 6.8), 0.45, BONE[0])
	_dab(h, Vector2(5.2, -5.6), Vector2(5.6, -3.0), 0.6, RED)


# --------------------------------------------------------------- murcielago
# 0-7 vuelo, 8-9 se recoge, 10-12 picado, 13 golpe, 14-18 muerte.
func _bat_poses() -> Array:
	var base := {"body": Vector2.ZERO, "lean": 0.12, "flap": 0.0, "fold": 0.0, "ear": 0.0, "mouth": 0.4, "eyes": 1.0, "burn": 0.0}
	var out := []
	for i in 8:
		var a := TAU * i / 8.0
		out.append(_merge(base, {"body": Vector2(0, 4.0 * sin(a)), "flap": cos(a), "fold": maxf(0.0, -sin(a)) * 0.45, "ear": 0.12 * sin(a)}))
	for i in 2:
		out.append(_merge(base, {"body": Vector2(-2 - 2 * i, -3 - 3 * i), "lean": -0.3 - 0.15 * i, "flap": 1.0, "fold": 0.15 + 0.1 * i, "mouth": 1.0, "eyes": 1.5}))
	for i in 3:
		out.append(_merge(base, {"body": Vector2(3, 1), "lean": 0.62, "flap": [0.5, 0.35, 0.45][i], "fold": [0.75, 0.85, 0.78][i], "ear": -0.35, "mouth": 1.0, "eyes": 1.6}))
	out.append(_merge(base, {"body": Vector2(-4, 0), "lean": -0.5, "flap": -0.6, "fold": 0.3, "ear": 0.3, "mouth": 0.9, "eyes": 0.4}))
	for i in 5:
		out.append(_merge(base, {"body": Vector2(-2, [2, 9, 16, 18, 18][i]), "lean": [0.6, 1.2, 1.7, 1.8, 1.8][i], "flap": [0.9, 0.7, -0.2, -0.3, -0.3][i], "fold": [0.4, 0.6, 0.5, 0.5, 0.5][i], "mouth": 0.6, "eyes": [0.5, 0.2, 0.0, 0.0, 0.0][i], "burn": [0.0, 0.0, 0.18, 0.42, 0.68][i]}))
	return out


func _draw_bat(p: Dictionary) -> void:
	var b := _at(p["body"], p["lean"])
	_bat_wing(b * Transform2D(0.0, Vector2(-4, -5)), -1.0, p, true)
	_bat_wing(b * Transform2D(0.0, Vector2(4, -5)), 1.0, p, false)
	for x in [-3, 3]:
		_cone(b, Vector2(x, 9), Vector2(x - 1, 14), 1.4, 0.9, FUR)
	_paint(_cones([[b * Vector2(0, -3), b * Vector2(0, 5), 8.0, 6.0], [b * Vector2(0, 5), b * Vector2(0, 10), 6.0, 2.5]], 3.0, 1.4), FUR, 7.0, 0.25)
	_cone(b, Vector2(1, 0), Vector2(1, 5), 4.0, 3.0, [FUR[2], FUR[3], FUR[4], FUR[4]] as Array[Color], 0.3)
	var h := b * Transform2D(-0.6 * float(p["lean"]), Vector2(2, -10))
	for s in [-1.0, 1.0]:
		var e := h * Transform2D(0.38 * s + p["ear"], Vector2(4.6 * s - 0.5, -4))
		_shape(e, [Vector2(-4, 2), Vector2(-3.4, -8), Vector2(1.2 * s, -15), Vector2(3.4, -7), Vector2(4, 2)], FUR, 3.4)
		_shape(e, [Vector2(-1.8, 0), Vector2(-1.4, -6), Vector2(0.8 * s, -10.5), Vector2(1.6, -5), Vector2(1.8, 0)], [Color8(112, 40, 88), Color8(178, 70, 122), Color8(226, 112, 150)] as Array[Color], 2.0)
	_paint(_cones([[h * Vector2(-1, -1), h * Vector2(2, 0), 7.6, 7.0]], 0.0, 1.0), FUR, 7.0, 0.2)
	_cone(h, Vector2(3, 2), Vector2(5, 2.4), 3.6, 3.0, FUR)
	_dab(h, Vector2(5.4, 0.2), Vector2(6.6, 0.2), 0.9, DARK)
	var m: float = p["mouth"]
	_shape(h, [Vector2(-0.5, 3), Vector2(8.5, 3), Vector2(7, 4 + 3.6 * m), Vector2(3, 4.4 + 4 * m), Vector2(0.5, 4 + 2 * m)], [DARK, DARK, Color8(120, 24, 52)] as Array[Color], 2.0)
	for x in [1.2, 6.8]:
		_shape(h, [Vector2(x - 1.1, 3), Vector2(x + 1.1, 3), Vector2(x, 6.6)], BONE, 1.0)
	for x in [-1.0, 5.2]:
		_dab(h, Vector2(x - 1.2, -3.0), Vector2(x + 1.0, -2.0), 1.6, DARK)
		if p["eyes"] > 0.1:
			_dab(h, Vector2(x - 0.6, -2.6), Vector2(x + 0.6, -2.1), 0.5 + 0.55 * p["eyes"], RED)
			_dab(h, Vector2(x + 0.2, -2.5), Vector2(x + 0.2, -2.5), 0.4, Color8(255, 226, 200))
	_outline()
	if p["burn"] > 0.0:
		_dissolve(p["burn"], Color8(255, 190, 230), FUR[3])


# Ala con dedos de hueso y membrana festoneada entre ellos.
func _bat_wing(t: Transform2D, side: float, p: Dictionary, far: bool) -> void:
	var up: float = p["flap"]
	var fold: float = p["fold"]
	var wrist := Vector2(side * lerpf(18, 9, fold), lerpf(3, -19, up * 0.5 + 0.5))
	var tips := []
	for i in 4:
		var spread := i / 3.0
		var ang := lerpf(-0.25, 1.75, spread) - up * lerpf(0.75, 0.2, spread) + fold * 0.7
		var long := lerpf(25, 17, spread) * lerpf(1.0, 0.72, fold)
		tips.append(wrist + Vector2(cos(ang) * side, sin(ang)) * long)
	var edge := [Vector2(0, -2), wrist]
	for i in 4:
		edge.append(tips[i])
		var next: Vector2 = tips[i + 1] if i < 3 else Vector2(side * 2, 9)
		edge.append((tips[i] + next) * 0.5 * 0.82 + wrist * 0.18)
	edge.append(Vector2(side * 2, 9))
	var skin: Array[Color] = WING.slice(0, 3) if far else WING
	_shape(t, edge, skin, 6.0, 0.12)
	for tip in tips:
		_cone(t, wrist, tip, 1.2, 0.5, FUR)
	_cone(t, Vector2(0, -2), wrist, 2.6, 1.8, FUR, 0.15)
	_cone(t, wrist, wrist + Vector2(side * 1.5, -5), 1.3, 0.4, BONE)
