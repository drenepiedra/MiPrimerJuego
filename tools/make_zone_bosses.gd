extends "res://tools/zone_painter.gd"

# Jefes de las zonas nuevas, mirando a la derecha:
#  - madre_seda: mitad mujer, mitad araña, con mascara blanca y kimono rojo
#  - maestro_yunque: oni gigante con un horno en la barriga y un mazo al rojo
#  - dama_nieve: señora de blanco que flota, con el pelo hasta el suelo
# Ejecutar: godot --headless --path . --script res://tools/make_zone_bosses.gd
# (con "-- dama_nieve" al final solo se rehace esa), importar y build_zone_frames.gd.

const CHITIN: Array[Color] = [Color8(20, 14, 32), Color8(36, 25, 52), Color8(56, 40, 76), Color8(84, 63, 108), Color8(124, 100, 146), Color8(172, 150, 186)]
const BLOOD: Array[Color] = [Color8(78, 12, 30), Color8(128, 22, 40), Color8(180, 40, 50), Color8(224, 78, 68), Color8(252, 146, 116)]
const HAIR: Array[Color] = [Color8(14, 12, 24), Color8(26, 23, 40), Color8(42, 38, 62), Color8(70, 64, 94)]
const SKIN: Array[Color] = [Color8(120, 104, 124), Color8(176, 160, 170), Color8(220, 208, 208), Color8(246, 238, 232)]
const ONI: Array[Color] = [Color8(66, 16, 30), Color8(108, 28, 36), Color8(152, 46, 42), Color8(194, 74, 54), Color8(228, 116, 78), Color8(250, 170, 120)]
const MANE: Array[Color] = [Color8(86, 78, 92), Color8(132, 124, 134), Color8(184, 176, 176), Color8(228, 222, 212)]
const PANTS: Array[Color] = [Color8(26, 24, 40), Color8(42, 40, 62), Color8(62, 60, 88), Color8(92, 90, 120)]
const LEATHER: Array[Color] = [Color8(38, 24, 26), Color8(62, 40, 38), Color8(92, 62, 50), Color8(130, 92, 68)]
const ROBE: Array[Color] = [Color8(74, 92, 146), Color8(118, 142, 190), Color8(170, 192, 224), Color8(214, 228, 244), Color8(250, 253, 255)]
const INDIGO: Array[Color] = [Color8(14, 18, 46), Color8(24, 34, 76), Color8(38, 56, 112), Color8(62, 90, 156), Color8(104, 142, 200)]


func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(Sheets.DIR))
	outline = Color8(12, 8, 16)
	line = Color8(24, 14, 28)
	var ok := _make("madre_seda", Vector2(176, 178), _mother_poses(), _draw_mother)
	ok = _make("maestro_yunque", Vector2(168, 196), _master_poses(), _draw_master) and ok
	ok = _make("dama_nieve", Vector2(144, 168), _lady_poses(), _draw_lady) and ok
	quit(0 if ok else 1)


# Se deshace al morir; los primeros fotogramas aun aguanta.
func _ashes(i: int) -> float:
	return [0.0, 0.0, 0.0, 0.0, 0.16, 0.34, 0.52, 0.72][i]


# ------------------------------------------------------------ MADRE DE SEDA
func _mother_poses() -> Dictionary:
	var base := {"at": Vector2(0, 0), "lean": 0.0, "torso": 0.05, "tilt": 0.0, "hand_f": Vector2(38, 2), "hand_b": Vector2(20, 14), "step": -1.0, "front": 0.0, "stab": 0.0, "spread": 1.0, "curl": 0.0, "eyes": 1.0, "threads": 0.0, "wind": 0.0, "phase": 0.0, "burn": 0.0}
	return {
		"idle": _loop(base, 6, func(u, _i): return {"at": Vector2(0, 2.0 * sin(TAU * u)), "torso": 0.05 + 0.02 * sin(TAU * u), "hand_f": Vector2(38, 2 + 3 * sin(TAU * u - 0.8)), "hand_b": Vector2(20, 14 + 3 * sin(TAU * u)), "phase": u}),
		"walk": _loop(base, 8, func(u, _i): return {"at": Vector2(0, -2.0 + 2.0 * sin(TAU * u * 2.0)), "step": u, "torso": 0.14, "wind": 0.7, "phase": u}),
		"windup": _to(base, 3, func(t, _i): return {"at": Vector2(-10 * t, -4 * t), "lean": -0.2 * t, "torso": -0.1 * t, "front": t, "hand_f": Vector2(38, 2).lerp(Vector2(30, -26), t), "eyes": 1.0 + t, "phase": 0.1 * t}),
		"stab": [
			_merge(base, {"at": Vector2(10, 2), "lean": 0.1, "torso": 0.3, "stab": 1.0, "hand_f": Vector2(46, 14), "eyes": 2.0, "wind": 1.2}),
			_merge(base, {"at": Vector2(14, 5), "lean": 0.14, "torso": 0.36, "stab": 1.0, "hand_f": Vector2(46, 18), "eyes": 2.0, "wind": 1.0}),
			_merge(base, {"at": Vector2(9, 3), "lean": 0.08, "torso": 0.2, "stab": 0.7, "eyes": 1.4, "wind": 0.4})],
		"raise": _to(base, 4, func(t, i): return {"at": Vector2(-2 * t, -6 * t), "torso": -0.06 * t, "tilt": -0.2 * t, "hand_f": Vector2(38, 2).lerp(Vector2(38, -58), minf(1.0, t * 1.4)), "hand_b": Vector2(20, 14).lerp(Vector2(-22, -56), minf(1.0, t * 1.4)), "threads": t, "eyes": 1.0 + t, "phase": i / 4.0}),
		"throw": [
			_merge(base, {"at": Vector2(6, 0), "torso": 0.3, "hand_f": Vector2(56, -16), "hand_b": Vector2(50, -2), "threads": 0.6, "eyes": 2.0, "wind": 1.0}),
			_merge(base, {"at": Vector2(4, 0), "torso": 0.2, "hand_f": Vector2(52, -8), "hand_b": Vector2(42, 4), "eyes": 1.5, "wind": 0.5})],
		"crouch": _to(base, 2, func(t, _i): return {"at": Vector2(-3, 18 * t), "torso": 0.22 * t, "spread": 1.0 + 0.1 * t, "eyes": 1.0 + t, "hand_f": Vector2(34, 16), "hand_b": Vector2(16, 20)}),
		"leap": [_merge(base, {"at": Vector2(0, -20), "torso": -0.1, "curl": -0.7, "spread": 0.8, "hand_f": Vector2(30, -40), "hand_b": Vector2(-14, -40), "eyes": 2.0}), _merge(base, {"at": Vector2(0, -14), "torso": 0.16, "curl": -0.45, "spread": 1.12, "hand_f": Vector2(42, -28), "hand_b": Vector2(-24, -30), "eyes": 2.0})],
		"hit": [_merge(base, {"at": Vector2(-7, -3), "lean": -0.06, "torso": -0.26, "tilt": -0.3, "hand_f": Vector2(32, -14), "wind": -0.8, "eyes": 0.5})],
		"dead": _to(base, 8, func(t, i): return {"at": Vector2(0, [-6, 8, 22, 30, 32, 32, 32, 32][i]), "torso": [-0.3, 0.1, 0.4, 0.62, 0.7, 0.7, 0.7, 0.7][i], "tilt": 0.5 * t, "hand_f": [Vector2(34, -40), Vector2(40, -6), Vector2(40, 22), Vector2(42, 30), Vector2(42, 32), Vector2(42, 32), Vector2(42, 32), Vector2(42, 32)][i], "hand_b": Vector2(20, 26), "curl": clampf((i - 1) / 3.0, 0.0, 0.85), "eyes": maxf(0.0, 1.4 - 0.5 * i), "burn": _ashes(i), "phase": 0.3}),
	}


