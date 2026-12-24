extends "res://tools/figure_painter.gd"

# Dibuja a las criaturas del Campo de las Banderas Rotas:
#  - mastin.png: perro de guerra, lanudo y oscuro, con vendas y correas sueltas
# Miran a la derecha; el mastin tiene los pies 24 px bajo el centro de la celda.
# Ejecutar: godot --headless --path . --script res://tools/make_field_beasts.gd
# y despues tools/build_sprite_frames.gd (alli se repiten las celdas y columnas).

const OUT := "res://assets/enemies/campo/"
const COLS := 8

const HIDE: Array[Color] = [Color8(38, 26, 28), Color8(58, 42, 42), Color8(82, 61, 58), Color8(110, 84, 77), Color8(146, 114, 102)]
const FAR_HIDE: Array[Color] = [Color8(26, 17, 20), Color8(40, 27, 28), Color8(56, 39, 38)]  # patas del otro lado
const WRAP: Array[Color] = [Color8(22, 24, 46), Color8(36, 41, 70), Color8(58, 66, 100), Color8(92, 102, 138)]
const BONE: Array[Color] = [Color8(152, 138, 124), Color8(204, 192, 168), Color8(242, 234, 212)]
const GUMS: Array[Color] = [Color8(70, 18, 28), Color8(126, 36, 42), Color8(178, 66, 62)]
const EYE := Color8(255, 158, 42)
const CORE := Color8(255, 236, 150)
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
	var a: float = TAU * p["phase"]
	_hound_leg(b * Vector2(13, 5), root * l[0], true, FAR_HIDE)
	_hound_leg(b * Vector2(-16, 3), root * l[2], false, FAR_HIDE)
	# Cola gruesa y deshilachada, en alto.
	var q := Vector2(-20, -6)
	for i in 6:
		var n := q + Vector2.from_angle(PI + 0.62 - p["tail"] - (0.16 - 0.1 * sin(a)) * i) * 4.8
		_paint(_cones([[b * q, b * n, 3.4 - 0.36 * i, 3.1 - 0.36 * i]], 0.0, 0.9), HIDE, 3.0, 0.3)
		if i % 2:
			_cone(b, n, n + Vector2(-1, 4), 1.4, 0.4, HIDE)
		q = n
	# Tronco lanudo: cruz alta, pecho hondo y grupa caida.
	_paint(_cones([[b * Vector2(13, -3), b * Vector2(4, -3), 11.0, 9.6], [b * Vector2(4, -3), b * Vector2(-10, -4), 9.6, 7.0], [b * Vector2(-10, -4), b * Vector2(-17, -3), 7.0, 8.2]], 3.0, 1.4), HIDE, 9.0, 0.4)
	for i in 5:
		_cone(b, Vector2(15 - 7 * i, -11 + i), Vector2(10 - 7 * i, -16 + i * 1.4), 2.4, 0.4, HIDE)
	for i in 4:
		_cone(b, Vector2(12 - 6 * i, 5 - i), Vector2(10 - 6 * i, 10 - i), 2.0, 0.4, HIDE)
	# Vendas y correas que le cruzan el cuerpo, con los cabos colgando.
	for i in 5:
		var x := 12.0 - 7.0 * i
		var high := 9.6 - 0.9 * i
		_cone(b, Vector2(x + 2.5, -4 - high), Vector2(x - 0.5, -4), 1.5, 1.7, WRAP)
		_cone(b, Vector2(x - 0.5, -4), Vector2(x + (2.0 if i % 2 else -2.5), -4 + high), 1.7, 1.4, WRAP)
	for i in 3:
		var top := Vector2(9 - 11 * i, 5 - i)
		_cone(b, top, top + Vector2(1.6 * sin(a + i * 2.0) - 2.0, 7 + 2 * (i % 2)), 1.0, 0.5, WRAP)
	_hound_leg(b * Vector2(16, 5), root * l[1], true, HIDE)
	_hound_leg(b * Vector2(-14, 3), root * l[3], false, HIDE)
	var h := b * Transform2D(p["tilt"] + 0.12, Vector2(26, -9) + p["head"])
	_paint(_cones([[b * Vector2(13, -6), h * Vector2(-4, 0), 9.4, 7.0]], 0.0, 1.5), HIDE, 7.0, 0.4)
	_cone(b, Vector2(17, -14), Vector2(21, 2), 1.8, 1.8, WRAP)
	_hound_head(h, p)
	_outline()
	if p["burn"] > 0.0:
		_dissolve(p["burn"], CORE, EYE)


