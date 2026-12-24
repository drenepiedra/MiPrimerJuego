extends "res://tools/boss_painter.gd"

# Dibuja la hoja del Esqueleto Espectral: huesos marfil con un ascua roja en el
# pecho, capa rasgada, hombreras de hierro y guadaña de energía roja. Mira a la
# derecha. La misma pose sirve para girar: "turn" estrecha y voltea el cuerpo.
# Ejecutar: godot --headless --path . --script res://tools/make_skeleton_boss.gd
# y despues tools/build_sprite_frames.gd (alli se repiten la celda y las columnas).

const OUT := "res://assets/enemies/esqueleto/esqueleto.png"
const COLS := 8
const CENTER := Vector2(150, 126)
const GROUND := 58.0  # suelo respecto a CENTER

const BONE: Array[Color] = [
	Color8(92, 74, 84), Color8(142, 122, 118), Color8(190, 174, 154),
	Color8(226, 214, 190), Color8(248, 242, 224), Color8(255, 254, 246),
]
const CAPE: Array[Color] = [
	Color8(24, 17, 38), Color8(36, 26, 56), Color8(52, 39, 78),
	Color8(74, 57, 104), Color8(104, 84, 136),
]
const CAPE_IN: Array[Color] = [Color8(18, 11, 26), Color8(27, 17, 38), Color8(40, 25, 52)]
const IRON: Array[Color] = [
	Color8(38, 36, 48), Color8(60, 58, 74), Color8(92, 90, 108), Color8(138, 136, 152), Color8(196, 194, 204),
]
const WOOD: Array[Color] = [Color8(58, 16, 24), Color8(92, 26, 30), Color8(134, 40, 38), Color8(178, 66, 52)]
const RED: Array[Color] = [
	Color8(118, 12, 26), Color8(172, 20, 32), Color8(222, 38, 42),
	Color8(250, 84, 70), Color8(255, 158, 130), Color8(255, 236, 218),
]

# La hoja, mas oscura que la energia para que resalte el filo.
const BLADE: Array[Color] = [
	Color8(70, 8, 24), Color8(100, 12, 28), Color8(142, 18, 32), Color8(184, 26, 36), Color8(222, 44, 44),
]


func _initialize() -> void:
	cell = Vector2i(300, 240)
	outline = Color8(14, 8, 18)
	line = Color8(44, 30, 42)
	_save_sheet(OUT, _poses(), COLS, _draw_pose)


# ---------------------------------------------------------------------- poses
# hip: cadera respecto a CENTER. feet: tobillos respecto a CENTER.
# grip/ang: mano delantera sobre la guadaña y direccion del asta hacia la hoja.
# hold: separacion de la otra mano a lo largo del asta.
func _pose(over := {}) -> Dictionary:
	var p := {
		"hip": Vector2(0, 12), "lean": 0.12, "tilt": 0.0, "turn": 1.0,
		"foot_f": Vector2(13, GROUND), "foot_b": Vector2(-15, GROUND),
		"grip": Vector2(26, -8), "ang": -1.45, "hold": -24.0, "side": -1.0,
		"armed": true, "hand_b": null, "flat": false,
		"phase": 0.0, "wind": 0.0, "eyes": 1.0, "jaw": 0.0, "heart": 1.0,
		"trail": null, "skull": null, "burst": 0.0, "burn": 0.0,
	}
	p.merge(over, true)
	return p