const LEG_X := [92.0, 60.0, -34.0, -78.0]

func _mother_leg(b: Transform2D, i: int, near: bool, p: Dictionary) -> void:
	var from := b * Vector2(20 - 9.0 * i, 8 if near else 0)
	var x: float = LEG_X[i] * p["spread"] - (0.0 if near else 12.0)
	var floor_y := 86.0 if near else 68.0
	var foot := Vector2(x, floor_y)
	if p["step"] >= 0.0:
		foot = _step(p["step"] + (i % 2) * 0.5 + (0.0 if near else 0.5), 17.0, 20.0, floor_y) + Vector2(x, 0)
	if i == 0:
		# Las patas de delante se alzan y luego se clavan.
		foot = foot.lerp(Vector2(96 if near else 72, -46 if near else -56), p["front"])
		foot = foot.lerp(Vector2(138 if near else 118, 82 if near else 66), p["stab"])
	var curl: float = p["curl"]
	if curl > 0.0:
		foot = foot.lerp(Vector2(12 - 12 * i, 62), curl)
	elif curl < 0.0:
		foot += Vector2(x * 0.12, 62.0 * curl)
	var to: Vector2 = center + foot
	var bend := -62.0 if near else -54.0
	if i == 0:
		bend += 30.0 * p["front"]
	var knee := from.lerp(to, 0.45) + Vector2(signf(x) * 12.0, bend + 40.0 * maxf(0.0, curl))
	var ankle := knee.lerp(to, 0.62) + Vector2(signf(x) * 5.0, 0)
	var ramp := CHITIN.slice(0, 5) if near else CHITIN.slice(0, 3)
	_paint(_cones([[from, knee, 7.0, 5.2]], 0.0, 0.0), _tones(ramp), 6.0, 0.08)
	_paint(_cones([[knee, ankle, 5.0, 3.6]], 0.0, 0.0), _tones(ramp), 5.0, 0.08)
	_paint(_cones([[ankle, to, 3.6, 0.8]], 0.0, 0.0), _tones(BLOOD if near else BLOOD.slice(0, 3)), 3.4, 0.0)
	_paint(_cones([[knee, knee, 5.8, 5.8]], 0.0, 0.0), _tones(ramp), 5.0, 0.0)
	_dark(_cones([[knee + Vector2(-2, -2), knee + Vector2(1, -2), 1.8, 1.8]], 0.0, 0.0), GOLD[2 if near else 0])
	for k in 3:
		var q := from.lerp(knee, 0.3 + 0.22 * k)
		_dark(_cones([[q, q + Vector2(0, -8), 0.8, 0.3]], 0.0, 0.0), ramp[2])


func _draw_mother(p: Dictionary) -> void:
	var b := _z(p["at"] + Vector2(0, 4), p["lean"])
	var a: float = TAU * p["phase"]
	for i in [3, 2, 1, 0]:
		_mother_leg(b, i, false, p)
	# Abdomen enorme, con el dibujo de una calavera roja en el lomo.
	_body(b, [[Vector2(-54, -14), Vector2(-72, -20), 38.0, 34.0], [Vector2(-24, 0), Vector2(-40, -6), 18.0, 28.0]], CHITIN, 34.0, 0.14, 8.0, 0.8)
	_s(b, [Vector2(-84, -46), Vector2(-66, -52), Vector2(-48, -44), Vector2(-46, -28), Vector2(-56, -20), Vector2(-58, -8), Vector2(-74, -8), Vector2(-76, -20), Vector2(-88, -28)], BLOOD, 7.0, 0.1)
	for q in [Vector2(-76, -32), Vector2(-57, -32)]:
		_d(b, q, q + Vector2(1, 3), 5.0, CHITIN[0])
	_p(b, [Vector2(-70, -23), Vector2(-64, -23), Vector2(-67, -29)], CHITIN.slice(0, 2), 2.0)
	for x in [-71, -66, -61]:
		_d(b, Vector2(x, -15), Vector2(x, -9), 0.8, CHITIN[0])
	for k in 3:
		_c(b, Vector2(-100 - k * 2, -4 + 7 * k), Vector2(-110 - 3 * k, 2 + 8 * k), 3.6, 1.0, SILK)
	_body(b, [[Vector2(-10, 4), Vector2(24, 4), 18.0, 19.0]], CHITIN, 17.0, 0.12, 2.0, 0.6)
	for i in [3, 2, 1]:
		_mother_leg(b, i, true, p)
	_mother_torso(b * Transform2D(p["torso"], Vector2(20, -8)), p, a)
	_mother_leg(b, 0, true, p)
	_outline()
	if p["threads"] > 0.0:
		_mother_threads(p)
	if p["burn"] > 0.0:
		_dissolve(p["burn"], SILK[4], BLOOD[3])


