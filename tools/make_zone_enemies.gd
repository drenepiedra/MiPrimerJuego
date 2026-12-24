extends "res://tools/zone_painter.gd"

# Enemigos de las zonas nuevas, mirando a la derecha:
#  - Bosque de Seda: arana y marioneta (muñeca de la Madre, colgada de sus hilos)
#  - Las Forjas: ascua (brasa que revienta) y herrero (oni con mazo)
#  - Cumbres Blancas: yuki (niña de nieve) y guardia (soldado helado)
# Las armas son rigidas: siempre la misma forma, girada.
# Ejecutar: godot --headless --path . --script res://tools/make_zone_enemies.gd
# (con "-- arana" al final solo se rehace esa), importar y build_zone_frames.gd.

const CHITIN: Array[Color] = [Color8(26, 18, 38), Color8(44, 31, 60), Color8(68, 50, 88), Color8(102, 80, 124), Color8(150, 128, 168)]
const VENOM: Array[Color] = [Color8(100, 16, 34), Color8(166, 30, 44), Color8(224, 62, 58), Color8(255, 140, 112)]
const KIMONO: Array[Color] = [Color8(72, 20, 40), Color8(112, 32, 52), Color8(156, 50, 62), Color8(198, 84, 82)]
const COAL: Array[Color] = [Color8(20, 14, 20), Color8(36, 26, 33), Color8(58, 43, 49), Color8(86, 66, 68)]
const ONI: Array[Color] = [Color8(74, 22, 32), Color8(118, 36, 38), Color8(162, 56, 46), Color8(202, 88, 62), Color8(234, 134, 92)]
const LEATHER: Array[Color] = [Color8(38, 24, 26), Color8(62, 40, 38), Color8(92, 62, 50), Color8(126, 90, 68)]
const FROSTCLOTH: Array[Color] = [Color8(82, 102, 152), Color8(130, 154, 196), Color8(182, 204, 230), Color8(224, 236, 248), Color8(255, 255, 255)]
const HAIR: Array[Color] = [Color8(18, 22, 50), Color8(30, 40, 80), Color8(48, 66, 116), Color8(80, 106, 160)]
const ARMOR: Array[Color] = [Color8(28, 38, 70), Color8(42, 60, 102), Color8(62, 90, 140), Color8(94, 130, 178), Color8(146, 184, 216)]


func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(Sheets.DIR))
	outline = Color8(12, 8, 16)
	line = Color8(22, 15, 27)
	z = 1.0
	var ok := _make("arana", Vector2(60, 40), _spider_poses(), _draw_spider)
	z = 1.25
	ok = _make("marioneta", Vector2(84, 98), _puppet_poses(), _draw_puppet) and ok
	z = 1.0
	ok = _make("ascua", Vector2(44, 58), _ember_poses(), _draw_ember) and ok
	z = 1.55
	ok = _make("herrero", Vector2(110, 122), _smith_poses(), _draw_smith) and ok
	z = 1.15
	ok = _make("yuki", Vector2(56, 58), _yuki_poses(), _draw_yuki) and ok
	z = 1.35
	ok = _make("guardia", Vector2(108, 108), _guard_poses(), _draw_guard) and ok
	quit(0 if ok else 1)


func _burn(p: Dictionary, hot: Color, warm: Color) -> void:
	_outline()
	if p["burn"] > 0.0:
		_dissolve(p["burn"], hot, warm)


# -------------------------------------------------------------------- araña
func _spider_poses() -> Dictionary:
	var base := {"at": Vector2(0, 0), "lean": 0.0, "step": -1.0, "spread": 1.0, "curl": 0.0, "jaw": 0.0, "eyes": 1.0, "burn": 0.0}
	return {
		"idle": _loop(base, 4, func(u, _i): return {"at": Vector2(0, 1.2 * sin(TAU * u)), "jaw": 0.3 * sin(TAU * u)}),
		"walk": _loop(base, 8, func(u, _i): return {"at": Vector2(0, -1.0 + sin(TAU * u * 2.0)), "step": u}),
		"windup": _to(base, 2, func(t, _i): return {"at": Vector2(-5 * t, 6 * t), "lean": -0.28 * t, "spread": 1.12, "jaw": 1.0, "eyes": 1.7}),
		"leap": [_merge(base, {"at": Vector2(6, -6), "lean": -0.3, "spread": 0.8, "curl": -0.5, "jaw": 1.3, "eyes": 1.7}), _merge(base, {"at": Vector2(6, -3), "lean": 0.16, "spread": 1.1, "curl": -0.3, "jaw": 1.0, "eyes": 1.7})],
		"hit": [_merge(base, {"at": Vector2(-5, -3), "lean": -0.2, "spread": 0.9, "eyes": 0.4})],
		"dead": _to(base, 6, func(t, i): return {"at": Vector2(0, 4 + 5 * minf(1.0, t * 2.0)), "lean": 0.1, "curl": minf(1.0, t * 2.2), "eyes": 0.0, "burn": [0.0, 0.0, 0.1, 0.3, 0.5, 0.7][i]}),
	}


