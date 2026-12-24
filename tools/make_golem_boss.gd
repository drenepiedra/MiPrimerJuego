extends "res://tools/figure_painter.gd"

# Dibuja al Gólem Cristalino: rocas sueltas unidas por energia rosa, con una
# cresta de cristales en la espalda. Mira a la derecha, pies en y = GROUND.
# Ejecutar: godot --headless --path . --script res://tools/make_golem_boss.gd
# y despues tools/build_sprite_frames.gd (alli se repiten las celdas y columnas).

const OUT := "res://assets/enemies/golem/golem.png"
const COLS := 8
const FEET := 66.0

const ROCK: Array[Color] = [Color8(38, 32, 54), Color8(60, 52, 80), Color8(90, 80, 112), Color8(128, 118, 148), Color8(172, 164, 188), Color8(216, 210, 226)]
const BACK: Array[Color] = [Color8(28, 24, 42), Color8(44, 38, 62), Color8(66, 58, 88), Color8(94, 84, 118)]
const LIT: Array[Color] = [Color8(210, 40, 160), Color8(255, 92, 206), Color8(255, 164, 232), Color8(255, 226, 250)]
const SHADE: Array[Color] = [Color8(92, 14, 92), Color8(138, 22, 122), Color8(182, 34, 150), Color8(214, 52, 172)]
const GLOW := Color8(255, 92, 206)
const CORE := Color8(255, 226, 250)
const DARK := Color8(22, 12, 30)


func _initialize() -> void:
	outline = Color8(16, 8, 24)
	line = Color8(24, 16, 36)
	cell = Vector2i(224, 200)
	center = Vector2(112, 108)
	_save_sheet(OUT, _poses(), COLS, _draw_golem)


# 0-5 reposo, 6-13 andar, 14-21 golpe al suelo, 22 golpe recibido, 23-29 muerte.
func _poses() -> Array:
	var base := {"body": Vector2.ZERO, "lean": 0.08, "head": Vector2.ZERO, "tilt": 0.0, "ff": Vector2(18, FEET), "fb": Vector2(-20, FEET),
		"hf": Vector2(42, 36), "hb": Vector2(-42, 34), "glow": 1.0, "crystals": 1.0, "burn": 0.0, "apart": 0.0, "phase": 0.0}
	var out := []
	for i in 6:
		var a := TAU * i / 6.0
		out.append(_merge(base, {"body": Vector2(0, 1.6 * sin(a)), "hf": Vector2(42, 36 + 2.0 * sin(a - 0.8)), "hb": Vector2(-42, 34 + 2.0 * sin(a - 1.2)), "head": Vector2(0, 0.8 * sin(a - 0.5)), "glow": 1.0 + 0.25 * sin(a), "phase": i / 6.0}))
	for i in 8:
		var u := i / 8.0
		var a := TAU * u
		out.append(_merge(base, {"body": Vector2(3, -1.0 + 3.0 * cos(a * 2.0)), "lean": 0.16 + 0.04 * sin(a), "ff": _step(u), "fb": _step(u + 0.5) + Vector2(-4, 0),
			"hf": Vector2(38 - 14.0 * cos(a), 34 - 4.0 * absf(cos(a))), "hb": Vector2(-36 + 14.0 * cos(a), 32), "phase": u}))
	var up_f := [Vector2(44, 10), Vector2(42, -34), Vector2(24, -74), Vector2(20, -80), Vector2(52, 22), Vector2(54, 48), Vector2(54, 50), Vector2(46, 42)]
	var up_b := [Vector2(-44, 10), Vector2(-44, -30), Vector2(-20, -70), Vector2(-18, -76), Vector2(20, 26), Vector2(24, 50), Vector2(24, 52), Vector2(-24, 42)]
	for i in 8:
		out.append(_merge(base, {"body": Vector2([0, -3, -5, -6, 8, 10, 10, 4][i], [2, -2, -6, -7, 8, 14, 14, 6][i]), "lean": [0.0, -0.1, -0.18, -0.2, 0.36, 0.44, 0.42, 0.2][i],
			"head": Vector2([0, 0, -2, -2, 4, 4, 4, 2][i], [0, -2, -4, -4, 2, 4, 4, 2][i]), "hf": up_f[i], "hb": up_b[i], "ff": Vector2(24, FEET), "fb": Vector2(-26, FEET),
			"glow": [1.2, 1.5, 1.9, 2.0, 2.0, 1.6, 1.2, 1.0][i], "crystals": [1.0, 1.05, 1.15, 1.18, 1.12, 1.0, 1.0, 1.0][i], "phase": i / 8.0}))
	out.append(_merge(base, {"body": Vector2(-7, -1), "lean": -0.16, "head": Vector2(-3, 0), "tilt": -0.2, "hf": Vector2(46, 8), "hb": Vector2(-46, 12), "glow": 0.4, "apart": 0.12}))
	for i in 7:
		var t := i / 6.0
		out.append(_merge(base, {"body": Vector2(-2, [2, 12, 24, 32, 36, 36, 36][i]), "lean": [-0.1, 0.1, 0.22, 0.28, 0.3, 0.3, 0.3][i], "head": Vector2(3 + 6 * t, 4 + 14 * t), "tilt": 0.5 * t,
			"hf": Vector2(46 + 6 * t, minf(56.0, 20 + 60 * t)), "hb": Vector2(-46 - 6 * t, minf(56.0, 20 + 60 * t)), "ff": Vector2(24 + 6 * t, FEET), "fb": Vector2(-26 - 6 * t, FEET),
			"glow": [1.8, 1.4, 0.8, 0.0, 0.0, 0.0, 0.0][i], "crystals": [1.1, 1.0, 0.9, 0.8, 0.7, 0.7, 0.7][i], "apart": [0.2, 0.4, 0.7, 0.9, 1.0, 1.0, 1.0][i], "burn": [0.0, 0.0, 0.0, 0.14, 0.32, 0.5, 0.7][i]}))
	return out