func _poses() -> Array:
	var out := []
	# 0-5 en guardia: respira, la capa ondea y el ascua late.
	for i in 6:
		var a := TAU * i / 6.0
		out.append(_pose({
			"hip": Vector2(0, 12.5 + 1.5 * sin(a)), "lean": 0.12 + 0.02 * sin(a - 0.6), "tilt": 0.04 * sin(a - 1.2),
			"grip": Vector2(26, -8 + 1.8 * sin(a - 0.5)), "ang": -1.45 + 0.03 * sin(a - 0.8),
			"phase": i / 6.0, "heart": 1.0 + 0.3 * sin(a),
		}))
	# 6-13 zancadas: pie apoyado hacia atras, pie en el aire hacia delante.
	for i in 8:
		var u := i / 8.0
		out.append(_pose({
			"hip": Vector2(3, 12.0 + 2.0 * cos(TAU * u * 2.0)), "lean": 0.3 + 0.03 * sin(TAU * u * 2.0), "tilt": -0.12,
			"foot_f": _step(u), "foot_b": _step(u + 0.5),
			"grip": Vector2(26 + 3.0 * sin(TAU * u), -2 + 1.5 * cos(TAU * u * 2.0)), "ang": -2.25 + 0.06 * sin(TAU * u), "side": 1.0,
			"phase": u, "wind": 0.9 + 0.12 * sin(TAU * u * 2.0),
		}))
	# 14-16 prepara el giro: se agacha y lleva la guadaña atras.
	for i in 3:
		var t := (i + 1) / 3.0
		out.append(_pose({
			"hip": Vector2(-2.0 * t, 12 + 7 * t), "lean": lerpf(0.12, 0.34, t), "tilt": -0.15 * t,
			"foot_f": Vector2(13 + 7 * t, GROUND), "foot_b": Vector2(-15 - 6 * t, GROUND),
			"grip": Vector2(26, -8).lerp(Vector2(-6, 6), t), "ang": lerpf(-1.45, -2.95, t), "hold": 22.0, "side": 1.0,
			"phase": 0.1 * i, "wind": -0.3 * t, "eyes": 1.0 + 0.4 * t, "heart": 1.0 + 0.6 * t,
		}))
	# 17-24 giro completo: el cuerpo rota y la guadaña barre en horizontal.
	for i in 8:
		var a := TAU * i / 8.0 + 0.2
		var c := cos(a)
		var turn := signf(c) * maxf(0.4, absf(c))
		out.append(_pose({
			"hip": Vector2(0, 15), "lean": 0.16 * c, "turn": turn, "flat": true,
			"foot_f": Vector2(17, GROUND + 3 * sin(a)), "foot_b": Vector2(-17, GROUND - 3 * sin(a)),
			"grip": Vector2(c * 27, -8 + sin(a) * 10), "ang": a, "hold": -17.0,
			"phase": i / 8.0, "wind": 1.5, "eyes": 1.4, "heart": 1.6, "jaw": 0.8,
		}))
	# 25-30 lanzamiento: carga atras (25-27), suelta en 28 y acompaña.
	out.append(_pose({"hip": Vector2(-3, 14), "lean": 0.0, "foot_f": Vector2(16, GROUND - 3), "grip": Vector2(10, -34), "ang": -2.0, "hold": 24.0, "phase": 0.0, "wind": 0.2}))
	out.append(_pose({"hip": Vector2(-6, 16), "lean": -0.16, "tilt": 0.1, "foot_f": Vector2(17, GROUND - 7), "foot_b": Vector2(-18, GROUND), "grip": Vector2(-12, -44), "ang": -2.7, "hold": 20.0, "phase": 0.12, "wind": -0.2, "eyes": 1.3, "heart": 1.4}))
	out.append(_pose({"hip": Vector2(-8, 17), "lean": -0.24, "tilt": 0.12, "foot_f": Vector2(18, GROUND - 9), "foot_b": Vector2(-19, GROUND), "grip": Vector2(-20, -42), "ang": -3.0, "hold": 18.0, "phase": 0.24, "wind": -0.3, "eyes": 1.5, "heart": 1.8, "jaw": 0.5}))
	out.append(_pose({"hip": Vector2(8, 18), "lean": 0.5, "tilt": -0.2, "foot_f": Vector2(27, GROUND), "foot_b": Vector2(-22, GROUND), "armed": false, "grip": Vector2(76, -26), "hand_b": Vector2(-16, -2), "phase": 0.36, "wind": 1.0, "eyes": 1.5, "heart": 1.8, "jaw": 1.0, "trail": [-2.6, 0.0]}))
	out.append(_pose({"hip": Vector2(9, 19), "lean": 0.56, "tilt": -0.24, "foot_f": Vector2(27, GROUND), "foot_b": Vector2(-22, GROUND), "armed": false, "grip": Vector2(73, 8), "hand_b": Vector2(-20, -6), "phase": 0.48, "wind": 1.1, "eyes": 1.3, "heart": 1.4, "jaw": 0.8}))
	out.append(_pose({"hip": Vector2(5, 16), "lean": 0.36, "tilt": -0.14, "foot_f": Vector2(23, GROUND), "foot_b": Vector2(-19, GROUND), "armed": false, "grip": Vector2(60, 2), "hand_b": Vector2(-17, 4), "phase": 0.6, "wind": 0.6, "heart": 1.2}))
	# 31-34 desarmado: espera con la mano tendida.
	for i in 4:
		var a := TAU * i / 4.0
		out.append(_pose({
			"hip": Vector2(2, 15 + 1.4 * sin(a)), "lean": 0.24, "tilt": -0.08, "foot_f": Vector2(19, GROUND), "foot_b": Vector2(-18, GROUND),
			"armed": false, "grip": Vector2(62, -22 + 2.0 * sin(a - 0.6)), "hand_b": Vector2(-17, 7 + 1.5 * sin(a - 1.0)),
			"phase": i / 4.0, "wind": 0.35, "eyes": 1.25, "heart": 1.3 + 0.4 * sin(a),
		}))
	# 35-37 la atrapa: el golpe lo echa atras y vuelve a la guardia.
	out.append(_pose({"hip": Vector2(-3, 15), "lean": -0.12, "foot_f": Vector2(17, GROUND), "foot_b": Vector2(-18, GROUND), "grip": Vector2(46, -24), "ang": 0.2, "phase": 0.2, "wind": -0.5, "heart": 1.4}))
	out.append(_pose({"hip": Vector2(-4, 15), "lean": -0.08, "foot_f": Vector2(16, GROUND), "foot_b": Vector2(-18, GROUND), "grip": Vector2(24, -26), "ang": -0.8, "phase": 0.35, "wind": -0.3, "trail": [0.2, -0.8]}))
	out.append(_pose({"hip": Vector2(-1, 13), "lean": 0.06, "grip": Vector2(26, -14), "ang": -1.5, "phase": 0.5, "wind": -0.1}))
	# 38-43 conjuro: alza la guadaña, clava el asta (41) y el suelo responde.
	out.append(_pose({"hip": Vector2(0, 11), "lean": 0.04, "tilt": -0.08, "grip": Vector2(23, -26), "ang": -1.52, "hold": 20.0, "phase": 0.0, "eyes": 1.2}))
	out.append(_pose({"hip": Vector2(-1, 9), "lean": -0.04, "tilt": -0.16, "grip": Vector2(20, -40), "ang": -1.55, "hold": 18.0, "phase": 0.12, "eyes": 1.4, "heart": 1.5, "jaw": 0.5}))
	out.append(_pose({"hip": Vector2(-1, 9), "lean": -0.07, "tilt": -0.2, "grip": Vector2(19, -43), "ang": -1.57, "hold": 18.0, "phase": 0.24, "eyes": 1.5, "heart": 1.9, "jaw": 0.8, "wind": -0.1}))
	out.append(_pose({"hip": Vector2(3, 19), "lean": 0.26, "tilt": 0.08, "foot_f": Vector2(18, GROUND), "foot_b": Vector2(-19, GROUND), "grip": Vector2(29, 4), "ang": -1.53, "hold": -18.0, "phase": 0.36, "eyes": 1.6, "heart": 2.2, "jaw": 1.0, "wind": 0.5, "burst": 1.0}))
	out.append(_pose({"hip": Vector2(3, 20), "lean": 0.28, "tilt": 0.1, "foot_f": Vector2(18, GROUND), "foot_b": Vector2(-19, GROUND), "grip": Vector2(29, 5), "ang": -1.53, "hold": -18.0, "phase": 0.48, "eyes": 1.5, "heart": 1.8, "jaw": 0.8, "wind": 0.3, "burst": 0.6}))
	out.append(_pose({"hip": Vector2(2, 17), "lean": 0.2, "foot_f": Vector2(16, GROUND), "foot_b": Vector2(-17, GROUND), "grip": Vector2(28, 0), "ang": -1.5, "hold": -20.0, "phase": 0.6, "eyes": 1.2, "heart": 1.3, "wind": 0.1, "burst": 0.25}))
	# 44-46 se encoge para saltar.
	for i in 3:
		var t := (i + 1) / 3.0
		out.append(_pose({
			"hip": Vector2(-3 * t, 12 + 15 * t), "lean": lerpf(0.12, 0.6, t), "tilt": -0.35 * t,
			"foot_f": Vector2(15, GROUND), "foot_b": Vector2(-17, GROUND),
			"grip": Vector2(26, -8).lerp(Vector2(2, 14), t), "ang": lerpf(-1.45, -2.7, t), "hold": 20.0, "side": 1.0,
			"phase": 0.1 * i, "eyes": 1.0 + 0.5 * t, "heart": 1.0 + 0.8 * t,
		}))
	# 47-50 en el aire: guadaña arriba, rodillas recogidas, capa abierta.
	for i in 4:
		var t := i / 3.0
		out.append(_pose({
			"hip": Vector2(0, 4), "lean": lerpf(0.0, 0.4, t), "tilt": -0.1,
			"foot_f": Vector2(17, 36 + 6 * t), "foot_b": Vector2(-15 - 5 * t, 42 + 3 * t),
			"grip": Vector2(4, -46).lerp(Vector2(20, -44), t), "ang": lerpf(-2.6, -1.9, t), "hold": 17.0, "side": 1.0,
			"phase": i / 6.0, "wind": lerpf(0.4, 1.3, t), "eyes": 1.6, "heart": 2.0, "jaw": 1.0,
		}))
	# 51-53 cae con la hoja clavada delante.
	out.append(_pose({"hip": Vector2(4, 26), "lean": 0.62, "tilt": -0.2, "foot_f": Vector2(24, GROUND), "foot_b": Vector2(-24, GROUND), "grip": Vector2(36, 12), "ang": -0.12, "hold": -20.0, "side": 1.0, "phase": 0.3, "wind": 0.2, "eyes": 1.6, "heart": 2.2, "jaw": 1.0, "burst": 1.0, "trail": [-2.3, -0.1]}))
	out.append(_pose({"hip": Vector2(4, 27), "lean": 0.64, "tilt": -0.2, "foot_f": Vector2(24, GROUND), "foot_b": Vector2(-24, GROUND), "grip": Vector2(36, 13), "ang": -0.1, "hold": -20.0, "side": 1.0, "phase": 0.45, "wind": -0.2, "eyes": 1.4, "heart": 1.6, "jaw": 0.6, "burst": 0.6}))
	out.append(_pose({"hip": Vector2(2, 20), "lean": 0.38, "tilt": -0.1, "foot_f": Vector2(20, GROUND), "foot_b": Vector2(-20, GROUND), "grip": Vector2(33, 4), "ang": -0.75, "hold": -20.0, "side": 1.0, "phase": 0.6, "eyes": 1.1}))
	# 54 golpe recibido.
	out.append(_pose({"hip": Vector2(-6, 13), "lean": -0.26, "tilt": -0.3, "foot_f": Vector2(14, GROUND - 4), "foot_b": Vector2(-20, GROUND), "grip": Vector2(22, -14), "ang": -1.15, "phase": 0.3, "wind": -0.8, "eyes": 0.6, "jaw": 1.0, "heart": 0.6}))
	# 55-62 muerte: se dobla, cae de rodillas, rueda el craneo y arde.
	out.append(_pose({"hip": Vector2(-7, 15), "lean": -0.34, "tilt": -0.5, "foot_f": Vector2(13, GROUND - 6), "foot_b": Vector2(-20, GROUND), "grip": Vector2(24, -20), "ang": -0.9, "phase": 0.0, "wind": -0.7, "eyes": 1.6, "jaw": 1.0, "heart": 2.4}))
	out.append(_pose({"hip": Vector2(-3, 32), "lean": 0.1, "tilt": 0.3, "foot_f": Vector2(20, GROUND), "foot_b": Vector2(-28, GROUND), "grip": Vector2(28, 16), "ang": -0.95, "phase": 0.15, "eyes": 1.0, "jaw": 0.8, "heart": 1.6}))
	out.append(_pose({"hip": Vector2(-3, 40), "lean": 0.5, "tilt": 0.5, "foot_f": Vector2(22, GROUND), "foot_b": Vector2(-32, GROUND), "grip": Vector2(36, 36), "ang": -0.5, "phase": 0.3, "eyes": 0.7, "jaw": 0.6, "heart": 1.0}))
	out.append(_pose({"hip": Vector2(-5, 46), "lean": 0.95, "foot_f": Vector2(22, GROUND), "foot_b": Vector2(-36, GROUND), "grip": Vector2(44, 52), "ang": -0.12, "skull": [Vector2(46, 30), 1.2], "phase": 0.45, "eyes": 0.5, "jaw": 0.6, "heart": 0.6}))
	for k in 4:
		out.append(_pose({
			"hip": Vector2(-6, 50), "lean": 1.3, "foot_f": Vector2(22, GROUND), "foot_b": Vector2(-38, GROUND), "grip": Vector2(46, 56), "ang": 0.0,
			"skull": [Vector2([54, 60, 63, 64][k], [46, 44, 48, 48][k]), [2.2, 3.0, 3.3, 3.3][k]], "phase": 0.6, "eyes": [0.3, 0.0, 0.0, 0.0][k],
			"jaw": 0.4, "heart": 0.0, "burn": [0.0, 0.26, 0.46, 0.68][k],
		}))
	return out