func _spider_leg(b: Transform2D, i: int, near: bool, p: Dictionary) -> void:
	var hip := Vector2(9 - 4.0 * i, 0 if near else -4)
	var x: float = [33.0, 20.0, -14.0, -30.0][i] * p["spread"] + (0.0 if near else 3.0)
	var foot := Vector2(x, 24.0 if near else 15.0)
	if p["step"] >= 0.0:
		foot = _step(p["step"] + (i % 2) * 0.5 + (0.0 if near else 0.5), 7.0, 8.0, foot.y) + Vector2(x, 0)
	foot = foot.lerp(Vector2(3 - 5 * i, 6), maxf(0.0, p["curl"]))
	if p["curl"] < 0.0:
		foot += Vector2(4 + x * 0.2, -14.0 * -p["curl"])
	var from := b * hip
	var to := center + foot
	var knee := from.lerp(to, 0.42) + Vector2(signf(x) * 4.0, -19.0 + 12.0 * maxf(0.0, p["curl"]) + (0.0 if near else 3.0))
	var ramp := CHITIN if near else CHITIN.slice(0, 3)
	_paint(_cones([[from, knee, 2.6, 2.1]], 0.0, 0.0), _tones(ramp), 2.4, 0.0)
	_paint(_cones([[knee, to, 2.0, 0.6]], 0.0, 0.0), _tones(ramp), 2.0, 0.0)
	_dark(_cones([[knee, knee, 1.7, 1.7]], 0.0, 0.0), VENOM[1 if near else 0])


func _draw_spider(p: Dictionary) -> void:
	var b := _z(p["at"] + Vector2(0, 4), p["lean"])
	for i in 4:
		_spider_leg(b, i, false, p)
	_body(b, [[Vector2(-15, -7), Vector2(-20, -8), 13.0, 12.0]], CHITIN, 12.0, 0.2, 2.0, 0.8)
	# Reloj de arena rojo y vetas del lomo.
	_p(b, [Vector2(-23, -16), Vector2(-14, -16), Vector2(-18, -9), Vector2(-13, -2), Vector2(-24, -2), Vector2(-19, -9)], VENOM, 2.4)
	for i in 3:
		_d(b, Vector2(-29 + i, -10 + 5 * i), Vector2(-26 + i, -9 + 5 * i), 0.7, SILK[1])
	_body(b, [[Vector2(-3, -3), Vector2(7, -3), 7.0, 7.4]], CHITIN, 7.0, 0.15, 1.0, 0.6)
	for side in 2:
		var j: float = p["jaw"] * 3.0
		_c(b, Vector2(11, 1 + side), Vector2(16 + j - side * 3, 8 - j * 0.4), 2.4, 0.7, BONE)
	var e: float = p["eyes"]
	if e > 0.0:
		for q in [Vector2(12, -5), Vector2(8, -7), Vector2(13, -1), Vector2(5, -5)]:
			_d(b, q, q, 1.1 + 0.4 * e, VENOM[2])
			_d(b, q + Vector2(0.3, -0.3), q + Vector2(0.3, -0.3), 0.5 * e, VENOM[3])
	for i in 4:
		_spider_leg(b, i, true, p)
	_burn(p, SILK[4], SILK[2])


# ---------------------------------------------------------------- marioneta
func _puppet_poses() -> Dictionary:
	var base := {"hip": Vector2(0, -2), "lean": 0.0, "tilt": 0.0, "arm_f": Vector2(18, 2), "arm_b": Vector2(-16, 4), "ang_f": 0.9, "ang_b": 2.3, "legs": 0.0, "wind": 0.0, "threads": 1.0, "spin": 0.0, "burn": 0.0, "phase": 0.0}
	var spin := []
	for i in 6:
		var a := TAU * i / 6.0
		# De perfil a frente: los brazos abiertos giran alrededor del cuerpo.
		spin.append(_merge(base, {"hip": Vector2(0, -5), "arm_f": Vector2(26 * cos(a), -8 + 6 * sin(a)), "arm_b": Vector2(-26 * cos(a), -8 - 6 * sin(a)), "ang_f": 0.0 if cos(a) >= 0.0 else PI, "ang_b": PI if cos(a) >= 0.0 else 0.0, "wind": 1.2 * cos(a), "spin": 1.0, "phase": i / 6.0, "tilt": 0.2 * sin(a)}))
	return {
		"idle": _loop(base, 6, func(u, _i): return {"hip": Vector2(1.5 * sin(TAU * u), -2 + 2.0 * sin(TAU * u * 2.0)), "tilt": 0.18 * sin(TAU * u), "legs": 2.0 * sin(TAU * u), "arm_f": Vector2(17, 3 + 2 * sin(TAU * u)), "phase": u}),
		"walk": _loop(base, 6, func(u, _i): return {"hip": Vector2(3, -5 + 2.5 * sin(TAU * u * 2.0)), "lean": 0.24, "tilt": -0.12 + 0.1 * sin(TAU * u), "legs": -5.0 + 3.0 * sin(TAU * u), "arm_f": Vector2(17, -3), "arm_b": Vector2(-19, -2), "wind": 1.0, "phase": u}),
		"windup": _to(base, 3, func(t, _i): return {"hip": Vector2(-3 * t, -2 + 3 * t), "lean": -0.12 * t, "tilt": -0.5 * t, "arm_f": Vector2(18, 2).lerp(Vector2(-6, -14), t), "arm_b": Vector2(-16, 4).lerp(Vector2(10, -12), t), "ang_f": lerpf(0.9, 2.6, t), "ang_b": lerpf(2.3, 0.5, t), "phase": 0.1 * t}),
		"spin": spin,
		"hit": [_merge(base, {"hip": Vector2(-4, -4), "lean": -0.3, "tilt": 0.6, "arm_f": Vector2(14, -14), "arm_b": Vector2(-18, -10), "wind": -0.8})],
		"dead": _to(base, 7, func(t, i): return {"hip": Vector2(0, [-2, 5, 13, 16, 16, 16, 16][i]), "lean": 0.7 * t, "tilt": 0.8 * minf(1.0, t * 1.6), "arm_f": Vector2(16, 20), "arm_b": Vector2(-14, 22), "ang_f": 0.1, "ang_b": 3.0, "legs": 8.0, "threads": 0.0, "burn": [0.0, 0.0, 0.0, 0.16, 0.34, 0.52, 0.72][i]}),
	}