func _mother_torso(t: Transform2D, p: Dictionary, a: float) -> void:
	var hand_f: Vector2 = t * (Vector2(10, -46) + p["hand_f"])
	var hand_b: Vector2 = t * (Vector2(-8, -46) + p["hand_b"])
	var wind: float = p["wind"]
	# Melena por detras.
	for i in 6:
		_c(t, Vector2(-6 + 2 * i, -78), Vector2(-26 + 5 * i - 16.0 * wind + 2.0 * sin(a + i), -8 + 7 * (i % 3)), 8.0, 2.0, HAIR, 0.14)
	_mother_arm(t * Vector2(-9, -50), hand_b, t)
	# Faldones del kimono sobre el cuerpo de araña.
	for i in 7:
		var x := -18.0 + 6.0 * i
		_c(t, Vector2(x * 0.7, -12), Vector2(x * 1.5 - 7.0 * wind + 1.6 * sin(a + i), 20 + (i % 3) * 5), 8.0, 3.4, BLOOD, 0.06)
	_s(t, [Vector2(-14, -56), Vector2(0, -60), Vector2(14, -56), Vector2(13, -36), Vector2(11, -18), Vector2(15, -4), Vector2(-15, -4), Vector2(-11, -18), Vector2(-13, -36)], BLOOD, 11.0, 0.05)
	_p(t, [Vector2(-6, -58), Vector2(10, -58), Vector2(4, -36)], SKIN, 4.0)
	_c(t, Vector2(-7, -58), Vector2(4, -35), 2.0, 2.0, SILK)
	_c(t, Vector2(11, -57), Vector2(4, -35), 2.0, 2.0, SILK)
	# Faja dorada con nudo.
	_p(t, [Vector2(-13, -30), Vector2(13, -30), Vector2(14, -14), Vector2(-14, -14)], GOLD, 5.0, 0.08)
	for y in [-26, -19]:
		_d(t, Vector2(-12, y), Vector2(12, y), 0.7, GOLD[0])
	_c(t, Vector2(-13, -24), Vector2(14, -24), 1.8, 1.8, BLOOD)
	_c(t, Vector2(2, -24), Vector2(6, -24), 3.4, 3.4, SILK)
	# Flores blancas del kimono.
	for q in [Vector2(-9, -42), Vector2(10, -4), Vector2(-12, 6), Vector2(4, 14)]:
		for k in 5:
			var d: Vector2 = Vector2.from_angle(TAU * k / 5.0) * 2.6
			_d(t, q + d, q + d, 1.3, SILK[3])
		_d(t, q, q, 0.9, GOLD[3])
	_mother_head(t * Transform2D(p["tilt"], Vector2(3, -72)), p, a)
	_mother_arm(t * Vector2(11, -50), hand_f, t)


# Manga ancha que cuelga y mano de dedos largos.
func _mother_arm(from: Vector2, hand: Vector2, t: Transform2D) -> void:
	var end := from + (hand - from).limit_length(56.0)
	var elbow := _joint(from, end, 29.0, 29.0, 1.0)
	var cuff := elbow.lerp(end, 0.55)
	_paint(_cones([[elbow, end, 4.0, 2.8]], 0.0, 0.0), _tones(SKIN), 4.0, 0.0)
	_paint(_poly(PackedVector2Array([elbow + Vector2(-5, -6), cuff + Vector2(3, -6), cuff + Vector2(5, 6), cuff + Vector2(-4, 28), elbow + Vector2(-10, 20)])), _tones(BLOOD), 6.0, 0.05)
	_paint(_cones([[from, elbow, 9.0, 8.4]], 0.0, 0.0), _tones(BLOOD), 8.0, 0.05)
	_dark(_cones([[cuff + Vector2(4, 5), cuff + Vector2(-4, 27), 1.2, 1.2]], 0.0, 0.0), GOLD[2])
	var dir := (end - elbow).normalized()
	for k in 4:
		var d := dir.rotated(-0.6 + 0.38 * k)
		_paint(_cones([[end, end + d * 8.0, 1.7, 1.2]], 0.0, 0.0), _tones(SKIN), 1.6, 0.0)
		_paint(_cones([[end + d * 8.0, end + d.rotated(0.3) * 15.0, 1.1, 0.3]], 0.0, 0.0), _tones(BLOOD), 1.4, 0.0)