# Recorrido de un pie durante la zancada (u = 0..1).
func _step(u: float) -> Vector2:
	u = fposmod(u, 1.0)
	if u < 0.5:
		return Vector2(lerpf(25, -23, u * 2.0), GROUND)
	var k := (u - 0.5) * 2.0
	return Vector2(lerpf(-23, 25, smoothstep(0.0, 1.0, k)), GROUND - 15.0 * sin(PI * k))


# --------------------------------------------------------------------- dibujo
func _draw_pose(p: Dictionary) -> void:
	var turn: float = p["turn"]
	var b := Transform2D(p["lean"], Vector2(turn, 1.0), 0.0, CENTER + p["hip"])
	var grip: Vector2 = CENTER + p["grip"]
	var s := _scythe_frame(grip, p)
	var hand_b: Vector2 = CENTER + p["hand_b"] if p["hand_b"] != null else s * Vector2(p["hold"], 0)
	# En el giro la guadaña pasa por detras del cuerpo media vuelta.
	var behind: bool = p["flat"] and sin(p["ang"]) < 0.0
	if p["trail"] != null:
		_draw_trail(b * Vector2(4, -34), p["trail"])
	_draw_cape(b, p)
	if p["armed"] and behind:
		_draw_scythe(s)
	_draw_arm(b * Vector2(-9, -35), hand_b, turn)
	_draw_leg(b * Vector2(-5, 2), CENTER + p["foot_b"] * Vector2(turn, 1), turn)
	_draw_torso(b, p)
	_draw_leg(b * Vector2(5, 3), CENTER + p["foot_f"] * Vector2(turn, 1), turn)
	_draw_cloth(b, p)
	var h := b * Transform2D(p["tilt"], Vector2(7, -56))
	if p["skull"] != null:
		h = Transform2D(p["skull"][1], CENTER + p["skull"][0])
	_draw_skull(h, p)
	if p["armed"] and not behind:
		_draw_scythe(s)
	_draw_arm(b * Vector2(11, -34), grip, turn)
	_draw_shoulder(b)
	if p["burst"] > 0.0:
		_draw_burst(p, s)
	_outline()
	if p["burn"] > 0.0:
		_dissolve(p["burn"], RED[4], RED[2])


