extends "res://tools/figure_painter.gd"

# Dibuja a las criaturas del Campo de las Banderas Rotas:
#  - mastin.png: perro de guerra en los huesos, con barda de samurai
#  - farol.png: farol de papel poseido, con un ojo y la lengua fuera
# Miran a la derecha; el mastin tiene los pies 24 px bajo el centro de la celda.
# Ejecutar: godot --headless --path . --script res://tools/make_field_beasts.gd
# y despues tools/build_sprite_frames.gd (alli se repiten las celdas y columnas).

const OUT := "res://assets/enemies/campo/"
const COLS := 8

const HIDE: Array[Color] = [Color8(26, 22, 34), Color8(44, 38, 52), Color8(68, 58, 72), Color8(98, 86, 98), Color8(138, 124, 130)]
const BONE: Array[Color] = [Color8(104, 90, 88), Color8(152, 138, 124), Color8(204, 192, 168), Color8(242, 234, 212)]
const RUST: Array[Color] = [Color8(62, 24, 28), Color8(98, 38, 36), Color8(140, 58, 46), Color8(188, 92, 62)]
const GOLD: Array[Color] = [Color8(94, 54, 24), Color8(150, 94, 34), Color8(208, 148, 52), Color8(246, 204, 96)]
const WOOD: Array[Color] = [Color8(40, 26, 30), Color8(70, 44, 40), Color8(108, 70, 52), Color8(150, 106, 74)]
const PAPER: Array[Color] = [Color8(120, 44, 40), Color8(176, 72, 48), Color8(224, 118, 62), Color8(250, 172, 92), Color8(255, 218, 144), Color8(255, 244, 204)]
const SPIRIT: Array[Color] = [Color8(28, 70, 150), Color8(52, 130, 214), Color8(110, 208, 255), Color8(206, 244, 255), Color8(255, 255, 255)]
const TONGUE: Array[Color] = [Color8(110, 24, 52), Color8(164, 42, 70), Color8(214, 80, 98), Color8(244, 136, 140)]
const EYE := Color8(96, 206, 255)
const CORE := Color8(226, 248, 255)
const DARK := Color8(16, 10, 20)


func _initialize() -> void:
	outline = Color8(12, 8, 16)
	line = Color8(22, 16, 26)
	cell = Vector2i(128, 96)
	center = Vector2(64, 48)
	var ok := _write_sheet(OUT + "mastin.png", _hound_poses(), COLS, _draw_hound)
	cell = Vector2i(96, 104)
	center = Vector2(48, 50)
	ok = _write_sheet(OUT + "farol.png", _lamp_poses(), COLS, _draw_lamp) and ok
	quit(0 if ok else 1)