func _mother_head(h: Transform2D, p: Dictionary, a: float) -> void:
	# Moño alto con peinetas y agujas de oro en abanico.
	for i in 6:
		var d: Vector2 = Vector2.from_angle(-PI * 0.5 + (i - 2.5) * 0.36)
		_c(h, Vector2(-3, -12) + d * 8.0, Vector2(-3, -12) + d * 27.0, 1.2, 0.8, GOLD)
		_c(h, Vector2(-3, -12) + d * 27.0, Vector2(-3, -12) + d * 27.0, 2.3, 2.3, BLOOD if i % 2 else GOLD)
	_c(h, Vector2(-10, -17), Vector2(4, -19), 9.0, 9.0, HAIR, 0.12)
	_c(h, Vector2(-3, -4), Vector2(-3, 0), 13.4, 12.0, HAIR, 0.1)
	# Mascara blanca y, en la frente, los otros seis ojos.
	_s(h, [Vector2(-6, -10), Vector2(3, -13), Vector2(12, -8), Vector2(12, 3), Vector2(5, 14), Vector2(-2, 9), Vector2(-7, 0)], SKIN, 8.0)
	_s(h, [Vector2(-11, 0), Vector2(-9, -12), Vector2(2, -17), Vector2(13, -11), Vector2(13, -7), Vector2(4, -11), Vector2(-4, -7), Vector2(-7, 8)], HAIR, 4.0, 0.08)
	var e: float = p["eyes"]
	for q in [Vector2(0, -1), Vector2(8.6, -1)]:
		_d(h, q + Vector2(-2.6, 0.6), q + Vector2(2.4, -0.8), 1.3, DARK)
		if e > 0.0:
			_d(h, q + Vector2(-0.6, 0), q + Vector2(0.6, -0.3), 0.8 + 0.45 * e, BLOOD[3])
			_d(h, q, q, 0.4 + 0.3 * e, Color8(255, 226, 200))
	for q in [Vector2(-1.6, -5), Vector2(3.8, -7.6), Vector2(9.4, -5.4)]:
		_d(h, q, q, 1.0 + 0.2 * e, BLOOD[2] if e > 0.0 else HAIR[1])
	_d(h, Vector2(3, 7), Vector2(7, 7), 1.0, BLOOD[1])
	_d(h, Vector2(4.6, 5.8), Vector2(5.4, 5.8), 0.8, BLOOD[2])
	_d(h, Vector2(5, 10), Vector2(5, 11), 0.4, SKIN[0])
	for side in [-9.0, 13.0]:
		for k in 3:
			var q := Vector2(side + 0.8 * sin(a + k), 2 + 4 * k)
			_d(h, q, q, 1.1, GOLD[3 if k % 2 else 2])


# Hilos tensos entre las manos y hacia arriba.
func _mother_threads(p: Dictionary) -> void:
	var t := _z(p["at"] + Vector2(0, 4), p["lean"]) * Transform2D(p["torso"], Vector2(20, -8))
	var hands := [t * (Vector2(10, -46) + p["hand_f"]), t * (Vector2(-8, -46) + p["hand_b"])]
	for k in 5:
		for i in 60:
			var u := i / 59.0
			var q := Vector2i((hands[0].lerp(hands[1], u) + Vector2(0, (k - 2) * 9.0 * sin(PI * u))).round())
			if _inside(q):
				_img.set_pixelv(q, SILK[4 if i % 5 == 0 else 2])
	for hand in hands:
		for k in 4:
			var top := Vector2(hand.x + (k - 1.5) * 26.0, 0)
			for i in int(hand.y):
				var q := Vector2i(hand.lerp(top, i / maxf(1.0, hand.y)).round())
				if _inside(q) and _hash(i / 6, k) < p["threads"]:
					_img.set_pixelv(q, SILK[3 if i % 4 else 4])
		_spark(hand, 4, SILK[4], SILK[2])


# -------------------------------------------------------- MAESTRO DEL YUNQUE
func _master_poses() -> Dictionary:
	var base := {"hip": Vector2(0, 18), "lean": 0.05, "tilt": 0.0, "foot_f": Vector2(26, 76), "foot_b": Vector2(-26, 76), "grip": Vector2(44, 6), "ang": -1.15, "two": true, "hand_b": Vector2(-44, 6), "heat": 1.0, "eyes": 1.0, "mouth": 0.0, "phase": 0.0, "burn": 0.0}
	return {
		"idle": _loop(base, 6, func(u, _i): return {"hip": Vector2(0, 18 + 2.0 * sin(TAU * u)), "grip": Vector2(44, 6 + 2.4 * sin(TAU * u - 0.6)), "heat": 1.0 + 0.2 * sin(TAU * u), "phase": u}),
		"walk": _loop(base, 8, func(u, _i): return {"hip": Vector2(3, 17 + 3.0 * cos(TAU * u * 2.0)), "lean": 0.16, "foot_f": _step(u, 30.0, 15.0, 76.0), "foot_b": _step(u + 0.5, 30.0, 15.0, 76.0), "grip": Vector2(38, 4 + 3 * sin(TAU * u)), "ang": -2.25 + 0.05 * sin(TAU * u), "phase": u}),
		"windup": _to(base, 4, func(t, i): return {"hip": Vector2(-8 * t, 18 + 3 * t), "lean": -0.2 * t, "tilt": 0.1 * t, "foot_f": Vector2(32, 76), "foot_b": Vector2(-30, 76), "grip": Vector2(44, 6).lerp(Vector2(6, -80), t), "ang": lerpf(-1.15, -2.2, t), "heat": 1.0 + t, "eyes": 1.0 + t, "phase": i / 4.0}),
		"smash": [
			_merge(base, {"hip": Vector2(14, 24), "lean": 0.4, "foot_f": Vector2(48, 76), "foot_b": Vector2(-36, 76), "grip": Vector2(76, -18), "ang": -0.35, "heat": 2.0, "eyes": 2.0, "mouth": 1.0}),
			_merge(base, {"hip": Vector2(18, 32), "lean": 0.58, "foot_f": Vector2(50, 76), "foot_b": Vector2(-36, 76), "grip": Vector2(74, 26), "ang": 0.3, "heat": 2.0, "eyes": 2.0, "mouth": 1.0, "phase": 0.3}),
			_merge(base, {"hip": Vector2(17, 32), "lean": 0.55, "foot_f": Vector2(50, 76), "foot_b": Vector2(-36, 76), "grip": Vector2(72, 28), "ang": 0.3, "heat": 1.6, "eyes": 1.4, "mouth": 0.4, "phase": 0.6})],
		"pull": _to(base, 3, func(t, i): return {"hip": Vector2(-7 * t, 18 + 6 * t), "lean": -0.06 * t, "foot_f": Vector2(34, 76), "foot_b": Vector2(-32, 76), "grip": Vector2(44, 6).lerp(Vector2(-14, 12), t), "ang": lerpf(-1.15, -3.0, t), "heat": 1.0 + 0.7 * t, "eyes": 1.0 + t, "phase": i / 3.0}),
		"swing": [
			_merge(base, {"hip": Vector2(8, 24), "lean": 0.24, "foot_f": Vector2(44, 76), "foot_b": Vector2(-34, 76), "grip": Vector2(66, 14), "ang": 0.5, "heat": 1.7, "eyes": 2.0, "mouth": 1.0}),
			_merge(base, {"hip": Vector2(12, 24), "lean": 0.3, "foot_f": Vector2(46, 76), "foot_b": Vector2(-34, 76), "grip": Vector2(82, -8), "ang": -0.1, "heat": 1.7, "eyes": 2.0, "mouth": 1.0, "phase": 0.3}),
			_merge(base, {"hip": Vector2(10, 22), "lean": 0.16, "foot_f": Vector2(44, 76), "foot_b": Vector2(-34, 76), "grip": Vector2(66, -34), "ang": -0.8, "heat": 1.4, "eyes": 1.5, "mouth": 0.4, "phase": 0.6})],
		"roar": _to(base, 4, func(t, i): return {"hip": Vector2(0, 18 + 6 * t - (3 if i % 2 else 0)), "lean": -0.16 * t, "tilt": -0.3 * t, "foot_f": Vector2(34, 76), "foot_b": Vector2(-34, 76), "grip": Vector2(44, 6).lerp(Vector2(60, -14), t), "ang": lerpf(-1.15, -0.9, t), "two": false, "hand_b": Vector2(-60, -14), "heat": 1.0 + 1.6 * t, "eyes": 1.0 + t, "mouth": 1.5 * t, "phase": i / 4.0}),
		"hit": [_merge(base, {"hip": Vector2(-7, 18), "lean": -0.16, "tilt": -0.2, "grip": Vector2(38, 4), "ang": -1.4, "eyes": 0.5, "mouth": 0.6})],
		"dead": _to(base, 8, func(t, i): return {"hip": Vector2(-4, [16, 26, 38, 44, 46, 46, 46, 46][i]), "lean": [-0.16, 0.06, 0.24, 0.4, 0.48, 0.48, 0.48, 0.48][i], "tilt": 0.5 * t, "foot_f": Vector2(34, 76), "foot_b": Vector2(-44, 76), "grip": Vector2(62, [6, 26, 38, 42, 42, 42, 42, 42][i]), "ang": [-1.0, -0.4, 0.0, 0.2, 0.2, 0.2, 0.2, 0.2][i], "heat": maxf(0.0, 1.2 - 0.35 * i), "eyes": maxf(0.0, 1.2 - 0.4 * i), "burn": _ashes(i), "phase": 0.3}),
	}