# Ejes de la guadaña: x por el asta hacia la hoja, y hacia el filo.
func _scythe_frame(grip: Vector2, p: Dictionary) -> Transform2D:
	var a: float = p["ang"]
	if p["flat"]:  # barre en horizontal: se ve en escorzo
		return Transform2D(Vector2(cos(a), sin(a) * 0.36), Vector2(sin(a), -cos(a) * 0.36), grip)
	return Transform2D(Vector2.from_angle(a), Vector2.from_angle(a).orthogonal() * -float(p["side"]), grip)


func _draw_scythe(s: Transform2D) -> void:
	_paint(_cones([[s * Vector2(-48, 1), s * Vector2(-10, -1), 2.1, 2.3], [s * Vector2(-10, -1), s * Vector2(58, 1), 2.3, 2.2]], 0.0, 0.0), WOOD, 2.4, 0.1)
	_paint(_cones([[s * Vector2(-54, 1), s * Vector2(-47, 1), 0.6, 3.0]], 0.0, 0.0), IRON, 3.0, 0.0)
	for x in [-26, 14, 20]:
		_paint(_cones([[s * Vector2(x, -1), s * Vector2(x + 2, -1), 2.9, 2.9]], 0.0, 0.0), IRON, 3.0, 0.0)
	_paint(_poly(_smooth(s, [
		Vector2(64, -18), Vector2(68, 2), Vector2(66, 22), Vector2(56, 42), Vector2(38, 58), Vector2(14, 66),
		Vector2(32, 48), Vector2(44, 32), Vector2(50, 14), Vector2(52, -4),
	])), BLADE, 7.0, 0.12)
	# Filo encendido.
	var edge := [Vector2(51, 4), Vector2(48, 20), Vector2(41, 36), Vector2(30, 50), Vector2(15, 65)]
	for i in 4:
		_dark(_cones([[s * edge[i], s * edge[i + 1], 1.5 - 0.3 * i, 1.2 - 0.3 * i]], 0.0, 0.0), RED[5])
	_paint(_cones([[s * Vector2(56, 0), s * Vector2(63, 0), 5.0, 4.0]], 0.0, 0.0), IRON, 4.0, 0.0)
	_dark(_cones([[s * Vector2(59, 0), s * Vector2(59.5, 0), 1.7, 1.7]], 0.0, 0.0), RED[4])