func _draw_puppet(p: Dictionary) -> void:
	var b := _z(p["hip"], p["lean"])
	var a: float = TAU * p["phase"]
	var hand_f: Vector2 = center + (p["hip"] + p["arm_f"]) * z
	var hand_b: Vector2 = center + (p["hip"] + p["arm_b"]) * z
	var head := b * Transform2D(p["tilt"], Vector2(2, -25))
	# Hilos que suben hasta la Madre.
	if p["threads"] > 0.0:
		for from in [hand_f, hand_b, head * Vector2(0, -9), b * Vector2(-3, -16)]:
			var top := Vector2(lerpf(from.x, center.x, 0.5), 1)
			for i in int(from.y - 1):
				var q := Vector2i(from.lerp(top, i / maxf(1.0, from.y - 1)).round())
				if _inside(q) and (i < from.y * 0.6 or i % 2 == 0):
					_img.set_pixelv(q, SILK[2] if i % 5 else SILK[4])
	_blade(hand_b, p["ang_b"])
	_limb(b * Vector2(-6, -15), hand_b, 11.0, 11.0, -1.0, [2.0, 1.9, 1.5], WOOD)
	# Piernas de madera que cuelgan sin tocar el suelo.
	for side in [-1.0, 1.0]:
		var foot := b * Vector2(4 * side + p["legs"], 21 + side)
		_limb(b * Vector2(3 * side, 4), foot, 9.0, 9.0, 1.0, [2.0, 1.9, 1.2], WOOD)
		_paint(_cones([[foot, foot + Vector2(3, 3) * z, 2.0 * z, 1.0 * z]], 0.0, 0.0), _tones(SILK), 2.0, 0.0)
	# Kimono raido en tiras.
	for i in 6:
		var x := -7.0 + 3.0 * i
		_c(b, Vector2(x * 0.8, -3), Vector2(x * 1.5 - 5.0 * p["wind"] + sin(a + i), [13, 10, 15, 11, 14, 9][i]), 3.4, 1.0, KIMONO, 0.1)
	_p(b, [Vector2(-7, -18), Vector2(7, -18), Vector2(6, -6), Vector2(7, 2), Vector2(-7, 2), Vector2(-6, -6)], KIMONO, 5.0, 0.05)
	_d(b, Vector2(-3, -17), Vector2(2, -9), 0.9, SILK[3])
	_d(b, Vector2(5, -17), Vector2(1, -9), 0.9, SILK[2])
	_c(b, Vector2(-6, -5), Vector2(6, -5), 2.7, 2.7, SILK, 0.1)
	_d(b, Vector2(-6, -5), Vector2(6, -5), 0.6, VENOM[1])
	# Manga delantera y brazo articulado.
	_c(b, Vector2(6, -15), (b.affine_inverse() * hand_f).lerp(Vector2(6, -15), 0.5) + Vector2(0, 3), 3.4, 5.0, KIMONO, 0.05)
	var elbow := _limb(b * Vector2(6, -15), hand_f, 11.0, 11.0, -1.0, [2.0, 2.0, 1.6], WOOD)
	_dark(_cones([[elbow, elbow, 1.4 * z, 1.4 * z]], 0.0, 0.0), GOLD[2])
	_puppet_head(head)
	_blade(hand_f, p["ang_f"])
	_burn(p, SILK[4], SILK[1])


# Hoja curva fijada a la muñeca.
func _blade(hand: Vector2, ang: float) -> void:
	var flip := -1.0 if cos(ang) < 0.0 else 1.0
	var w := Transform2D(ang, Vector2(z, z * flip), 0.0, hand)
	_p(w, [Vector2(-2, -1.4), Vector2(8, -2.6), Vector2(17, -1.4), Vector2(25, 3.6), Vector2(16, 2.2), Vector2(8, 1.6), Vector2(-2, 1.6)], STEEL, 2.2)
	_c(w, Vector2(-1, -2), Vector2(-1, 2), 1.4, 1.4, GOLD)


