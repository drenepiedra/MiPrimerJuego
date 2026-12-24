extends "res://tools/figure_painter.gd"

# Dibuja a las criaturas del Campo de las Banderas Rotas:
#  - mastin.png: perro de guerra en los huesos, con barda de samurai
# Miran a la derecha; el mastin tiene los pies 24 px bajo el centro de la celda.
# Ejecutar: godot --headless --path . --script res://tools/make_field_beasts.gd
# y despues tools/build_sprite_frames.gd (alli se repiten las celdas y columnas).

const OUT := "res://assets/enemies/campo/"
const COLS := 8

const HIDE: Array[Color] = [Color8(26, 22, 34), Color8(44, 38, 52), Color8(68, 58, 72), Color8(98, 86, 98), Color8(138, 124, 130)]
const BONE: Array[Color] = [Color8(104, 90, 88), Color8(152, 138, 124), Color8(204, 192, 168), Color8(242, 234, 212)]
const RUST: Array[Color] = [Color8(62, 24, 28), Color8(98, 38, 36), Color8(140, 58, 46), Color8(188, 92, 62)]
const GOLD: Array[Color] = [Color8(94, 54, 24), Color8(150, 94, 34), Color8(208, 148, 52), Color8(246, 204, 96)]
const EYE := Color8(96, 206, 255)
const CORE := Color8(226, 248, 255)
const DARK := Color8(16, 10, 20)


func _initialize() -> void:
	outline = Color8(12, 8, 16)
	line = Color8(22, 16, 26)
	cell = Vector2i(128, 96)
	center = Vector2(64, 48)
	var ok := _write_sheet(OUT + "mastin.png", _hound_poses(), COLS, _draw_hound)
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