# Estela del tajo: media luna que se afila hacia donde empezo el golpe.
func _draw_trail(pivot: Vector2, span: Array) -> void:
	var from: float = span[0]
	var total: float = span[1] - span[0]
	for y in cell.y:
		for x in cell.x:
			var v := Vector2(x, y) - pivot
			var t := angle_difference(from, v.angle()) / total if absf(total) < PI else fposmod((v.angle() - from) * signf(total), TAU) / absf(total)
			if t < 0.0 or t > 1.0:
				continue
			var r := v.length()
			var k := (r - lerpf(88.0, 64.0, t)) / lerpf(3.0, 30.0, t)
			k += 0.22 * (_noise(v.angle() * 9.0, r * 0.12) - 0.5)
			if k > 0.0 and k < 1.0:
				_img.set_pixel(x, y, RED[clampi(int((0.25 + 0.75 * t) * (0.35 + k * 0.75) * RED.size()), 0, 5)])


# Capa: tiras que cuelgan de los hombros y vuelan hacia atras con wind.
func _draw_cape(b: Transform2D, p: Dictionary) -> void:
	var a: float = TAU * p["phase"]
	var wind: float = p["wind"]
	var floor_y := CENTER.y + GROUND + 1.0
	for layer in 2:
		var n := 5 + layer
		for i in n:
			var t := i / float(n - 1)
			var wave := sin(a - t * 2.6 + layer * 1.3) * (3.0 + absf(wind))
			var top := Vector2(lerpf(-15, 7, t), -37)
			var long: float = [62, 78, 66, 82, 70, 60][i] + (6.0 if layer == 0 else 0.0)
			var hem := Vector2(lerpf(-34, 4, t) - 40.0 * wind + wave, -36 + long * (1.0 - 0.22 * minf(absf(wind), 1.6)))
			var knee := top.lerp(hem, 0.45) + Vector2(-5.0 + wave * 0.3, 5.0)
			var pts := [b * top, b * knee, b * hem]
			for k in 3:
				pts[k].y = minf(pts[k].y, floor_y)
			_paint(_cones([
				[pts[0], pts[1], 6.0, 7.6], [pts[1], pts[1].lerp(pts[2], 0.6), 7.6, 5.0], [pts[1].lerp(pts[2], 0.6), pts[2], 5.0, 0.6],
			], 2.0, 0.8), CAPE_IN if layer == 0 else CAPE, 7.0, 0.1)