# Mascara de teatro: blanca, cejas altas y sonrisa pintada.
func _puppet_head(h: Transform2D) -> void:
	_body(h, [[Vector2(-2, -4), Vector2(-3, 5), 7.6, 4.6]], COAL, 6.0, 0.15, 2.0)
	_c(h, Vector2(-8, -9), Vector2(5, -13), 0.7, 0.7, GOLD)
	_c(h, Vector2(-4, -11), Vector2(-4, -11), 3.6, 3.6, COAL)
	_s(h, [Vector2(-3, -7), Vector2(3, -8), Vector2(7, -3), Vector2(6, 4), Vector2(2, 8), Vector2(-2, 4)], SILK, 4.5)
	_d(h, Vector2(0.6, -1), Vector2(2.2, -0.6), 0.7, DARK)
	_d(h, Vector2(4.8, -0.8), Vector2(6, -1), 0.6, DARK)
	_d(h, Vector2(0.4, -5), Vector2(1.4, -5.2), 0.8, SILK[0])
	_d(h, Vector2(5, -5), Vector2(5.4, -5), 0.8, SILK[0])
	_d(h, Vector2(2.4, 4), Vector2(5, 3.8), 0.7, VENOM[1])
	_d(h, Vector2(3, 5.4), Vector2(3, 7), 0.4, SILK[0])


# -------------------------------------------------------------------- ascua
func _ember_poses() -> Dictionary:
	var base := {"at": Vector2(0, 0), "size": 1.0, "squash": 0.0, "heat": 0.0, "flame": 1.0, "feet": -1.0, "mouth": 0.4, "burn": 0.0, "phase": 0.0}
	return {
		"idle": _loop(base, 6, func(u, _i): return {"squash": 0.06 * sin(TAU * u), "phase": u}),
		"walk": _loop(base, 8, func(u, _i): return {"at": Vector2(1, -4.0 * absf(sin(TAU * u))), "squash": 0.12 * cos(TAU * u * 2.0), "feet": u, "phase": u, "mouth": 0.7}),
		"windup": _to(base, 6, func(t, i): return {"size": 1.0 + 0.42 * t + (0.05 if i % 2 else 0.0), "heat": 0.4 + 0.6 * t if i % 2 == 0 else 1.6, "flame": 1.0 + 0.9 * t, "mouth": 0.4 + t, "phase": i / 3.0}),
		"hit": [_merge(base, {"at": Vector2(-4, -2), "squash": 0.2, "flame": 0.6, "mouth": 1.0})],
		"dead": _to(base, 5, func(t, i): return {"squash": 0.2 + 0.3 * t, "flame": 0.5 - 0.5 * t, "at": Vector2(0, 6 * t), "mouth": 0.2, "burn": [0.0, 0.14, 0.32, 0.52, 0.72][i]}),
	}


func _draw_ember(p: Dictionary) -> void:
	var s: float = p["size"]
	var b := Transform2D(0.0, Vector2(s * (1.0 + p["squash"]), s * (1.0 - p["squash"])), 0.0, center + p["at"] + Vector2(0, 22.0 - 15.0 * s))
	if p["flame"] > 0.05:
		_fire(b, Vector2(-1, -5), 13.0, 27.0 * p["flame"], p["phase"], 6, LAVA)
	for side in [-1.0, 1.0]:
		var foot := Vector2(6 * side, 22)
		if p["feet"] >= 0.0:
			foot = _step(p["feet"] + (0.5 if side > 0 else 0.0), 6.0, 5.0, 22.0) + Vector2(2 * side, 0)
		_paint(_cones([[b * Vector2(6 * side, 8), center + foot, 3.0, 3.4]], 0.0, 0.0), _tones(COAL), 3.0, 0.2)
	_paint(_cones([[b * Vector2(0, -1), b * Vector2(0, 2), 14.0 * s, 14.0 * s]], 0.0, 1.4), _tones(COAL), 13.0 * s, 0.4)
	# Grietas al rojo; al hincharse, todo el cuerpo se enciende.
	var glow: float = 0.05 + 0.09 * p["heat"]
	for y in cell.y:
		for x in cell.x:
			var v := b.affine_inverse() * Vector2(x, y)
			if v.length() < 14.5 and absf(_noise(v.x * 0.21 + 40.0, v.y * 0.21 + 7.0) - 0.5) < glow:
				_put(Vector2i(x, y), LAVA[clampi(int(1.6 + p["heat"] * 1.6 + (12.0 - v.length()) * 0.07), 1, 4)])
	for x in [2.0, 9.5]:
		_dab(b, Vector2(x - 2.4, -4.4), Vector2(x + 1.6, -3.0), 2.4 * s, DARK)
		_dab(b, Vector2(x - 1.0, -3.4), Vector2(x + 0.6, -3.0), 1.4 * s, LAVA[4])
	var m: float = p["mouth"]
	_shape(b, [Vector2(-3, 3), Vector2(13, 3), Vector2(10, 5 + 5 * m), Vector2(0, 5 + 5 * m)], _tones([LAVA[2], LAVA[3], LAVA[4]]), 2.0)
	for x in [-1.0, 3.5, 8.0]:
		_shape(b, [Vector2(x, 2.6), Vector2(x + 3.4, 2.6), Vector2(x + 1.7, 6.4)], _tones(COAL.slice(0, 2)), 1.0)
	_burn(p, LAVA[4], LAVA[2])