func _draw_master(p: Dictionary) -> void:
	var b := _z(p["hip"], p["lean"])
	var root := _z()
	var w := _z(p["grip"], p["ang"])
	var a: float = TAU * p["phase"]
	var back: Vector2 = w * Vector2(-34, 0) if p["two"] else root * p["hand_b"]
	# Melena blanca que baja por la espalda.
	for i in 6:
		_c(b, Vector2(-8, -94 + 3 * i), Vector2(-48 - 5 * i + 2.0 * sin(a + i), -52 + 13 * i), 9.0, 2.2, MANE, 0.16)
	_master_arm(b * Vector2(-30, -58), back, false)
	for leg in [[Vector2(-15, 4), p["foot_b"]], [Vector2(15, 4), p["foot_f"]]]:
		var foot: Vector2 = root * leg[1]
		var knee := _limb(b * leg[0], foot, 31.0, 31.0, 1.0, [17.0, 12.0, 8.0], PANTS, 0.06)
		_paint(_cones([[knee.lerp(foot, 0.35), foot, 9.6, 7.6]], 0.0, 0.0), _tones(IRON), 7.0, 0.05)
		_dark(_cones([[knee.lerp(foot, 0.5) + Vector2(-8, 0), knee.lerp(foot, 0.5) + Vector2(8, 0), 0.9, 0.9]], 0.0, 0.0), GOLD[2])
		_paint(_cones([[foot + Vector2(-5, -2), foot + Vector2(14, 1), 7.6, 5.0]], 0.0, 0.0), _tones(IRON), 6.0, 0.05)
	# Torso como un tonel.
	_body(b, [[Vector2(-18, -56), Vector2(20, -56), 23.0, 23.0], [Vector2(0, -30), Vector2(5, -10), 32.0, 33.0]], ONI, 30.0, 0.05, 16.0)
	for s in [[Vector2(-16, -64), Vector2(0, -50)], [Vector2(24, -64), Vector2(8, -50)], [Vector2(-22, -44), Vector2(-26, -30)]]:
		_d(b, s[0], s[1], 1.2, ONI[1])
	_master_furnace(b, p, a)
	# Cinturon de cuerda y mandil corto.
	for i in 5:
		var x := -22.0 + 12.0 * i
		_p(b, [Vector2(x - 6, 10), Vector2(x + 8, 10), Vector2(x * 1.1 + 9, 40 - absf(i - 2) * 4), Vector2(x * 1.1 - 6, 42 - absf(i - 2) * 4)], LEATHER, 5.0, 0.14)
	for i in 7:
		_c(b, Vector2(-30 + 10 * i, 11), Vector2(-23 + 10 * i, 14), 5.6, 5.6, MANE, 0.2)
	_master_head(b * Transform2D(p["tilt"], Vector2(8, -101)), p, a)
	_big_hammer(w, p)
	_master_arm(b * Vector2(31, -54), w.origin, true)
	_outline()
	if p["heat"] > 1.4:
		for k in 9:
			var u := fposmod(p["phase"] + _hash(k, 3), 1.0)
			_spark(b * Vector2(lerpf(-22, 30, _hash(k, 7)), -14 - 80 * u), 2, LAVA[4], LAVA[2])
	if p["burn"] > 0.0:
		_dissolve(p["burn"], LAVA[4], LAVA[2])