func _bone(a: Vector2, c: Vector2, r: float) -> void:
	_paint(_cones([[a, c, r, r * 0.86], [a, a, r * 1.45, r * 1.45], [c, c, r * 1.35, r * 1.35]], 1.5, 0.0), BONE, r * 1.5, 0.05)


func _draw_leg(from: Vector2, foot: Vector2, turn: float) -> void:
	var knee := _joint(from, foot, 25.0, 25.0, signf(turn))
	_bone(from, knee, 2.9)
	_bone(knee, foot, 2.5)
	_paint(_cones([[knee, knee + Vector2(turn, 0), 4.4, 4.0]], 0.0, 0.0), BONE, 4.0, 0.0)
	for i in 3:
		_paint(_cones([[foot + Vector2(0, 0.5), foot + Vector2((12.0 - 3.0 * i) * turn, 2.5 - 1.6 * i), 2.6, 1.3]], 0.0, 0.0), BONE, 2.4, 0.0)


func _draw_arm(from: Vector2, hand: Vector2, turn: float) -> void:
	var reach := minf(from.distance_to(hand), 45.0)
	var to := from + (hand - from).normalized() * reach
	var elbow := _joint(from, to, 23.0, 23.0, -signf(turn))
	_bone(from, elbow, 2.7)
	_bone(elbow, hand, 2.3)
	var dir := (hand - elbow).normalized()
	for i in 4:
		var d := dir.rotated((i - 1.5) * 0.5)
		_paint(_cones([[hand, hand + d * 6.5, 1.8, 0.9]], 0.0, 0.0), BONE, 1.9, 0.0)
	_paint(_cones([[hand, hand, 3.4, 3.4]], 0.0, 0.0), BONE, 3.2, 0.0)