func _step(u: float) -> Vector2:
	u = fposmod(u, 1.0)
	if u < 0.55:
		return Vector2(lerpf(28, -16, u / 0.55), FEET)
	var k := (u - 0.55) / 0.45
	return Vector2(lerpf(-16, 28, smoothstep(0.0, 1.0, k)), FEET - 12.0 * sin(PI * k))


func _draw_golem(p: Dictionary) -> void:
	var b := _at(p["body"] + Vector2(0, 6), p["lean"])
	var root := _at(Vector2.ZERO)
	var apart: float = p["apart"]
	_arm(b * Vector2(-30, -34), root * p["hb"], BACK, p, 40)
	_leg(b * Vector2(-13, 22), root * p["fb"], BACK, 60)
	# Cresta de cristales de la espalda.
	for c in [[-34, -34, -2.45, 26, 6.0], [-24, -46, -2.12, 40, 8.0], [-9, -52, -1.8, 50, 9.5], [8, -50, -1.42, 36, 7.5]]:
		_crystal(b, Vector2(c[0], c[1] + 6), c[2], c[3] * p["crystals"], c[4])
	_leg(b * Vector2(14, 22), root * p["ff"], ROCK, 70)
	# Energia que une las rocas del cuerpo.
	_seam(b, [Vector2(-22, -24), Vector2(0, 2), Vector2(20, -24), Vector2(2, 20)], 13.0, p["glow"])
	_rock(b, Vector2(0, 20 + 5 * apart), Vector2(19, 12), 5, ROCK)
	_rock(b, Vector2(-17 - 6 * apart, 2 + 4 * apart), Vector2(15, 16), 11, ROCK)
	_rock(b, Vector2(16 + 5 * apart, 4 + 5 * apart), Vector2(16, 15), 17, ROCK)
	_rock(b, Vector2(-13 - 7 * apart, -26), Vector2(23, 19), 23, ROCK)
	_rock(b, Vector2(17 + 7 * apart, -24 - 2 * apart), Vector2(21, 18), 29, ROCK)
	_crack(b, [Vector2(-24, -30), Vector2(-14, -24), Vector2(-16, -16), Vector2(-6, -10)], p["glow"])
	_crack(b, [Vector2(26, -14), Vector2(18, -20), Vector2(22, -28)], p["glow"])
	_crack(b, [Vector2(-22, 8), Vector2(-14, 4), Vector2(-10, 10)], p["glow"])
	# Nucleo en el pecho.
	_crystal(b, Vector2(3, 1), -PI * 0.5 + 0.1, 22.0, 6.5)
	_crystal(b, Vector2(3, -8), PI * 0.5 + 0.1, 15.0, 5.5)
	if p["glow"] > 0.1:
		_dab(b, Vector2(2.4, -14), Vector2(3.2, -3), 0.8 + 0.5 * p["glow"], CORE)
	_head(b * Transform2D(p["tilt"], Vector2(20, -52) + p["head"]), p)
	_arm(b * Vector2(32, -32), root * p["hf"], ROCK, p, 80)
	# Hombreras de cristal.
	for c in [[-32, -40, -2.2, 22, 6.0], [-40, -32, -2.7, 16, 5.0], [33, -44, -1.0, 22, 6.0], [42, -36, -0.5, 16, 5.0]]:
		_crystal(b, Vector2(c[0], c[1]), c[2], c[3] * p["crystals"], c[4])
	_outline()
	if p["burn"] > 0.0:
		_dissolve(p["burn"], CORE, GLOW)
	elif p["glow"] > 0.1:
		for i in 5:
			var k := fposmod(p["phase"] + i * 0.2, 1.0)
			var at: Vector2 = b * (Vector2([-46, -20, 30, 50, 6][i], -50 - 28.0 * k))
			if k < 0.8:
				_spark(at, 2 if k < 0.35 else 1, CORE, GLOW)