# ------------------------------------------------------------------ herrero
func _smith_poses() -> Dictionary:
	var base := {"hip": Vector2(0, 7), "lean": 0.06, "tilt": 0.0, "foot_f": Vector2(9, 25), "foot_b": Vector2(-9, 25), "grip": Vector2(15, 6), "ang": -1.1, "two": true, "eyes": 1.0, "burn": 0.0, "phase": 0.0}
	return {
		"idle": _loop(base, 6, func(u, _i): return {"hip": Vector2(0, 7 + 0.8 * sin(TAU * u)), "grip": Vector2(15, 6 + sin(TAU * u - 0.6)), "phase": u}),
		"walk": _loop(base, 8, func(u, _i): return {"hip": Vector2(1, 6 + 1.4 * cos(TAU * u * 2.0)), "lean": 0.18, "foot_f": _step(u, 11.0, 7.0, 25.0), "foot_b": _step(u + 0.5, 11.0, 7.0, 25.0), "grip": Vector2(14, 5 + sin(TAU * u)), "ang": -2.3 + 0.06 * sin(TAU * u), "phase": u}),
		"windup": _to(base, 4, func(t, _i): return {"hip": Vector2(-3 * t, 7 + t), "lean": -0.2 * t, "tilt": 0.1 * t, "foot_f": Vector2(12, 25), "foot_b": Vector2(-11, 25), "grip": Vector2(15, 6).lerp(Vector2(2, -27), t), "ang": lerpf(-1.1, -2.3, t), "eyes": 1.0 + t}),
		"smash": [
			_merge(base, {"hip": Vector2(5, 9), "lean": 0.42, "foot_f": Vector2(17, 25), "foot_b": Vector2(-13, 25), "grip": Vector2(25, -4), "ang": -0.3, "eyes": 2.0}),
			_merge(base, {"hip": Vector2(6, 11), "lean": 0.6, "foot_f": Vector2(18, 25), "foot_b": Vector2(-13, 25), "grip": Vector2(24, 9), "ang": 0.36, "eyes": 2.0}),
			_merge(base, {"hip": Vector2(6, 11), "lean": 0.56, "foot_f": Vector2(18, 25), "foot_b": Vector2(-13, 25), "grip": Vector2(23, 10), "ang": 0.36, "eyes": 1.4})],
		"hit": [_merge(base, {"hip": Vector2(-3, 7), "lean": -0.2, "tilt": -0.2, "grip": Vector2(12, 4), "ang": -1.5, "eyes": 0.5})],
		"dead": _to(base, 7, func(t, i): return {"hip": Vector2(-2, [9, 14, 17, 17, 17, 17, 17][i]), "lean": 0.7 * minf(1.0, t * 1.8), "tilt": 0.4, "foot_f": Vector2(12, 25), "foot_b": Vector2(-15, 25), "grip": Vector2(19, 17), "ang": 0.2, "eyes": 0.0, "burn": [0.0, 0.0, 0.0, 0.16, 0.34, 0.52, 0.72][i]}),
	}


func _draw_smith(p: Dictionary) -> void:
	var b := _z(p["hip"], p["lean"])
	var root := _z()
	var w := _z(p["grip"], p["ang"])
	_limb(b * Vector2(-9, -18), w * Vector2(-13, 0), 11.5, 11.5, -1.0, [4.6, 3.6, 3.0], ONI)
	for leg in [[Vector2(-5, 0), p["foot_b"]], [Vector2(5, 0), p["foot_f"]]]:
		var foot: Vector2 = root * leg[1]
		_limb(b * leg[0], foot, 10.5, 10.5, 1.0, [5.0, 4.0, 3.0], CHAR_PANTS)
		_paint(_cones([[foot + Vector2(-1, -1) * z, foot + Vector2(5, 0) * z, 2.8 * z, 1.9 * z]], 0.0, 0.0), _tones(LEATHER), 2.4 * z, 0.0)
	# Espalda ancha y barriga; delante, el mandil quemado.
	_body(b, [[Vector2(-5, -18), Vector2(5, -18), 8.0, 8.0], [Vector2(0, -10), Vector2(2, -4), 10.5, 11.0]], ONI, 10.0, 0.06, 6.0)
	_s(b, [Vector2(-2, -18), Vector2(9, -18), Vector2(12, -8), Vector2(12, 8), Vector2(5, 14), Vector2(-4, 11), Vector2(-5, -6)], LEATHER, 5.0, 0.15)
	for q in [Vector2(3, -4), Vector2(7, 4), Vector2(0, 5)]:
		_d(b, q, q + Vector2(1, 1), 1.0, LAVA[1])
	_c(b, Vector2(-9, 1), Vector2(11, 1), 1.8, 1.8, WOOD)
	_c(b, Vector2(4, 1), Vector2(6, 1), 2.4, 2.4, GOLD)
	_smith_head(b * Transform2D(p["tilt"], Vector2(5, -29)), p)
	_hammer(w, 1.0)
	_limb(b * Vector2(9, -19), w.origin, 11.5, 11.5, -1.0, [5.2, 3.8, 3.2], ONI)
	_c(b, Vector2(7, -21), Vector2(11, -18), 5.6, 5.0, IRON)
	for k in 3:
		_c(b, Vector2(6 + 2.6 * k, -25 + k), Vector2(6 + 3.4 * k, -30 + 2 * k), 1.3, 0.3, IRON)
	_burn(p, LAVA[4], LAVA[2])


const CHAR_PANTS: Array[Color] = [Color8(26, 22, 36), Color8(42, 36, 54), Color8(62, 54, 76), Color8(88, 78, 100)]