func _hound_leg(from: Vector2, foot: Vector2, front: bool, ramp: Array[Color]) -> void:
	var paw := foot + Vector2(0, -2)
	var knee := _joint(from, paw, 12.0, 12.0, 1.0 if front else -1.0)
	_paint(_cones([[from, knee, 5.8, 3.4]], 0.0, 0.7), ramp, 4.6, 0.3)
	_paint(_cones([[knee, paw, 3.0, 2.3]], 0.0, 0.3), ramp, 2.8, 0.2)
	for u in [0.35, 0.62]:
		var at := knee.lerp(paw, u)
		var across := (paw - knee).normalized().orthogonal() * 2.8
		_paint(_cones([[at - across, at + across, 0.9, 0.9]], 0.0, 0.0), WRAP, 1.2, 0.0)
	_paint(_cones([[paw, paw + Vector2(4.5, 0.4), 2.9, 2.2]], 0.0, 0.0), ramp, 2.4, 0.0)
	for i in 2:
		_dark(_cones([[paw + Vector2(5 + 1.8 * i, 1.6), paw + Vector2(6.4 + 1.8 * i, 2.2), 0.5, 0.4]], 0.0, 0.0), BONE[1])


# Cabeza ancha y baja, orejas echadas atras y la boca llena de dientes.
func _hound_head(h: Transform2D, p: Dictionary) -> void:
	var j := h * Transform2D(0.5 * p["jaw"], Vector2(0, 4))
	_shape(j, [Vector2(-3, -2), Vector2(12, -0.6), Vector2(13, 2), Vector2(5, 4), Vector2(-3, 4)], HIDE, 2.4, 0.2)
	_dab(j, Vector2(3, -0.6), Vector2(11, 0.0), 0.9, GUMS[1])
	for x in [6.0, 8.8, 11.4]:
		_shape(j, [Vector2(x - 1.1, 0.4), Vector2(x + 1.1, 0.4), Vector2(x + 0.2, -3.0)], BONE, 1.0)
	_paint(_cones([[h * Vector2(-2, -1), h * Vector2(3, -1), 8.0, 6.6]], 0.0, 1.0), HIDE, 6.0, 0.3)
	_shape(h, [Vector2(1, -6), Vector2(8, -4.4), Vector2(16, -2.6), Vector2(17, 1.6), Vector2(9, 3.8), Vector2(1, 4)], HIDE, 4.0, 0.15)
	_dab(h, Vector2(15, -1.8), Vector2(16.6, -1.2), 1.4, DARK)
	_dab(h, Vector2(5, 3.4), Vector2(14, 2.2), 0.6, GUMS[0])
	for x in [7.0, 10.0, 13.4]:
		_shape(h, [Vector2(x - 1.2, 2.4), Vector2(x + 1.2, 2.4), Vector2(x, 6.0)], BONE, 1.0)
	for x in [-6.0, -1.5]:
		_shape(h, [Vector2(x + 4, -6), Vector2(x - 7, -10), Vector2(x - 2, -2.5)], HIDE, 2.0, 0.2)
	_cone(h, Vector2(-3, -8), Vector2(1, 5), 1.3, 1.3, WRAP)
	_dab(h, Vector2(3.0, -3.6), Vector2(6.4, -1.8), 1.7, DARK)
	if p["eyes"] > 0.1:
		_dab(h, Vector2(4.6 - 1.4 * p["eyes"], -2.8), Vector2(5.6, -2.0), 0.7 + 0.35 * p["eyes"], EYE)
		_dab(h, Vector2(5.0, -2.2), Vector2(5.0, -2.2), 0.6, CORE)