# ------------------------------------------------------------------- mastin
# 0-5 reposo, 6-13 carrera, 14-16 se agacha, 17-19 mordisco, 20 golpe, 21-26 muerte.
func _hound_poses() -> Array:
	var base := {"body": Vector2(0, 0), "lean": 0.0, "head": Vector2.ZERO, "tilt": 0.0, "legs": [Vector2(13, 24), Vector2(18, 24), Vector2(-16, 24), Vector2(-11, 24)], "jaw": 0.25, "tail": 0.0, "eyes": 1.0, "burn": 0.0, "phase": 0.0}
	var out := []
	for i in 6:
		var a := TAU * i / 6.0
		out.append(_merge(base, {"body": Vector2(0, 0.8 * sin(a)), "head": Vector2(0, 1.2 * sin(a - 0.6)), "jaw": 0.25 + 0.12 * sin(a), "tail": 0.25 * sin(a), "phase": i / 6.0}))
	for i in 8:
		var u := i / 8.0
		var a := TAU * u
		out.append(_merge(base, {"body": Vector2(2, -3.0 - 4.0 * sin(a)), "lean": 0.12 * cos(a), "head": Vector2(2, 2.0 * cos(a)), "tilt": -0.1 * cos(a), "tail": -0.5 + 0.3 * sin(a), "jaw": 0.5, "phase": u,
			"legs": [_gallop(u, 14), _gallop(u + 0.1, 17), _gallop(u + 0.52, -15), _gallop(u + 0.62, -12)]}))
	for i in 3:
		var t := (i + 1) / 3.0
		out.append(_merge(base, {"body": Vector2(-5 * t, 5 * t), "lean": 0.16 * t, "head": Vector2(-1, 4 * t), "tilt": -0.15 * t, "legs": [Vector2(18, 24), Vector2(23, 24), Vector2(-17, 24), Vector2(-12, 24)], "jaw": 0.25 + 0.4 * t, "eyes": 1.0 + 0.8 * t, "tail": -0.5 * t}))
	for i in 3:
		out.append(_merge(base, {"body": Vector2(5, [-8, -9, 0][i]), "lean": [-0.3, -0.1, 0.16][i], "head": Vector2([4, 6, 4][i], [-2, 0, 3][i]), "legs": [[Vector2(28, 8), Vector2(30, 11), Vector2(-26, 22), Vector2(-24, 24)], [Vector2(31, 10), Vector2(33, 13), Vector2(-29, 13), Vector2(-27, 16)], [Vector2(22, 24), Vector2(25, 24), Vector2(-10, 22), Vector2(-7, 24)]][i], "jaw": [1.2, 1.3, 0.1][i], "eyes": 1.9, "tail": -0.7}))
	out.append(_merge(base, {"body": Vector2(-5, -2), "lean": -0.2, "head": Vector2(-4, -4), "tilt": -0.5, "jaw": 0.9, "eyes": 0.5, "tail": 0.6}))
	for i in 6:
		out.append(_merge(base, {"body": Vector2(0, [4, 10, 13, 13, 13, 13][i]), "lean": [0.05, 0.1, 0.06, 0.05, 0.05, 0.05][i], "head": Vector2(2, [4, 8, 14, 14, 14, 14][i]), "tilt": 0.25, "legs": [Vector2(20, 24), Vector2(26, 24), Vector2(-20, 24), Vector2(-14, 24)], "jaw": 0.4, "eyes": [0.7, 0.4, 0.0, 0.0, 0.0, 0.0][i], "tail": 0.8, "burn": [0.0, 0.0, 0.0, 0.2, 0.44, 0.68][i]}))
	return out


func _gallop(u: float, x: float) -> Vector2:
	u = fposmod(u, 1.0)
	return Vector2(x + 14.0 * cos(TAU * u), 24.0 - 13.0 * maxf(0.0, sin(TAU * u)))