func _smith_head(h: Transform2D, p: Dictionary) -> void:
	for side in [-1.0, 1.0]:
		_c(h, Vector2(1 + 4 * side, -6), Vector2(1 + 8 * side, -13), 2.2, 0.4, BONE)
	_body(h, [[Vector2(0, -2), Vector2(2, 3), 7.4, 6.4]], ONI, 6.0, 0.05, 2.0)
	# Barba chamuscada y pañuelo.
	for i in 5:
		_c(h, Vector2(-3 + 2.4 * i, 5), Vector2(-4 + 2.8 * i, 12 - absf(i - 2) * 1.4), 2.4, 0.7, CHAR_PANTS, 0.2)
	_c(h, Vector2(-6, -5), Vector2(8, -5), 2.2, 2.2, SILK, 0.1)
	_c(h, Vector2(-7, -5), Vector2(-13, -2), 1.8, 0.6, SILK, 0.1)
	var e: float = p["eyes"]
	for x in [1.6, 6.0]:
		_d(h, Vector2(x - 1, -1.6), Vector2(x + 1, -1.0), 1.4, DARK)
		if e > 0.0:
			_d(h, Vector2(x - 0.4, -1.2), Vector2(x + 0.5, -1.0), 0.7 + 0.2 * e, LAVA[3])
	_d(h, Vector2(1, 4), Vector2(6, 4), 1.0, DARK)
	for x in [1.0, 6.0]:
		_c(h, Vector2(x, 5), Vector2(x, 2), 0.9, 0.3, BONE)


# Mazo con la cabeza al rojo por la cara que golpea.
func _hammer(w: Transform2D, big: float) -> void:
	_c(w, Vector2(-16, 0), Vector2(28 * big, 0), 1.6, 1.7, WOOD)
	for x in [-14, -9, 2]:
		_c(w, Vector2(x, 0), Vector2(x + 2, 0), 2.1, 2.1, LEATHER)
	var x0 := 27.0 * big
	_p(w, [Vector2(x0 - 6, -10), Vector2(x0 + 7, -10), Vector2(x0 + 8, 9), Vector2(x0 - 7, 9)], IRON, 4.0, 0.08)
	_p(w, [Vector2(x0 - 8, 8), Vector2(x0 + 9, 8), Vector2(x0 + 9, 13), Vector2(x0 - 8, 13)], [LAVA[1], LAVA[2], LAVA[3], LAVA[4]], 2.4)
	_d(w, Vector2(x0 - 4, -4), Vector2(x0 + 5, -4), 0.7, GOLD[2])
	_d(w, Vector2(x0 - 4, 3), Vector2(x0 + 5, 3), 0.7, GOLD[1])


# --------------------------------------------------------------------- yuki
func _yuki_poses() -> Dictionary:
	var base := {"at": Vector2(0, 0), "lean": 0.0, "arms": 0.0, "wind": 0.0, "ring": 1.0, "eyes": 1.0, "mouth": 0.0, "burn": 0.0, "phase": 0.0}
	return {
		"fly": _loop(base, 8, func(u, _i): return {"at": Vector2(0, 3.0 * sin(TAU * u)), "lean": 0.06 * sin(TAU * u), "wind": 0.4 * sin(TAU * u), "phase": u}),
		"windup": _to(base, 3, func(t, _i): return {"at": Vector2(-2 * t, -4 * t), "lean": -0.12 * t, "arms": t, "ring": 1.0 + 0.45 * t, "eyes": 1.0 + t, "phase": 0.2 * t}),
		"cast": [_merge(base, {"at": Vector2(4, 0), "lean": 0.24, "arms": -0.6, "ring": 0.0, "eyes": 2.0, "mouth": 1.0}), _merge(base, {"at": Vector2(3, 0), "lean": 0.16, "arms": -0.4, "ring": 0.0, "eyes": 1.4, "mouth": 0.6, "phase": 0.2})],
		"hit": [_merge(base, {"at": Vector2(-4, -2), "lean": -0.3, "arms": 0.4, "wind": -1.0, "ring": 0.6, "eyes": 0.4})],
		"dead": _to(base, 6, func(t, i): return {"at": Vector2(0, 8 * t), "lean": -0.2 * t, "arms": 0.7, "ring": 0.0, "eyes": 0.0, "burn": [0.05, 0.16, 0.3, 0.44, 0.58, 0.74][i], "phase": t}),
	}