# Piedra irregular: siempre la misma para cada numero.
func _rock(t: Transform2D, at: Vector2, size: Vector2, id: int, ramp: Array[Color]) -> void:
	var pts := []
	for i in 9:
		var k := 0.84 + 0.26 * _hash(i, id)
		pts.append(at + Vector2.from_angle(TAU * (i + 0.5 * _hash(i, id + 1)) / 9.0) * size * k)
	_shape(t, pts, ramp, minf(size.x, size.y) * 0.62, 0.16)
	# Desconchones con luz en el borde.
	for i in 2:
		var q := at + Vector2(_hash(i, id + 2) - 0.5, _hash(i, id + 3) - 0.5) * size * 0.9
		var d := Vector2.from_angle(TAU * _hash(i, id + 4)) * size.x * 0.26
		_dab(t, q, q + d, 0.7, ramp[1])
		_dab(t, q + Vector2(0, 1.4), q + d + Vector2(0, 1.4), 0.5, ramp[ramp.size() - 2])


# Cristal en punta: cara con luz, cara en sombra y filo claro.
func _crystal(t: Transform2D, base: Vector2, angle: float, length: float, width: float) -> void:
	var c := t * Transform2D(angle, base)
	var tip := Vector2(length, 0)
	var waist := length * 0.62
	var lit_up := (c.basis_xform(Vector2(0, -1))).dot(Vector2(-0.5, -0.85)) > 0.0
	var top := [Vector2(-3, 0), Vector2(0, -width * 0.8), Vector2(waist, -width), tip, Vector2(waist, 0)]
	var low := [Vector2(-3, 0), Vector2(0, width * 0.8), Vector2(waist, width), tip, Vector2(waist, 0)]
	_shape(c, top, LIT if lit_up else SHADE, 5.0)
	_shape(c, low, SHADE if lit_up else LIT, 5.0)
	_dab(c, Vector2(2, 0), tip - Vector2(3, 0), 0.5, CORE)


func _seam(t: Transform2D, pts: Array, r: float, glow: float) -> void:
	for q in pts:
		_dab(t, q, q, r, DARK)
		if glow > 0.1:
			_dab(t, q, q, r * 0.62 * minf(glow, 1.3), LIT[0])