func _draw_hound(p: Dictionary) -> void:
	var b := _at(p["body"], p["lean"])
	var root := _at(Vector2.ZERO)
	var l: Array = p["legs"]
	_hound_leg(b * Vector2(13, 5), root * l[0], true)
	_hound_leg(b * Vector2(-16, 3), root * l[2], false)
	# Cola huesuda.
	var q := Vector2(-21, -5)
	for i in 5:
		var n := q + Vector2.from_angle(PI + 0.5 - p["tail"] - 0.3 * i) * 4.6
		_cone(b, q, n, 2.0 - 0.28 * i, 1.7 - 0.28 * i, HIDE)
		q = n
	# Tronco: pecho hondo, vientre hundido y costillas a la vista.
	_paint(_cones([[b * Vector2(11, -1), b * Vector2(3, -1), 10.5, 9.0], [b * Vector2(3, -2), b * Vector2(-10, -4), 9.0, 5.8], [b * Vector2(-10, -4), b * Vector2(-17, -2), 5.8, 7.6]], 3.0, 0.8), HIDE, 9.0, 0.22)
	for i in 4:
		var x := -5.0 + 4.0 * i
		_cone(b, Vector2(x, -5 - i * 0.4), Vector2(x - 2.0, 4 + i), 1.0, 0.7, BONE)
	for i in 6:
		_cone(b, Vector2(-19 + 5.4 * i, -9 - i * 0.5), Vector2(-21 + 5.4 * i, -13 - i * 0.6), 1.6, 0.4, BONE)
	_hound_leg(b * Vector2(16, 5), root * l[1], true)
	_hound_leg(b * Vector2(-14, 3), root * l[3], false)
	# Barda de laminas sobre el lomo y collar.
	for i in 3:
		var x := 14.0 - 6.0 * i
		_shape(b, [Vector2(x - 5, -12 + i), Vector2(x + 4, -13 + i), Vector2(x + 4.5, -2 + i), Vector2(x, 1 + i), Vector2(x - 5, -2 + i)], RUST, 3.4)
		_dab(b, Vector2(x - 4, -4.0 + i), Vector2(x + 3.6, -4.4 + i), 0.5, GOLD[2])
	var h := b * Transform2D(p["tilt"], Vector2(25, -14) + p["head"])
	_paint(_cones([[b * Vector2(14, -6), h * Vector2(-4, 1), 7.6, 5.6]], 0.0, 1.0), HIDE, 6.6, 0.2)
	_cone(b, Vector2(17, -14), Vector2(22, -2), 2.0, 2.0, GOLD)
	_hound_head(h, p)
	_outline()
	if p["burn"] > 0.0:
		_dissolve(p["burn"], CORE, EYE)


func _hound_leg(from: Vector2, foot: Vector2, front: bool) -> void:
	var paw := foot + Vector2(0, -2)
	var knee := _joint(from, paw, 11.5, 11.5, 1.0 if front else -1.0)
	_paint(_cones([[from, knee, 4.6, 2.6]], 0.0, 0.0), HIDE, 4.0, 0.15)
	_paint(_cones([[knee, paw, 2.1, 1.7]], 0.0, 0.0), HIDE, 2.0, 0.0)
	_paint(_cones([[knee.lerp(paw, 0.35), knee.lerp(paw, 0.8), 2.4, 2.1]], 0.0, 0.0), BONE, 2.0, 0.0)
	_paint(_cones([[paw, paw + Vector2(3.5, 0.6), 2.3, 1.7]], 0.0, 0.0), HIDE, 2.0, 0.0)


# Craneo a medio cubrir, con la mandibula suelta.
func _hound_head(h: Transform2D, p: Dictionary) -> void:
	for x in [-5.0, -1.0]:
		_shape(h, [Vector2(x - 2.5, -4), Vector2(x - 4.5, -13), Vector2(x + 2.5, -5)], HIDE, 2.2)
	var j := h * Transform2D(0.45 * p["jaw"], Vector2(-1, 4))
	_shape(j, [Vector2(-3, -1), Vector2(13, 0), Vector2(14, 2.4), Vector2(4, 4), Vector2(-3, 3)], BONE, 2.4)
	for x in [5, 8.5, 12]:
		_shape(j, [Vector2(x - 1.2, 0.6), Vector2(x + 1.2, 0.6), Vector2(x + 0.3, -3.2)], BONE, 1.0)
	_paint(_cones([[h * Vector2(-1, -1), h * Vector2(1, -1), 7.0, 6.4]], 0.0, 0.8), HIDE, 6.0, 0.2)
	_shape(h, [Vector2(0, -6), Vector2(8, -4), Vector2(17, -1), Vector2(17.5, 2.6), Vector2(8, 4), Vector2(1, 3.4), Vector2(-1, -1)], BONE, 4.0)
	_dab(h, Vector2(15.5, 0), Vector2(16.4, 0), 1.0, DARK)
	for x in [6, 10, 14]:
		_shape(h, [Vector2(x - 1.3, 2.8), Vector2(x + 1.3, 2.8), Vector2(x, 6.6)], BONE, 1.0)
	_dab(h, Vector2(3.4, -2), Vector2(5.4, -1.4), 2.2, DARK)
	if p["eyes"] > 0.1:
		_dab(h, Vector2(3.8 - 1.6 * p["eyes"], -2.4), Vector2(5.2, -1.6), 0.8 + 0.35 * p["eyes"], EYE)
		_dab(h, Vector2(4.8, -1.6), Vector2(4.8, -1.6), 0.6, CORE)