func _draw_yuki(p: Dictionary) -> void:
	var b := _z(p["at"], p["lean"])
	var a: float = TAU * p["phase"]
	_ring(b, p, a, true)
	# Pelo largo por detras.
	for i in 5:
		_c(b, Vector2(-4 + 1.6 * i, -17), Vector2(-11 + 2.6 * i - 6.0 * p["wind"] + 1.4 * sin(a + i), 9 + (i % 2) * 4), 3.6, 0.9, HAIR, 0.1)
	# Kimono que se deshace en nieve.
	for i in 6:
		var x := -8.0 + 3.2 * i
		_c(b, Vector2(x * 0.7, 0), Vector2(x * 1.35 - 4.0 * p["wind"] + 1.4 * sin(a + i * 1.3), 19 + (i % 3) * 3), 4.2, 0.8, FROSTCLOTH, 0.1)
	_p(b, [Vector2(-6, -11), Vector2(6, -11), Vector2(8, 5), Vector2(-8, 5)], FROSTCLOTH, 6.0, 0.05)
	_c(b, Vector2(-6, -1), Vector2(7, -1), 2.2, 2.2, ICE)
	_c(b, Vector2(-7, -2), Vector2(-12, 3), 1.8, 0.8, ICE)
	for side in [-1.0, 1.0]:
		var hand := Vector2(13 * side + 3, lerpf(4, -14, p["arms"]))
		_c(b, Vector2(5 * side, -9), hand, 2.6, 4.6, FROSTCLOTH, 0.05)
		_c(b, hand, hand + Vector2(2 * side, 0), 1.6, 1.4, SILK)
	var h := b * Transform2D(0.0, Vector2(1.5, -19))
	_c(h, Vector2(-1, -1), Vector2(-1, -1), 8.4, 8.4, HAIR)
	_s(h, [Vector2(-5, -4), Vector2(2, -6), Vector2(7, -2), Vector2(6, 4), Vector2(1, 7), Vector2(-4, 3)], FROSTCLOTH, 6.0)
	_s(h, [Vector2(-8, -1), Vector2(-5, -8), Vector2(2, -9), Vector2(8, -4), Vector2(7, -1.5), Vector2(3, -4), Vector2(-3, -3), Vector2(-5, 3)], HAIR, 3.0)
	var e: float = p["eyes"]
	for x in [0.2, 4.6]:
		_d(h, Vector2(x, 0.4), Vector2(x, 1.4), 1.2, ICE[0])
		if e > 0.6:
			_d(h, Vector2(x, 0.6), Vector2(x, 1.0), 0.5 + 0.35 * e, ICE[3])
	_d(h, Vector2(2.6, 4.2), Vector2(2.8, 4.2 + p["mouth"]), 0.6 + 0.6 * p["mouth"], ICE[0])
	_ring(b, p, a, false)
	_burn(p, SILK[4], ICE[3])


# Agujas de hielo que le dan vueltas.
func _ring(b: Transform2D, p: Dictionary, a: float, back: bool) -> void:
	if p["ring"] <= 0.0:
		return
	for i in 5:
		var t := a + TAU * i / 5.0
		if (sin(t) < 0.0) != back:
			continue
		var at: Vector2 = Vector2(cos(t) * 23.0, -3 + sin(t) * 9.0) * p["ring"]
		_p(b, [at + Vector2(-1.8, 1), at + Vector2(0, -7), at + Vector2(1.8, 1), at + Vector2(0, 5)], ICE.slice(1), 1.8)


# ------------------------------------------------------------------ guardia
func _guard_poses() -> Dictionary:
	var base := {"hip": Vector2(0, 5), "lean": 0.08, "tilt": 0.0, "foot_f": Vector2(8, 25), "foot_b": Vector2(-8, 25), "grip": Vector2(11, -1), "ang": -1.0, "wind": 0.0, "eyes": 1.0, "burn": 0.0, "phase": 0.0}
	return {
		"idle": _loop(base, 6, func(u, _i): return {"hip": Vector2(0, 5 + 0.7 * sin(TAU * u)), "grip": Vector2(11, -1 + 0.8 * sin(TAU * u - 0.6)), "phase": u}),
		"walk": _loop(base, 8, func(u, _i): return {"hip": Vector2(1, 5 + 1.2 * cos(TAU * u * 2.0)), "lean": 0.2, "foot_f": _step(u, 11.0, 6.0, 25.0), "foot_b": _step(u + 0.5, 11.0, 6.0, 25.0), "grip": Vector2(8, 5), "ang": 2.7, "phase": u, "wind": 0.7}),
		"windup": _to(base, 3, func(t, _i): return {"hip": Vector2(-3 * t, 5 + 2 * t), "lean": -0.12 * t, "foot_f": Vector2(11, 25), "foot_b": Vector2(-11, 25), "grip": Vector2(11, -1).lerp(Vector2(-3, -17), t), "ang": lerpf(-1.0, -2.6, t), "eyes": 1.0 + t}),
		"slash": [
			_merge(base, {"hip": Vector2(6, 7), "lean": 0.4, "foot_f": Vector2(18, 25), "foot_b": Vector2(-14, 25), "grip": Vector2(23, -8), "ang": -0.5, "wind": 1.2, "eyes": 2.0}),
			_merge(base, {"hip": Vector2(7, 8), "lean": 0.48, "foot_f": Vector2(19, 25), "foot_b": Vector2(-14, 25), "grip": Vector2(22, 4), "ang": 0.5, "wind": 0.9, "eyes": 2.0}),
			_merge(base, {"hip": Vector2(5, 8), "lean": 0.36, "foot_f": Vector2(17, 25), "foot_b": Vector2(-13, 25), "grip": Vector2(17, 8), "ang": 0.7, "wind": 0.4, "eyes": 1.4})],
		"hit": [_merge(base, {"hip": Vector2(-3, 5), "lean": -0.26, "tilt": -0.2, "grip": Vector2(8, -3), "ang": -1.6, "wind": -0.6, "eyes": 0.5})],
		"dead": _to(base, 7, func(t, i): return {"hip": Vector2(-2, [8, 14, 17, 17, 17, 17, 17][i]), "lean": 0.6 * minf(1.0, t * 1.8), "tilt": 0.5, "foot_f": Vector2(11, 25), "foot_b": Vector2(-16, 25), "grip": Vector2(17, 16), "ang": 0.1, "eyes": 0.0, "burn": [0.0, 0.0, 0.0, 0.16, 0.34, 0.52, 0.72][i]}),
	}