func _master_arm(from: Vector2, hand: Vector2, front: bool) -> void:
	var elbow := _limb(from, hand, 33.0, 33.0, -1.0, [17.0, 12.0, 9.0], ONI, 0.05)
	var end := from + (hand - from).limit_length(65.8)
	# Brazalete de hierro remachado.
	_paint(_cones([[elbow.lerp(end, 0.3), elbow.lerp(end, 0.78), 13.0, 11.0]], 0.0, 0.0), _tones(IRON), 9.0, 0.06)
	for k in 3:
		var q := elbow.lerp(end, 0.36 + 0.17 * k)
		_dark(_cones([[q, q, 1.6, 1.6]], 0.0, 0.0), GOLD[3])
	_paint(_cones([[end, end, 10.0, 10.0]], 0.0, 0.0), _tones(ONI), 8.0, 0.0)
	if front:
		_paint(_cones([[from + Vector2(-6, -5), from + Vector2(9, 0), 14.0, 13.0]], 0.0, 0.0), _tones(IRON), 12.0, 0.08)
		for k in 3:
			var q := from + Vector2(-4 + 10 * k, -15 + 5 * k)
			_paint(_cones([[q, q + Vector2(3 + 4 * k, -10 + 2 * k), 3.6, 0.6]], 0.0, 0.0), _tones(BONE), 3.4, 0.0)


# El horno: una reja en la barriga con el fuego dentro.
func _master_furnace(b: Transform2D, p: Dictionary, a: float) -> void:
	_c(b, Vector2(8, -18), Vector2(8, -14), 25.0, 25.0, IRON, 0.08)
	_d(b, Vector2(9, -18), Vector2(9, -14), 19.0, LAVA[0])
	var heat: float = p["heat"]
	var inv := b.affine_inverse()
	for y in cell.y:
		for x in cell.x:
			var v := inv * Vector2(x, y) - Vector2(9, -16)
			if v.length() > 20.0 or heat <= 0.0:
				continue
			var lick := _noise(v.x * 0.16 + 20.0, v.y * 0.12 + 3.0 * sin(a * 0.5) + 9.0)
			var k := (v.y + 20.0) / 40.0 * 2.0 + lick * 2.2 + heat * 0.9 - 1.3
			_put(Vector2i(x, y), LAVA[clampi(int(k), 0, 4)])
	for k in 5:
		var x := -5.0 + 7.0 * k
		var half := sqrt(maxf(0.0, 400.0 - pow(x - 9.0, 2.0)))
		_c(b, Vector2(x, -16 - half), Vector2(x, -16 + half), 1.7, 1.7, IRON)
	_c(b, Vector2(-10, -16), Vector2(28, -16), 1.7, 1.7, IRON)
	for k in 10:
		var q := Vector2(8, -16) + Vector2.from_angle(TAU * k / 10.0) * 22.0
		_d(b, q, q, 1.4, IRON[4])


func _master_head(h: Transform2D, p: Dictionary, a: float) -> void:
	for side in [-1.0, 1.0]:
		var pts := [Vector2(2 + 10 * side, -14), Vector2(2 + 25 * side, -22), Vector2(2 + 30 * side, -38), Vector2(2 + 22 * side, -52)]
		for i in 3:
			_c(h, pts[i], pts[i + 1], [6.4, 5.4, 3.8][i], [5.4, 3.8, 0.8][i], BONE, 0.12)
	_body(h, [[Vector2(0, -8), Vector2(5, 4), 17.0, 16.0]], ONI, 14.0, 0.05, 3.0)
	# Barba y cejas en llamaradas blancas.
	for i in 8:
		var x := -10.0 + 4.2 * i
		_c(h, Vector2(x, 12), Vector2(x * 1.25 - 2 + 1.5 * sin(a + i), 34 - absf(i - 4) * 3.4), 5.0, 1.0, MANE, 0.14)
	_c(h, Vector2(-14, -16), Vector2(18, -16), 6.0, 5.0, MANE, 0.14)
	_c(h, Vector2(-12, -14), Vector2(-18, 10), 5.4, 3.0, MANE, 0.14)
	var m: float = p["mouth"]
	_p(h, [Vector2(-2, 6), Vector2(16, 6), Vector2(14, 11 + 8 * m), Vector2(1, 11 + 8 * m)], [DARK, LAVA[0], LAVA[1 if m > 0.4 else 0]], 3.0)
	for x in [0.0, 14.0]:
		_c(h, Vector2(x, 12), Vector2(x + signf(x - 7) * 2.0, 1), 2.4, 0.6, BONE)
	_c(h, Vector2(8, -2), Vector2(11, 3), 3.4, 4.6, ONI)
	var e: float = p["eyes"]
	for x in [0.0, 15.0]:
		_d(h, Vector2(x - 3, -5), Vector2(x + 2, -3.4), 3.4, DARK)
		if e > 0.0:
			_d(h, Vector2(x - 1.4, -4.4), Vector2(x + 1, -3.6), 1.5 + 0.5 * e, LAVA[2])
			_d(h, Vector2(x - 0.4, -4), Vector2(x + 0.4, -3.8), 0.8 + 0.4 * e, LAVA[4])
	_c(h, Vector2(-7, -11), Vector2(4, -8), 2.8, 2.2, MANE)
	_c(h, Vector2(22, -11), Vector2(12, -8), 2.8, 2.2, MANE)


# Mazo-yunque: rigido, con la cara de golpear al rojo.
func _big_hammer(w: Transform2D, p: Dictionary) -> void:
	_c(w, Vector2(-46, 0), Vector2(64, 0), 4.0, 4.2, WOOD, 0.1)
	_c(w, Vector2(-48, 0), Vector2(-48, 0), 5.6, 5.6, GOLD)
	for x in range(-38, 20, 8):
		_c(w, Vector2(x, -2), Vector2(x + 4, 2), 4.8, 4.8, LEATHER)
	_p(w, [Vector2(48, -34), Vector2(82, -34), Vector2(86, -20), Vector2(80, -8), Vector2(80, 10), Vector2(88, 22), Vector2(44, 22), Vector2(50, 10), Vector2(50, -8), Vector2(44, -20)], IRON, 9.0, 0.08)
	var hot := LAVA if p["heat"] > 0.3 else IRON
	_p(w, [Vector2(42, 20), Vector2(90, 20), Vector2(92, 34), Vector2(40, 34)], hot, 5.0, 0.12)
	for y in [-26, 14]:
		_c(w, Vector2(49, y), Vector2(82, y), 1.6, 1.6, GOLD)
	# Sello de las seis puertas.
	_d(w, Vector2(65, 0), Vector2(65, 0), 8.0, GOLD[1])
	_d(w, Vector2(65, 0), Vector2(65, 0), 5.8, IRON[1])
	for k in 6:
		var d: Vector2 = Vector2.from_angle(TAU * k / 6.0) * 3.4
		_d(w, Vector2(65, 0) + d, Vector2(65, 0) + d, 1.0, LAVA[3] if p["heat"] > 0.3 else GOLD[1])