# Columna, costillas sobre hueco oscuro, ascua en el pecho y pelvis.
func _draw_torso(b: Transform2D, p: Dictionary) -> void:
	for i in 4:
		var y := -3.0 - 4.2 * i
		_paint(_cones([[b * Vector2(-2, y), b * Vector2(2, y), 2.9, 2.9]], 0.0, 0.0), BONE, 2.9, 0.0)
	_dark(_poly(_smooth(b, [Vector2(-11, -36), Vector2(2, -40), Vector2(13, -35), Vector2(14, -25), Vector2(7, -15), Vector2(-6, -15), Vector2(-13, -25)])), Color8(22, 10, 24))
	var heart: float = p["heart"]
	if heart > 0.1:
		_orb(b * Vector2(2, -27), 6.0 + 2.4 * heart, RED, p["phase"])
	for i in 4:
		var y := -36.0 + 6.0 * i
		var w: float = [12.0, 14.0, 13.0, 9.5][i]
		var pts := [Vector2(-w + 1, y - 1), Vector2(-w * 0.55, y + 3.5), Vector2(1.5, y + 4.5), Vector2(w * 0.75, y + 2.5), Vector2(w, y - 1.5)]
		for k in 4:
			if k == 1 and heart > 1.7 and i == 1:
				continue
			_paint(_cones([[b * pts[k], b * pts[k + 1], 1.7, 1.7]], 0.0, 0.0), BONE, 1.8, 0.0)
	_paint(_cones([[b * Vector2(4, -36), b * Vector2(3, -17), 2.1, 1.3]], 0.0, 0.0), BONE, 2.2, 0.0)
	_paint(_cones([[b * Vector2(-13, -37), b * Vector2(4, -36), 2.0, 2.0], [b * Vector2(4, -36), b * Vector2(14, -36), 2.0, 2.0]], 0.0, 0.0), BONE, 2.2, 0.0)
	_paint(_cones([[b * Vector2(2, -40), b * Vector2(5, -47), 2.8, 2.6]], 0.0, 0.0), BONE, 2.8, 0.0)
	_paint(_cones([[b * Vector2(-9, -2), b * Vector2(0, 3), 4.6, 3.4], [b * Vector2(0, 3), b * Vector2(9, -1), 3.4, 4.6]], 2.0, 0.0), BONE, 4.5, 0.05)


# Faldon rasgado con cinturon de hierro.
func _draw_cloth(b: Transform2D, p: Dictionary) -> void:
	var a: float = TAU * p["phase"]
	for i in 4:
		var x := lerpf(-9, 9, i / 3.0)
		var end := b * Vector2(x * 1.3 - 9.0 * float(p["wind"]) + 2.0 * sin(a + i), [22, 30, 27, 19][i])
		end.y = minf(end.y, CENTER.y + GROUND)
		_paint(_cones([[b * Vector2(x, 1), (b * Vector2(x, 1)).lerp(end, 0.6), 4.2, 3.8], [(b * Vector2(x, 1)).lerp(end, 0.6), end, 3.8, 0.5]], 0.0, 0.5), CAPE, 4.5, 0.1)
	_paint(_cones([[b * Vector2(-10, -1), b * Vector2(10, 0), 2.6, 2.6]], 0.0, 0.0), IRON, 2.8, 0.0)
	_dark(_cones([[b * Vector2(4, 0), b * Vector2(4, 0), 1.8, 1.8]], 0.0, 0.0), RED[3])


func _draw_shoulder(b: Transform2D) -> void:
	for side in [-1.0, 1.0]:
		var c := Vector2(1 + 12.0 * side, -38)
		_paint(_cones([[b * (c + Vector2(-4, 1)), b * (c + Vector2(5, 2)), 5.6, 5.0]], 1.0, 0.0), IRON, 6.0, 0.06)
		_paint(_cones([[b * (c + Vector2(side * 2, -3)), b * (c + Vector2(side * 9, -13)), 2.7, 0.5]], 0.0, 0.0), IRON, 3.0, 0.0)