# ------------------------------------------------------------------- farol
# 0-7 flota, 8-11 se hincha, 12-14 escupe, 15 golpe, 16-21 muerte.
func _lamp_poses() -> Array:
	var base := {"at": Vector2.ZERO, "lean": 0.0, "w": 1.0, "h": 1.0, "mouth": 0.3, "tongue": 1.0, "open": 1.0, "glow": 1.0, "burn": 0.0, "phase": 0.0}
	var out := []
	for i in 8:
		var a := TAU * i / 8.0
		out.append(_merge(base, {"at": Vector2(0, 3.0 * sin(a)), "lean": 0.08 * sin(a), "h": 1.0 + 0.04 * cos(a), "phase": i / 8.0, "open": 0.15 if i == 6 else 1.0, "glow": 1.0 + 0.2 * sin(a * 2.0)}))
	for i in 4:
		var t := (i + 1) / 4.0
		out.append(_merge(base, {"at": Vector2(-3 * t, -2 * t), "lean": -0.16 * t, "w": 1.0 + 0.16 * t, "h": 1.0 - 0.06 * t, "mouth": 0.3 + 0.2 * t, "tongue": 1.0 - 0.8 * t, "glow": 1.0 + t, "phase": i / 8.0}))
	for i in 3:
		out.append(_merge(base, {"at": Vector2([4, 3, 1][i], 0), "lean": [0.24, 0.18, 0.08][i], "w": [0.86, 0.92, 1.0][i], "h": [1.16, 1.08, 1.0][i], "mouth": [1.3, 1.1, 0.6][i], "tongue": [0.4, 0.7, 1.0][i], "glow": [2.0, 1.6, 1.2][i], "phase": 0.5 + i / 8.0}))
	out.append(_merge(base, {"at": Vector2(-4, 0), "lean": -0.35, "w": 1.1, "h": 0.88, "mouth": 0.9, "open": 0.2, "glow": 0.6, "phase": 0.4}))
	for i in 6:
		out.append(_merge(base, {"at": Vector2(0, [2, 8, 14, 16, 16, 16][i]), "lean": [0.1, 0.3, 0.5, 0.56, 0.56, 0.56][i], "h": [1.0, 0.8, 0.6, 0.5, 0.46, 0.44][i], "w": [1.0, 1.06, 1.12, 1.16, 1.16, 1.16][i], "mouth": 0.7, "open": [0.6, 0.2, 0.0, 0.0, 0.0, 0.0][i], "glow": [0.8, 0.4, 0.0, 0.0, 0.0, 0.0][i], "phase": i / 6.0, "burn": [0.0, 0.0, 0.1, 0.28, 0.48, 0.7][i]}))
	return out