# ------------------------------------------------------------ DAMA DE NIEVE
func _lady_poses() -> Dictionary:
	var base := {"at": Vector2(0, 0), "lean": 0.0, "tilt": 0.0, "hand_f": Vector2(26, 22), "hand_b": Vector2(-20, 24), "wind": 0.0, "blow": 0.0, "frost": 0.0, "eyes": 1.0, "phase": 0.0, "burn": 0.0}
	return {
		"idle": _loop(base, 8, func(u, _i): return {"at": Vector2(0, 5.0 * sin(TAU * u)), "lean": 0.03 * sin(TAU * u), "hand_f": Vector2(26, 22 + 2.5 * sin(TAU * u - 0.8)), "wind": 0.25 + 0.2 * sin(TAU * u), "phase": u}),
		"raise": _to(base, 4, func(t, i): return {"at": Vector2(0, -8 * t), "tilt": -0.16 * t, "hand_f": Vector2(26, 22).lerp(Vector2(36, -50), minf(1.0, t * 1.3)), "hand_b": Vector2(-20, 24).lerp(Vector2(-32, -44), minf(1.0, t * 1.3)), "frost": t, "eyes": 1.0 + t, "phase": i / 4.0, "wind": 0.2}),
		"blow": _to(base, 4, func(t, i): return {"at": Vector2(5 * t, -2), "lean": 0.16 * t, "tilt": 0.1 * t, "hand_f": Vector2(26, 22).lerp(Vector2(30, -18), minf(1.0, t * 1.4)), "hand_b": Vector2(-24, 18), "blow": maxf(0.0, t * 2.0 - 1.0), "eyes": 1.0 + t, "wind": 0.2 + 0.8 * t, "phase": i / 4.0}),
		"sweep": [
			_merge(base, {"at": Vector2(-4, -2), "lean": -0.12, "hand_f": Vector2(-20, -34), "hand_b": Vector2(-30, 10), "wind": -0.3, "eyes": 1.8, "frost": 0.6}),
			_merge(base, {"at": Vector2(6, 0), "lean": 0.18, "hand_f": Vector2(46, -8), "hand_b": Vector2(-30, 6), "wind": 1.3, "eyes": 2.0, "frost": 0.8, "phase": 0.3}),
			_merge(base, {"at": Vector2(5, 1), "lean": 0.12, "hand_f": Vector2(38, 20), "hand_b": Vector2(-26, 14), "wind": 0.9, "eyes": 1.5, "phase": 0.5})],
		"vanish": _to(base, 4, func(t, i): return {"at": Vector2(0, -4 * t), "wind": 1.6 * t, "burn": 0.2 + 0.18 * i, "phase": t, "hand_f": Vector2(12, 4), "hand_b": Vector2(-8, 6)}),
		"appear": _to(base, 4, func(t, i): return {"at": Vector2(0, 4 - 4 * t), "wind": -1.2 * (1.0 - t), "burn": [0.7, 0.46, 0.22, 0.0][i], "phase": t, "eyes": 1.8}),
		"hit": [_merge(base, {"at": Vector2(-6, -2), "lean": -0.2, "tilt": -0.24, "hand_f": Vector2(24, -8), "wind": -0.9, "eyes": 0.5})],
		"dead": _to(base, 8, func(t, i): return {"at": Vector2(0, [-4, 2, 12, 20, 22, 22, 20, 18][i]), "lean": -0.12 + 0.3 * t, "tilt": [-0.4, -0.2, 0.2, 0.4, 0.4, 0.4, 0.4, 0.4][i], "hand_f": Vector2(22, 26).lerp(Vector2(12, 0), t), "hand_b": Vector2(-14, 24).lerp(Vector2(4, 2), t), "wind": 0.6 * t, "eyes": maxf(0.0, 1.3 - 0.4 * i), "burn": _ashes(i), "phase": t}),
	}