func _draw_guard(p: Dictionary) -> void:
	var b := _z(p["hip"], p["lean"])
	var root := _z()
	var w := _z(p["grip"], p["ang"])
	var a: float = TAU * p["phase"]
	# Capa helada, tiesa y rota.
	for i in 5:
		var x := -9.0 + 3.0 * i
		_c(b, Vector2(x * 0.7, -17), Vector2(x * 1.5 - 5 - 9.0 * p["wind"], 13 + (i % 2) * 5), 3.6, 2.0, FROSTCLOTH.slice(0, 4), 0.2)
	_limb(b * Vector2(-7, -15), w * Vector2(-9, 0), 10.5, 10.5, -1.0, [3.2, 2.6, 2.2], ARMOR)
	for leg in [[Vector2(-4, 0), p["foot_b"]], [Vector2(4, 0), p["foot_f"]]]:
		var foot: Vector2 = root * leg[1]
		var knee := _limb(b * leg[0], foot, 11.5, 11.5, 1.0, [4.0, 3.4, 2.6], ARMOR)
		_paint(_cones([[knee, knee, 3.4 * z, 3.4 * z]], 0.0, 0.0), _tones(ICE), 3.0 * z, 0.0)
		_paint(_cones([[foot + Vector2(-1, 0) * z, foot + Vector2(5, 1) * z, 2.5 * z, 1.7 * z]], 0.0, 0.0), _tones(FROSTCLOTH), 2.2 * z, 0.0)
	for i in 4:
		var x := -6.0 + 4.0 * i
		_p(b, [Vector2(x - 2.4, -1), Vector2(x + 2.4, -1), Vector2(x * 1.3 + 2.8, 9), Vector2(x * 1.3 - 2.8, 9)], ARMOR, 2.6)
	_p(b, [Vector2(-8, -18), Vector2(7, -18), Vector2(8, -8), Vector2(7, 1), Vector2(-7, 1), Vector2(-8.5, -8)], ARMOR, 5.0)
	for y in [-13, -8, -3]:
		_d(b, Vector2(-7, y), Vector2(7, y), 0.5, ARMOR[0])
	_c(b, Vector2(-7, 0), Vector2(7, 0), 1.6, 1.6, SILK)
	# Hielo que le ha crecido encima.
	for s in [[-6, -19, -13, -33, 3.0], [-1, -19, -5, -30, 2.4], [-8, -10, -17, -18, 2.4]]:
		_spike(b, Vector2(s[0], s[1]), Vector2(s[2], s[3]), s[4])
	var h := b * Transform2D(p["tilt"], Vector2(2, -25))
	_c(h, Vector2(1.5, 0), Vector2(3, 3), 5.0, 4.0, BONE)
	_d(h, Vector2(1, 0), Vector2(4.4, 0.8), 3.6, DARK)
	_p(h, [Vector2(-9, 0), Vector2(-7, -8), Vector2(1, -12), Vector2(9, -8), Vector2(11, 0), Vector2(1, -2)], ARMOR, 5.0)
	_c(h, Vector2(-9, 0), Vector2(-10, 7), 2.4, 2.8, ARMOR)
	_spike(h, Vector2(4, -10), Vector2(9, -23), 2.4)
	_spike(h, Vector2(-1, -10), Vector2(-3, -21), 2.0)
	var e: float = p["eyes"]
	if e > 0.0:
		for x in [1.4, 5.4]:
			_d(h, Vector2(x - 0.7 * e, 0), Vector2(x + 0.8, 0.2), 0.7 + 0.35 * e, ICE[2])
			_d(h, Vector2(x + 0.2, 0.1), Vector2(x + 0.2, 0.1), 0.3 + 0.25 * e, ICE[4])
	# Barba de carambanos.
	for x in [0.0, 2.6, 5.2]:
		_spike(h, Vector2(x, 5), Vector2(x, 11 - absf(x - 2.6)), 1.0)
	_ice_sword(w)
	_limb(b * Vector2(7, -15), w.origin, 10.5, 10.5, -1.0, [3.4, 2.8, 2.4], ARMOR)
	_p(b, [Vector2(3, -20), Vector2(11, -19), Vector2(13, -9), Vector2(4, -10)], ARMOR, 3.0)
	_spike(b, Vector2(8, -18), Vector2(14, -28), 2.4)
	_burn(p, SILK[4], ICE[3])


func _spike(t: Transform2D, foot: Vector2, tip: Vector2, half: float) -> void:
	var side := (tip - foot).normalized().orthogonal() * half
	_p(t, [foot - side, foot.lerp(tip, 0.4) - side * 0.8, tip, foot.lerp(tip, 0.4) + side * 0.8, foot + side], ICE.slice(1), half)


# Hoja de hielo ancha y mellada.
func _ice_sword(w: Transform2D) -> void:
	_c(w, Vector2(-13, 0), Vector2(3, 0), 1.4, 1.5, WOOD)
	_c(w, Vector2(4, -4), Vector2(4, 4), 1.5, 1.5, GOLD)
	_p(w, [Vector2(5, -3), Vector2(16, -5), Vector2(19, -3.6), Vector2(30, -6), Vector2(50, -3), Vector2(38, 3), Vector2(28, 2.4), Vector2(24, 4), Vector2(5, 3)], ICE, 3.0)
	_d(w, Vector2(8, 0), Vector2(42, -2.4), 0.5, ICE[4])