func _draw_lamp(p: Dictionary) -> void:
	var a: float = TAU * p["phase"]
	var b := _at(p["at"], p["lean"], Vector2(p["w"], p["h"]))
	# Manos de papel que cuelgan y fuego azul debajo.
	for side in [-1.0, 1.0]:
		var hand := Vector2(21 * side, 8 + 2.0 * sin(a + side))
		_cone(b, Vector2(14 * side, 2), hand, 1.6, 2.0, PAPER)
		for k in 3:
			_cone(b, hand, hand + Vector2((k - 1) * 2.4, 5.0), 1.1, 0.5, PAPER)
	if p["glow"] > 0.1:
		for i in 3:
			var long: float = (9.0 + 4.0 * sin(a * 2.0 + i * 2.1)) * minf(1.4, p["glow"])
			_cone(b, Vector2(-5 + 5 * i, 22), Vector2(-6 + 6 * i + 2.0 * sin(a + i), 22 + long), 3.4, 0.4, SPIRIT.slice(0, 4))
	# Cuerpo de papel por anillos, con la vela encendida dentro.
	_paint(_cones([[b * Vector2(0, -7), b * Vector2(0, 7), 16.5, 16.0]], 0.0, 0.0), PAPER, 14.0, 0.08)
	for i in 7:
		var y := -18.0 + 6.0 * i
		var half := 16.0 * sqrt(maxf(0.0, 1.0 - pow(y / 24.0, 2.0)))
		_dab(b, Vector2(-half, y), Vector2(half, y + 0.4), 0.45, PAPER[1])
	# Desgarron por donde se escapa la luz.
	_shape(b, [Vector2(-14, -8), Vector2(-9, -12), Vector2(-10, -6), Vector2(-6, -4), Vector2(-12, -1)], [DARK, WOOD[0], WOOD[1]] as Array[Color], 2.0)
	if p["glow"] > 0.4:
		_dab(b, Vector2(-11, -7), Vector2(-10, -4), 0.8 + 0.4 * p["glow"], SPIRIT[2])
	for y in [-22.0, 21.0]:
		_cone(b, Vector2(-9, y), Vector2(9, y), 2.6, 2.6, WOOD)
		_dab(b, Vector2(-8, y - 0.8), Vector2(8, y - 0.8), 0.5, GOLD[2])
	_cone(b, Vector2(0, -25), Vector2(0, -31), 1.0, 1.0, WOOD)
	_cone(b, Vector2(-3, -32), Vector2(3, -32), 1.0, 1.0, GOLD)
	_lamp_face(b, p, a)
	_outline()
	if p["glow"] > 1.3:
		for i in 4:
			_spark(b * (Vector2.from_angle(a + TAU * i / 4.0) * 27.0), 2, SPIRIT[3], SPIRIT[1])
	if p["burn"] > 0.0:
		_dissolve(p["burn"], PAPER[5], PAPER[2])


func _lamp_face(b: Transform2D, p: Dictionary, a: float) -> void:
	var eye := Vector2(5, -8)
	_dab(b, eye, eye, 7.6, DARK)
	if p["open"] > 0.3:
		_cone(b, eye, eye, 6.4, 6.4, [Color8(170, 176, 190), Color8(218, 224, 228), Color8(248, 250, 246)] as Array[Color])
		var iris := eye + Vector2(1.8, 0.4)
		_dab(b, iris, iris, 3.2, SPIRIT[0])
		_dab(b, iris, iris, 2.4, SPIRIT[2] if p["glow"] < 1.4 else SPIRIT[3])
		_dab(b, iris, iris, 1.1, DARK)
	else:
		_dab(b, eye + Vector2(-5, 1), eye + Vector2(5, 1), 0.9, PAPER[2])
	_shape(b, [eye + Vector2(-8, -8), eye + Vector2(8, -6), eye + Vector2(7, -3), eye + Vector2(-7, -5)], PAPER, 2.0)
	var m: float = 2.0 + 7.0 * p["mouth"]
	_shape(b, [Vector2(-9, 5), Vector2(14, 4), Vector2(12, 5 + m), Vector2(3, 7 + m), Vector2(-6, 5 + m)], [DARK, DARK, Color8(60, 14, 34)] as Array[Color], 2.0)
	for x in [-6, -1, 5, 10]:
		_shape(b, [Vector2(x - 1.6, 4.6), Vector2(x + 1.6, 4.6), Vector2(x, 8.0)], PAPER.slice(3), 1.0)
	var prev := Vector2(4, 7)
	for i in 4:
		var u := (i + 1) / 4.0
		var next := Vector2(4 + 8.0 * u + 2.0 * sin(a - u * 2.5), 7.0 + 17.0 * u * p["tongue"])
		_cone(b, prev, next, 3.4, 3.2 - 1.2 * u, TONGUE)
		prev = next