func _draw_lady(p: Dictionary) -> void:
	var b := _z(p["at"], p["lean"])
	var a: float = TAU * p["phase"]
	var wind: float = p["wind"]
	var hand_f: Vector2 = b * (Vector2(12, -40) + p["hand_f"])
	var hand_b: Vector2 = b * (Vector2(-12, -40) + p["hand_b"])
	# Pelo negro azulado hasta el suelo, en mechones que lleva el viento.
	for i in 9:
		var x := -14.0 + 3.0 * i
		var mid := Vector2(x * 1.5 - 14 - 16.0 * wind + 2.0 * sin(a + i), -14 + 3 * (i % 3))
		_c(b, Vector2(x * 0.6 - 2, -82), mid, 8.0, 7.0, INDIGO.slice(0, 4), 0.12)
		_c(b, mid, mid + Vector2(-13 - 28.0 * wind + 4.0 * sin(a + i * 0.8), 52 + 7 * (i % 3)), 7.0, 1.2, INDIGO.slice(0, 4), 0.12)
	_lady_sleeve(b * Vector2(-12, -46), hand_b, a, wind)
	# Falda larga que acaba en ventisca.
	for i in 9:
		var x := -16.0 + 4.0 * i
		var hem := Vector2(x * 1.9 - 24.0 * wind + 3.0 * sin(a + i * 0.9), 76 + 7 * ((i * 2) % 3))
		var knee := Vector2(x * 1.15 - 5.0 * wind, 28)
		_c(b, Vector2(x * 0.7, -6), knee, 8.0, 9.0, ROBE, 0.04)
		_c(b, knee, hem, 9.0, 1.6, ROBE, 0.06)
	_s(b, [Vector2(-14, -52), Vector2(0, -56), Vector2(14, -52), Vector2(12, -30), Vector2(10, -14), Vector2(15, 6), Vector2(-15, 6), Vector2(-10, -14), Vector2(-12, -30)], ROBE, 11.0, 0.04)
	_p(b, [Vector2(-5, -54), Vector2(9, -54), Vector2(3, -34)], SKIN, 4.0)
	_c(b, Vector2(-6, -54), Vector2(4, -32), 2.2, 2.2, INDIGO.slice(2))
	_c(b, Vector2(10, -54), Vector2(4, -32), 2.2, 2.2, INDIGO.slice(2))
	# Faja azul con lazo que flota.
	_p(b, [Vector2(-12, -26), Vector2(12, -26), Vector2(13, -9), Vector2(-13, -9)], INDIGO, 5.0, 0.05)
	_c(b, Vector2(-12, -18), Vector2(13, -18), 1.7, 1.7, ICE)
	for k in 2:
		_c(b, Vector2(-11, -18), Vector2(-34 - 18.0 * wind, -8 + 18 * k + 3.0 * sin(a + k)), 4.4, 2.0, INDIGO, 0.06)
	# Copos bordados en la falda.
	for q in [Vector2(-10, 30), Vector2(9, 18), Vector2(4, 48), Vector2(-17, 56), Vector2(18, 44)]:
		for k in 3:
			var d: Vector2 = Vector2.from_angle(PI * k / 3.0) * 4.4
			_d(b, q - d, q + d, 0.6, INDIGO[4])
	_lady_head(b * Transform2D(p["tilt"], Vector2(3, -70)), p, a)
	_lady_sleeve(b * Vector2(13, -46), hand_f, a + 1.0, wind)
	_outline()
	if p["frost"] > 0.0:
		for hand in [hand_f, hand_b]:
			for k in 6:
				var d: Vector2 = Vector2.from_angle(TAU * k / 6.0 + a * 0.3) * 15.0 * p["frost"]
				_spark(hand + d, 2, ICE[4], ICE[3])
			_spark(hand, int(7 * p["frost"]), Color.WHITE, ICE[3])
	if p["blow"] > 0.0:
		var from := b * Vector2(16, -64)
		for k in 34:
			var t := fposmod(_hash(k, 3) + p["phase"], 1.0)
			var q := from + Vector2(76.0 * t * p["blow"], (_hash(k, 8) - 0.5) * 46.0 * t)
			_spark(q, 1 + k % 3, ICE[4], ICE[3])
	if p["burn"] > 0.0:
		_dissolve(p["burn"], SILK[4], ICE[3])


func _lady_sleeve(from: Vector2, hand: Vector2, a: float, wind: float) -> void:
	var end := from + (hand - from).limit_length(52.0)
	var elbow := _joint(from, end, 27.0, 27.0, -1.0)
	_paint(_cones([[elbow, end, 3.6, 2.6]], 0.0, 0.0), _tones(SKIN), 3.4, 0.0)
	var cuff := elbow.lerp(end, 0.7)
	var hang := Vector2(-6 - 12.0 * wind + 2.0 * sin(a), 40)
	_paint(_poly(PackedVector2Array([elbow + Vector2(-6, -5), cuff + Vector2(4, -6), cuff + Vector2(6, 5), cuff + hang, elbow + hang * 0.8 + Vector2(-8, -4)])), _tones(ROBE), 7.0, 0.04)
	_paint(_cones([[from, elbow, 8.6, 8.0]], 0.0, 0.0), _tones(ROBE), 8.0, 0.04)
	_dark(_cones([[cuff + Vector2(5, 5), cuff + hang, 1.4, 1.4]], 0.0, 0.0), INDIGO[3])
	var dir := (end - elbow).normalized()
	for k in 4:
		_paint(_cones([[end, end + dir.rotated(-0.45 + 0.3 * k) * 8.5, 1.5, 0.6]], 0.0, 0.0), _tones(SKIN), 1.5, 0.0)


func _lady_head(h: Transform2D, p: Dictionary, a: float) -> void:
	# Corona de carambanos.
	for i in 7:
		var d: Vector2 = Vector2.from_angle(-PI * 0.5 + (i - 3) * 0.3)
		var long := 27.0 - 3.6 * absf(i - 3)
		var side: Vector2 = d.orthogonal() * 2.6
		_p(h, [d * 11 - side, d * (long - 7) - side * 0.8, d * long, d * (long - 7) + side * 0.8, d * 11 + side], ICE, 2.4)
	_c(h, Vector2(-2, -3), Vector2(-2, 1), 14.0, 13.0, INDIGO.slice(0, 4), 0.1)
	_s(h, [Vector2(-6, -8), Vector2(3, -11), Vector2(11, -7), Vector2(11, 3), Vector2(4, 13), Vector2(-2, 8), Vector2(-7, 0)], ROBE.slice(1), 8.0)
	_s(h, [Vector2(-12, 4), Vector2(-10, -10), Vector2(2, -15), Vector2(12, -9), Vector2(12, -3), Vector2(6, -9), Vector2(-3, -6), Vector2(-7, 10)], INDIGO.slice(0, 4), 4.0, 0.06)
	_c(h, Vector2(11, -5), Vector2(12, 14 + sin(a)), 2.4, 1.0, INDIGO.slice(0, 4))
	var e: float = p["eyes"]
	for q in [Vector2(-0.4, 0), Vector2(7.6, 0)]:
		_d(h, q + Vector2(-2.2, 0.4), q + Vector2(2, -0.6), 1.3, INDIGO[0])
		if e > 0.0:
			_d(h, q + Vector2(-0.6, 0), q + Vector2(0.6, -0.2), 0.8 + 0.4 * e, ICE[2])
			_d(h, q, q, 0.4 + 0.3 * e, Color.WHITE)
	_d(h, Vector2(3.4, 6.4), Vector2(5.2, 6.4), 0.9 + 0.7 * p["blow"], INDIGO[3])
	_d(h, Vector2(3.4, -5.4), Vector2(3.4, -4.4), 0.9, ICE[1])