func _crack(t: Transform2D, pts: Array, glow: float) -> void:
	for i in pts.size() - 1:
		_dab(t, pts[i], pts[i + 1], 1.3, DARK)
		if glow > 0.1:
			_dab(t, pts[i], pts[i + 1], 0.35 + 0.35 * glow, LIT[1] if glow < 1.5 else LIT[3])


func _head(h: Transform2D, p: Dictionary) -> void:
	_rock(h, Vector2(0, 0), Vector2(15, 13), 37, ROCK)
	_shape(h, [Vector2(-11, -5), Vector2(-4, -8), Vector2(8, -8), Vector2(15, -4), Vector2(14, 0), Vector2(-9, 0)], ROCK, 4.0, 0.1)
	_shape(h, [Vector2(-7, 6), Vector2(12, 5), Vector2(11, 12), Vector2(3, 14), Vector2(-5, 12)], ROCK, 4.0, 0.1)
	_dab(h, Vector2(-5, 5.6), Vector2(11, 4.8), 0.9, DARK)
	for x in [-2.0, 9.0]:
		_dab(h, Vector2(x - 2.8, 0.8), Vector2(x + 2.8, 1.8), 2.6, DARK)
		if p["glow"] > 0.1:
			_dab(h, Vector2(x - 2.2, 1.0), Vector2(x + 2.4, 1.8), 1.2 + 0.4 * p["glow"], GLOW)
			_dab(h, Vector2(x - 0.4, 1.3), Vector2(x + 1.4, 1.5), 0.7, CORE)
	for c in [[-9, -7, -2.3, 15, 4.4], [-1, -10, -1.75, 20, 5.0]]:
		_crystal(h, Vector2(c[0], c[1]), c[2], c[3] * p["crystals"], c[4])


func _arm(from: Vector2, hand: Vector2, ramp: Array[Color], p: Dictionary, id: int) -> void:
	var side := -1.0 if ramp == BACK else 1.0
	var elbow := _joint(from, hand, 34.0, 36.0, -side)
	var world := Transform2D.IDENTITY
	_seam(world, [from.lerp(elbow, 0.55), elbow, elbow.lerp(hand, 0.5)], 6.0, p["glow"])
	_rock(world, from, Vector2(17, 16), id, ramp)
	_rock(world, from.lerp(elbow, 0.7), Vector2(11, 12), id + 1, ramp)
	_rock(world, elbow.lerp(hand, 0.42), Vector2(13, 14), id + 2, ramp)
	# Puño enorme con nudillos.
	_rock(world, hand, Vector2(18, 16), id + 3, ramp)
	for i in 3:
		_rock(world, hand + Vector2(-9 + 9 * i, 10), Vector2(6, 6), id + 4 + i, ramp)
	if ramp == ROCK:
		_crack(world, [hand + Vector2(-9, -6), hand + Vector2(-1, -2), hand + Vector2(3, 5)], p["glow"])
		_crystal(world, elbow + Vector2(4, 0), 0.1 + (elbow - from).angle() * 0.3, 15.0 * p["crystals"], 4.6)


func _leg(from: Vector2, foot: Vector2, ramp: Array[Color], id: int) -> void:
	var world := Transform2D.IDENTITY
	var ankle := foot + Vector2(0, -9)
	var knee := _joint(from, ankle, 20.0, 20.0, 1.0)
	_rock(world, from.lerp(knee, 0.6), Vector2(12, 13), id, ramp)
	_rock(world, knee.lerp(ankle, 0.55), Vector2(12, 13), id + 1, ramp)
	_shape(world, [foot + Vector2(-13, 0), foot + Vector2(-12, -9), foot + Vector2(-3, -14), foot + Vector2(9, -12), foot + Vector2(18, -5), foot + Vector2(18, 0)], ramp, 7.0, 0.16)
	_dab(world, foot + Vector2(6, -1), foot + Vector2(7, -5), 0.6, ramp[0])
	_dab(world, foot + Vector2(12, -1), foot + Vector2(12, -4), 0.6, ramp[0])