func _draw_skull(h: Transform2D, p: Dictionary) -> void:
	var jaw: float = p["jaw"]
	# Mandibula y hueco de la boca.
	_dark(_cones([[h * Vector2(1, 8), h * Vector2(8, 9 + 2 * jaw), 4.0, 3.5]], 0.0, 0.0), Color8(24, 8, 20))
	var chin := Vector2(9, 13.5 + 4.0 * jaw)
	_paint(_cones([[h * Vector2(-4, 6), h * Vector2(0, 12 + 2 * jaw), 2.4, 2.6], [h * Vector2(0, 12 + 2 * jaw), h * chin, 2.6, 2.5]], 1.0, 0.0), BONE, 2.8, 0.0)
	# Craneo y pomulos.
	_paint(_cones([[h * Vector2(-4, -5), h * Vector2(3, -6), 12.0, 11.6], [h * Vector2(3, -2), h * Vector2(8, 4), 8.6, 5.2]], 3.0, 0.0), BONE, 11.0, 0.06)
	for i in 4:  # dientes
		_dark(_cones([[h * Vector2(2.5 + 2.7 * i, 8.4), h * Vector2(2.5 + 2.7 * i, 10.2), 0.6, 0.5]], 0.0, 0.0), Color8(60, 34, 44))
	_dark(_poly(PackedVector2Array([h * Vector2(8.5, 1.5), h * Vector2(11.5, 5.5), h * Vector2(7.5, 5.5)])), Color8(40, 18, 32))
	# Grieta en la frente.
	for seg in [[Vector2(-7, -15), Vector2(-4, -11)], [Vector2(-4, -11), Vector2(-7, -8)], [Vector2(-4, -11), Vector2(0, -10)]]:
		_dark(_cones([[h * seg[0], h * seg[1], 0.6, 0.5]], 0.0, 0.0), BONE[0])
	var e: float = p["eyes"]
	for eye in [[Vector2(1.5, -3), 4.4], [Vector2(11, -3), 3.0]]:
		_dark(_cones([[h * eye[0], h * (eye[0] + Vector2(0.5, 1)), eye[1], eye[1] * 0.9]], 0.0, 0.0), Color8(26, 8, 20))
		if e > 0.0:
			_dark(_cones([[h * (eye[0] + Vector2(0.5, 0.5)), h * (eye[0] + Vector2(0.5, 0.5)), eye[1] * 0.42 * e + 0.3, 0.3]], 0.0, 0.0), RED[2])
			_dark(_cones([[h * (eye[0] + Vector2(0.8, 0.5)), h * (eye[0] + Vector2(0.8, 0.5)), eye[1] * 0.2 * e + 0.2, 0.2]], 0.0, 0.0), RED[5])
	# Ceño que baja hacia el centro.
	_paint(_cones([[h * Vector2(-4, -9), h * Vector2(5, -6.2), 1.7, 1.5]], 0.0, 0.0), BONE, 2.4, 0.0)
	_paint(_cones([[h * Vector2(8, -6.2), h * Vector2(14, -8.4), 1.4, 1.2]], 0.0, 0.0), BONE, 2.2, 0.0)


# Chispas y llamas bajas donde se clava el arma.
func _draw_burst(p: Dictionary, s: Transform2D) -> void:
	var at := s * (Vector2(-52, 0) if p["ang"] < -1.0 else Vector2(38, 54))
	at.y = CENTER.y + GROUND + 1.0
	var k: float = p["burst"]
	for i in 9:
		var t := i / 8.0 * 2.0 - 1.0
		var foot := at + Vector2(t * 24.0 * (1.4 - 0.5 * k), 0)
		var up := foot + Vector2(t * 9.0, -(6.0 + 24.0 * k * (1.0 - absf(t)) * (0.6 + 0.6 * _hash(i, 3))))
		_dark(_cones([[foot, up, 3.2 * k, 0.4]], 0.0, 0.0), RED[2])
		_dark(_cones([[foot, foot.lerp(up, 0.65), 1.6 * k, 0.3]], 0.0, 0.0), RED[4])
	for i in 8:
		var v := Vector2.from_angle(-PI * (0.1 + 0.8 * _hash(i, 8))) * lerpf(46.0, 16.0, k) * (0.6 + 0.6 * _hash(i, 9))
		_spark(at + v, 1, RED[5], RED[3])
