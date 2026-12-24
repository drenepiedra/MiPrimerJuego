extends "res://tools/boss_painter.gd"

# Dibuja la hoja del Portaestandarte, jefe del Campo de las Banderas Rotas:
# armadura roja lacada, casco con cuernos dorados, mascara, ojos azules, capa
# azul con ribete dorado y katana. Mira a la derecha. La katana es rigida:
# _draw_katana usa siempre la misma forma y solo la gira.
# Ejecutar: godot --headless --path . --script res://tools/make_standard_bearer_boss.gd
# y despues tools/build_sprite_frames.gd (alli se repiten la celda y las columnas).

const OUT := "res://assets/enemies/portaestandarte/portaestandarte.png"
const COLS := 8
const CENTER := Vector2(150, 138)
const GROUND := 62.0  # suelo respecto a CENTER

const RED: Array[Color] = [
	Color8(56, 12, 24), Color8(92, 18, 30), Color8(134, 28, 38), Color8(174, 42, 46), Color8(212, 74, 62), Color8(246, 138, 108),
]
const GOLD: Array[Color] = [
	Color8(94, 54, 24), Color8(150, 94, 34), Color8(208, 148, 52), Color8(246, 204, 96), Color8(255, 242, 178),
]
const NAVY: Array[Color] = [
	Color8(14, 18, 42), Color8(22, 30, 66), Color8(32, 45, 94), Color8(46, 66, 128), Color8(74, 102, 170),
]
const NAVY_IN: Array[Color] = [Color8(9, 11, 28), Color8(15, 19, 44), Color8(23, 30, 64)]
const CLOTH: Array[Color] = [Color8(18, 16, 26), Color8(29, 26, 40), Color8(44, 40, 58), Color8(66, 60, 82)]
const STEEL: Array[Color] = [Color8(74, 84, 108), Color8(126, 138, 160), Color8(180, 192, 208), Color8(226, 234, 242), Color8(255, 255, 255)]
const ROPE: Array[Color] = [Color8(118, 104, 98), Color8(170, 156, 140), Color8(214, 204, 184), Color8(244, 238, 222)]
const LEATHER: Array[Color] = [Color8(62, 34, 32), Color8(96, 54, 44), Color8(134, 80, 60), Color8(172, 112, 82)]
const SPIRIT: Array[Color] = [
	Color8(24, 60, 148), Color8(34, 104, 206), Color8(62, 162, 242), Color8(128, 214, 255), Color8(206, 244, 255), Color8(255, 255, 255),
]
const STANCE := 6.0  # sube el cuerpo entero: piernas mas largas
const DARK := Color8(22, 12, 20)


func _initialize() -> void:
	cell = Vector2i(320, 224)
	outline = Color8(13, 8, 16)
	line = Color8(40, 14, 26)
	_save_sheet(OUT, _poses(), COLS, _draw_pose)


# ---------------------------------------------------------------------- poses
# hip: cadera respecto a CENTER. foot_f/foot_b: tobillos. grip: mano delantera
# sobre la empuñadura. ang: direccion de la hoja. two: la otra mano tambien la
# sujeta. sheathed: la katana esta en la vaina y la mano, en la empuñadura.
func _pose(over := {}) -> Dictionary:
	var p := {
		"hip": Vector2(0, 14), "lean": 0.06, "tilt": 0.0,
		"foot_f": Vector2(21, GROUND), "foot_b": Vector2(-20, GROUND),
		"grip": Vector2(9, -8), "ang": -2.5, "two": true, "side": 1.0, "hand_b": Vector2(-22, -2),
		"sheathed": false, "phase": 0.0, "wind": 0.0, "eyes": 1.0,
		"trail": null, "burn": 0.0, "aura": 0.0,
	}
	p.merge(over, true)
	return p


func _poses() -> Array:
	var out := []
	# 0-5 en guardia: respira y la capa se mece.
	for i in 6:
		var a := TAU * i / 6.0
		out.append(_pose({
			"hip": Vector2(0, 14.5 + 1.5 * sin(a)), "lean": 0.06 + 0.015 * sin(a - 0.6), "tilt": 0.02 * sin(a - 1.2),
			"grip": Vector2(9, -8 + 1.6 * sin(a - 0.5)), "ang": -2.5 + 0.02 * sin(a - 0.8), "phase": i / 6.0,
		}))
	# 6-13 camina con peso, la katana baja y atras.
	for i in 8:
		var u := i / 8.0
		out.append(_pose({
			"hip": Vector2(2, 14.0 + 2.2 * cos(TAU * u * 2.0)), "lean": 0.17, "tilt": -0.06,
			"foot_f": _step(u), "foot_b": _step(u + 0.5),
			"grip": Vector2(12 + 2.0 * sin(TAU * u), 10 + 1.2 * cos(TAU * u * 2.0)), "ang": 2.86 + 0.03 * sin(TAU * u), "side": -1.0,
			"phase": u, "wind": 0.75 + 0.1 * sin(TAU * u * 2.0),
		}))
	# 14-16 alza la katana sobre el hombro: aviso del primer tajo.
	for i in 3:
		var t := (i + 1) / 3.0
		out.append(_pose({
			"hip": Vector2(-4.0 * t, 15 + 2 * t), "lean": lerpf(0.06, -0.12, t), "foot_f": Vector2(23, GROUND - 3 * t), "foot_b": Vector2(-23, GROUND),
			"grip": Vector2(9, -8).lerp(Vector2(2, -46), t), "ang": lerpf(-2.5, -2.55, t),
			"phase": 0.1 * i, "wind": -0.2 * t, "eyes": 1.0 + 0.6 * t,
		}))
	# 17-20 tajo hacia abajo.
	out.append(_pose({"hip": Vector2(8, 19), "lean": 0.3, "tilt": -0.12, "foot_f": Vector2(34, GROUND), "foot_b": Vector2(-28, GROUND), "grip": Vector2(44, -20), "ang": -0.35, "phase": 0.2, "wind": 1.0, "eyes": 1.6, "trail": [-2.5, -0.35]}))
	out.append(_pose({"hip": Vector2(10, 21), "lean": 0.38, "tilt": -0.16, "foot_f": Vector2(35, GROUND), "foot_b": Vector2(-29, GROUND), "grip": Vector2(42, 4), "ang": 0.42, "phase": 0.35, "wind": 1.1, "eyes": 1.5, "trail": [-1.7, 0.42]}))
	out.append(_pose({"hip": Vector2(9, 21), "lean": 0.36, "tilt": -0.14, "foot_f": Vector2(35, GROUND), "foot_b": Vector2(-29, GROUND), "grip": Vector2(38, 12), "ang": 0.56, "phase": 0.5, "wind": 0.6, "eyes": 1.3}))
	out.append(_pose({"hip": Vector2(6, 19), "lean": 0.26, "foot_f": Vector2(31, GROUND), "foot_b": Vector2(-26, GROUND), "grip": Vector2(32, 14), "ang": 0.5, "phase": 0.65, "wind": 0.2}))
	# 21-24 tajo de vuelta, de abajo arriba.
	out.append(_pose({"hip": Vector2(6, 21), "lean": 0.26, "foot_f": Vector2(31, GROUND), "foot_b": Vector2(-28, GROUND), "grip": Vector2(30, 16), "ang": 0.75, "phase": 0.0, "wind": 0.3, "eyes": 1.4, "side": -1.0}))
	out.append(_pose({"hip": Vector2(9, 17), "lean": 0.2, "tilt": 0.08, "foot_f": Vector2(34, GROUND), "foot_b": Vector2(-28, GROUND), "grip": Vector2(46, -20), "ang": -0.5, "phase": 0.15, "wind": 0.9, "eyes": 1.6, "side": -1.0, "trail": [0.9, -0.5]}))
	out.append(_pose({"hip": Vector2(8, 14), "lean": 0.06, "tilt": 0.14, "foot_f": Vector2(32, GROUND), "foot_b": Vector2(-26, GROUND), "grip": Vector2(32, -48), "ang": -1.4, "phase": 0.3, "wind": 0.6, "eyes": 1.5, "side": -1.0, "trail": [0.1, -1.4]}))
	out.append(_pose({"hip": Vector2(4, 14), "lean": 0.02, "tilt": 0.06, "foot_f": Vector2(27, GROUND), "foot_b": Vector2(-24, GROUND), "grip": Vector2(24, -44), "ang": -1.7, "phase": 0.45, "wind": 0.2, "side": -1.0}))
	# 25-28 envaina y se agacha: aviso del corte fulminante.
	out.append(_pose({"hip": Vector2(0, 18), "lean": 0.12, "grip": Vector2(24, 6), "ang": -2.7, "two": false, "hand_b": Vector2(-3, 12), "phase": 0.0, "eyes": 1.2}))
	out.append(_pose({"hip": Vector2(-3, 25), "lean": 0.34, "tilt": -0.2, "foot_f": Vector2(27, GROUND), "foot_b": Vector2(-30, GROUND), "sheathed": true, "phase": 0.12, "eyes": 1.5}))
	out.append(_pose({"hip": Vector2(-5, 29), "lean": 0.46, "tilt": -0.28, "foot_f": Vector2(29, GROUND), "foot_b": Vector2(-33, GROUND), "sheathed": true, "phase": 0.24, "eyes": 2.0, "aura": 0.6}))
	out.append(_pose({"hip": Vector2(-5, 30), "lean": 0.47, "tilt": -0.28, "foot_f": Vector2(29, GROUND), "foot_b": Vector2(-33, GROUND), "sheathed": true, "phase": 0.36, "eyes": 2.4, "aura": 1.0}))
	# 29-31 desenvaina y cruza: zancada larguisima con la hoja al frente.
	out.append(_pose({"hip": Vector2(12, 26), "lean": 0.62, "tilt": -0.36, "foot_f": Vector2(44, GROUND - 2), "foot_b": Vector2(-40, GROUND - 4), "grip": Vector2(56, -8), "ang": -0.06, "two": false, "hand_b": Vector2(-24, 8), "phase": 0.1, "wind": 1.6, "eyes": 2.0}))
	out.append(_pose({"hip": Vector2(12, 27), "lean": 0.64, "tilt": -0.38, "foot_f": Vector2(45, GROUND - 2), "foot_b": Vector2(-42, GROUND - 4), "grip": Vector2(57, -9), "ang": -0.1, "two": false, "hand_b": Vector2(-26, 6), "phase": 0.35, "wind": 1.7, "eyes": 2.0}))
	out.append(_pose({"hip": Vector2(8, 26), "lean": 0.4, "tilt": -0.2, "foot_f": Vector2(38, GROUND), "foot_b": Vector2(-34, GROUND), "grip": Vector2(50, -12), "ang": -0.16, "two": false, "hand_b": Vector2(-24, 6), "phase": 0.6, "wind": 0.7, "eyes": 1.4}))
	# 32-35 alza la katana al cielo: llama a los estandartes.
	for i in 4:
		var t := minf(1.0, (i + 1) / 3.0)
		out.append(_pose({
			"hip": Vector2(0, 14 - 3 * t), "lean": lerpf(0.06, -0.06, t), "tilt": 0.12 * t, "foot_f": Vector2(20, GROUND), "foot_b": Vector2(-20, GROUND),
			"grip": Vector2(9, -8).lerp(Vector2(20, -62), t), "ang": lerpf(-2.5, -1.48, t), "two": false, "hand_b": Vector2(-26, 4),
			"phase": 0.12 * i, "wind": 0.35 * t, "eyes": 1.0 + 0.9 * t, "aura": t,
		}))
	# 36-37 la baja señalando al frente.
	out.append(_pose({"hip": Vector2(6, 18), "lean": 0.24, "foot_f": Vector2(30, GROUND), "foot_b": Vector2(-24, GROUND), "grip": Vector2(50, -22), "ang": -0.1, "two": false, "hand_b": Vector2(-24, 2), "phase": 0.5, "wind": 0.9, "eyes": 1.8, "trail": [-1.5, -0.1]}))
	out.append(_pose({"hip": Vector2(6, 18), "lean": 0.24, "foot_f": Vector2(30, GROUND), "foot_b": Vector2(-24, GROUND), "grip": Vector2(50, -20), "ang": -0.06, "two": false, "hand_b": Vector2(-24, 2), "phase": 0.65, "wind": 0.5, "eyes": 1.5}))
	# 38 golpe recibido.
	out.append(_pose({"hip": Vector2(-6, 15), "lean": -0.22, "tilt": -0.2, "foot_f": Vector2(18, GROUND - 4), "foot_b": Vector2(-24, GROUND), "grip": Vector2(16, -8), "ang": -2.0, "phase": 0.3, "wind": -0.7, "eyes": 0.6}))
	# 39-46 muerte: clava la katana, cae de rodillas, inclina el casco y se deshace.
	out.append(_pose({"hip": Vector2(-6, 18), "lean": -0.18, "tilt": -0.28, "foot_f": Vector2(18, GROUND), "foot_b": Vector2(-24, GROUND), "grip": Vector2(22, -10), "ang": -1.7, "phase": 0.0, "wind": -0.6, "eyes": 1.8}))
	out.append(_pose({"hip": Vector2(-2, 32), "lean": 0.12, "tilt": 0.1, "foot_f": Vector2(22, GROUND), "foot_b": Vector2(-34, GROUND), "grip": Vector2(38, -22), "ang": 1.52, "phase": 0.15, "wind": -0.1, "eyes": 1.2}))
	out.append(_pose({"hip": Vector2(-3, 40), "lean": 0.2, "tilt": 0.24, "foot_f": Vector2(22, GROUND), "foot_b": Vector2(-38, GROUND), "grip": Vector2(38, -20), "ang": 1.54, "phase": 0.3, "eyes": 0.8}))
	for k in 5:
		out.append(_pose({
			"hip": Vector2(-3, 42), "lean": 0.26, "tilt": 0.46, "foot_f": Vector2(22, GROUND), "foot_b": Vector2(-39, GROUND),
			"grip": Vector2(38, -20), "ang": 1.55, "phase": 0.4, "eyes": [0.4, 0.0, 0.0, 0.0, 0.0][k], "burn": [0.0, 0.0, 0.26, 0.46, 0.68][k],
		}))
	return out


# Recorrido de un pie durante la zancada (u = 0..1).
func _step(u: float) -> Vector2:
	u = fposmod(u, 1.0)
	if u < 0.5:
		return Vector2(lerpf(25, -23, u * 2.0), GROUND)
	var k := (u - 0.5) * 2.0
	return Vector2(lerpf(-23, 25, smoothstep(0.0, 1.0, k)), GROUND - 12.0 * sin(PI * k))


# --------------------------------------------------------------------- dibujo
func _draw_pose(p: Dictionary) -> void:
	var b := Transform2D(p["lean"], CENTER + p["hip"] - Vector2(0, STANCE))
	var saya := _sheath_frame(b)
	var grip: Vector2 = CENTER + p["grip"]
	var k := Transform2D(p["ang"], Vector2(1.0, p["side"]), 0.0, grip)
	if p["sheathed"]:
		k = saya
		grip = saya.origin
	var hand_b: Vector2 = CENTER + p["hand_b"]
	if p["sheathed"]:
		hand_b = saya * Vector2(14, 0)
	elif p["two"]:
		hand_b = k * Vector2(-13, 0)
	if p["trail"] != null:
		_draw_trail(b * Vector2(4, -34), p["trail"])
	_draw_cape(b, p)
	_draw_arm(b * Vector2(-13, -38), hand_b)
	_draw_leg(b * Vector2(-8, 2), CENTER + p["foot_b"])
	_draw_leg(b * Vector2(8, 3), CENTER + p["foot_f"])
	_draw_sheath(saya)
	_draw_torso(b)
	_draw_skirt(b, p)
	_draw_shoulder(b * Transform2D(0.24, Vector2(-17, -43)))
	_draw_collar(b)
	_draw_head(b * Transform2D(p["tilt"], Vector2(4, -56)), p)
	_draw_katana(k, p["sheathed"])
	_draw_arm(b * Vector2(15, -38), grip)
	_draw_shoulder(b * Transform2D(-0.28, Vector2(20, -43)))
	if p["aura"] > 0.0:
		_draw_aura(p, k)
	_outline()
	if p["burn"] > 0.0:
		_dissolve(p["burn"], SPIRIT[4], SPIRIT[2])


# Lamina rigida: x a lo largo de la hoja, desde la guarda; y, hacia el filo.
func _draw_katana(k: Transform2D, sheathed: bool) -> void:
	if not sheathed:
		_paint(_poly(_smooth(k, [
			Vector2(5, -2.4), Vector2(34, -4.6), Vector2(64, -9.5), Vector2(92, -18.5), Vector2(89, -13), Vector2(64, -4.0), Vector2(34, 1.0), Vector2(5, 2.8),
		])), STEEL, 3.0, 0.0)
		for seg in [[Vector2(7, 1.4), Vector2(34, -0.4)], [Vector2(34, -0.4), Vector2(64, -5.4)], [Vector2(64, -5.4), Vector2(88, -14.0)]]:
			_dark(_cones([[k * seg[0], k * seg[1], 0.7, 0.6]], 0.0, 0.0), STEEL[4])
	_paint(_cones([[k * Vector2(-20, 1), k * Vector2(3, 0), 2.6, 2.7]], 0.0, 0.0), CLOTH, 2.8, 0.0)
	for i in 4:
		_dark(_cones([[k * Vector2(-16 + 5 * i, -1.6), k * Vector2(-14 + 5 * i, 2.0), 0.6, 0.6]], 0.0, 0.0), ROPE[2])
	_paint(_cones([[k * Vector2(4, -5), k * Vector2(4, 5), 1.7, 1.7]], 0.0, 0.0), GOLD, 2.0, 0.0)


# La vaina cruza la cadera con la boca delante; envainada, la katana sale por ahi.
func _sheath_frame(b: Transform2D) -> Transform2D:
	return b * Transform2D(PI - 0.32, Vector2(1.0, -1.0), 0.0, Vector2(18, -6))


func _draw_sheath(s: Transform2D) -> void:
	_paint(_cones([[s * Vector2(8, 0), s * Vector2(38, -3), 3.0, 2.8], [s * Vector2(38, -3), s * Vector2(82, -14), 2.8, 2.4]], 0.0, 0.0), CLOTH, 3.0, 0.0)
	_paint(_cones([[s * Vector2(79, -13), s * Vector2(84, -15), 2.9, 2.5]], 0.0, 0.0), GOLD, 2.6, 0.0)
	_paint(_cones([[s * Vector2(7, 0), s * Vector2(10, 0), 3.4, 3.4]], 0.0, 0.0), GOLD, 3.0, 0.0)


# Estela del tajo: media luna azul que se afila hacia donde empezo el golpe.
func _draw_trail(pivot: Vector2, span: Array) -> void:
	var from: float = span[0]
	var total: float = span[1] - span[0]
	for y in cell.y:
		for x in cell.x:
			var v := Vector2(x, y) - pivot
			var t := fposmod((v.angle() - from) * signf(total), TAU) / absf(total)
			if t > 1.0:
				continue
			var r := v.length()
			# Se afila en los dos extremos.
			var width := lerpf(3.0, 44.0, t) * sqrt(maxf(0.0, 1.0 - pow(maxf(0.0, t - 0.72) / 0.28, 2.0)))
			var k := (r - lerpf(112.0, 92.0, t) + width * 0.5) / maxf(width, 0.5)
			k += 0.2 * (_noise(v.angle() * 9.0, r * 0.12) - 0.5)
			if k > 0.0 and k < 1.0:
				_img.set_pixel(x, y, SPIRIT[clampi(int((0.2 + 0.8 * t) * (0.3 + k * 0.8) * SPIRIT.size()), 0, 5)])


# Capa en tiras que caen de los hombros; el borde de abajo lleva ribete dorado.
func _draw_cape(b: Transform2D, p: Dictionary) -> void:
	var a: float = TAU * p["phase"]
	var wind: float = p["wind"]
	var floor_y := CENTER.y + GROUND + 1.0
	for layer in 2:
		var n := 6
		var hems := []
		for i in n:
			var t := i / float(n - 1)
			var wave := sin(a - t * 2.4 + layer * 1.3) * (2.6 + absf(wind))
			var top := Vector2(lerpf(-17, 19, t), -46)
			var long: float = [78, 86, 90, 90, 86, 78][i] + (4.0 if layer == 0 else 0.0)
			var spread := lerpf(-46, 40, t) if layer == 0 else lerpf(-42, 10, t)
			var hem := Vector2(spread - 38.0 * wind * (1.0 - 0.45 * t) + wave, -46 + long * (1.0 - 0.2 * minf(absf(wind), 1.7)))
			var knee := top.lerp(hem, 0.45) + Vector2(-4.0 + wave * 0.3, 4.0)
			var pts := [b * top, b * knee, b * hem]
			for k in 3:
				pts[k].y = minf(pts[k].y, floor_y)
			_paint(_cones([[pts[0], pts[1], 6.0, 9.5], [pts[1], pts[2], 9.5, 9.0]], 2.0, 0.0), NAVY_IN if layer == 0 else NAVY, 9.0, 0.08)
			hems.append(pts[2])
		if layer == 1 or absf(wind) < 0.5:
			for i in n - 1:
				_paint(_cones([[hems[i] + Vector2(0, 7), hems[i + 1] + Vector2(0, 7), 1.7, 1.7]], 0.0, 0.0), GOLD, 1.8, 0.0)


func _draw_leg(from: Vector2, foot: Vector2) -> void:
	var knee := _joint(from, foot, 28.0, 28.0, 1.0)
	_paint(_cones([[from, knee, 9.0, 7.0]], 0.0, 0.0), CLOTH, 7.0, 0.1)
	_paint(_cones([[knee, foot, 6.0, 4.6]], 0.0, 0.0), CLOTH, 5.0, 0.05)
	# Espinillera de laminas, con ribete dorado en la rodilla.
	var down := (foot - knee).normalized()
	var s := Transform2D(down, -down.orthogonal(), knee)
	_paint(_poly(PackedVector2Array([s * Vector2(0, -6.6), s * Vector2(24, -4.6), s * Vector2(24, 4.0), s * Vector2(0, 5.6)])), RED, 5.0, 0.0)
	for y in [-2.2, 1.6]:
		_dark(_cones([[s * Vector2(3, y), s * Vector2(23, y * 0.8), 0.5, 0.5]], 0.0, 0.0), RED[0])
	_paint(_cones([[s * Vector2(-2, -3.4), s * Vector2(-2, 3.4), 5.0, 5.0]], 0.0, 0.0), RED, 5.0, 0.0)
	_paint(_cones([[s * Vector2(4, -5.8), s * Vector2(4, 5.0), 1.1, 1.1]], 0.0, 0.0), GOLD, 1.4, 0.0)
	_paint(_cones([[foot + Vector2(-3, 0), foot + Vector2(10, 2), 4.6, 3.0]], 0.0, 0.0), CLOTH, 4.0, 0.0)
	_paint(_cones([[foot + Vector2(-4, 3.4), foot + Vector2(12, 3.8), 1.3, 1.3]], 0.0, 0.0), LEATHER, 1.6, 0.0)


func _draw_arm(from: Vector2, hand: Vector2) -> void:
	var to := from + (hand - from).limit_length(47.0)
	var elbow := _joint(from, to, 24.0, 24.0, -1.0)
	_paint(_cones([[from, elbow, 7.0, 5.6]], 0.0, 0.0), CLOTH, 6.0, 0.08)
	_paint(_cones([[elbow, hand, 5.4, 4.0]], 0.0, 0.0), CLOTH, 5.0, 0.05)
	var s := Transform2D((hand - elbow).angle(), elbow)
	var long := elbow.distance_to(hand)
	_paint(_poly(PackedVector2Array([s * Vector2(2, -5.8), s * Vector2(long - 5, -4.6), s * Vector2(long - 5, 4.6), s * Vector2(2, 5.8)])), RED, 4.6, 0.0)
	_dark(_cones([[s * Vector2(4, 0.8), s * Vector2(long - 6, 0.8), 0.5, 0.5]], 0.0, 0.0), RED[0])
	_paint(_cones([[s * Vector2(long - 5, -4.4), s * Vector2(long - 5, 4.4), 1.0, 1.0]], 0.0, 0.0), GOLD, 1.3, 0.0)
	_paint(_cones([[hand, hand, 4.7, 4.7]], 0.0, 0.0), LEATHER, 4.4, 0.0)


# Laminas lacadas, de arriba abajo: cada fila solapa la siguiente.
func _lamellar(t: Transform2D, top: float, bottom: float, height: float, rows: int) -> void:
	var step := height / rows
	for i in range(rows - 1, -1, -1):
		var w0 := lerpf(top, bottom, i / float(rows))
		var w1 := lerpf(top, bottom, (i + 1.0) / rows)
		_paint(_poly(PackedVector2Array([
			t * Vector2(-w0, i * step), t * Vector2(w0, i * step), t * Vector2(w1, (i + 1) * step + 1.0), t * Vector2(-w1, (i + 1) * step + 1.0),
		])), RED, 3.2, 0.0)
		_dark(_cones([[t * Vector2(-w1 + 1, (i + 1) * step), t * Vector2(w1 - 1, (i + 1) * step), 0.6, 0.6]], 0.0, 0.0), RED[0])
		for x in range(int(-w1) + 3, int(w1) - 1, 5):
			_dark(_cones([[t * Vector2(x, (i + 0.5) * step), t * Vector2(x, (i + 0.5) * step), 0.7, 0.7]], 0.0, 0.0), RED[1])
	_paint(_cones([[t * Vector2(-bottom, height + 0.6), t * Vector2(bottom, height + 0.6), 1.2, 1.2]], 0.0, 0.0), GOLD, 1.4, 0.0)


func _draw_torso(b: Transform2D) -> void:
	_paint(_cones([[b * Vector2(0, -38), b * Vector2(0, -4), 18.0, 13.0]], 0.0, 0.0), CLOTH, 12.0, 0.05)
	_lamellar(b * Transform2D(0.0, Vector2(1, -44)), 16.0, 14.0, 34.0, 5)
	for x in [-9, 11]:
		_paint(_cones([[b * Vector2(x, -44), b * Vector2(x, -38), 2.0, 2.0]], 0.0, 0.0), GOLD, 2.0, 0.0)


# Faldar: tres placas que cuelgan, y encima el cordon blanco anudado.
func _draw_skirt(b: Transform2D, p: Dictionary) -> void:
	var wind: float = p["wind"]
	for i in [0, 2, 1]:
		var hang: float = 0.3 * (1 - i) + 0.16 * wind
		_lamellar(b * Transform2D(hang, Vector2(-13 + 13.5 * i, -5)), 7.6, 9.0, 25.0, 4)
	_paint(_cones([[b * Vector2(-15, -8), b * Vector2(16, -7), 3.4, 3.4]], 0.0, 0.0), ROPE, 3.2, 0.1)
	var sway := 2.0 * sin(TAU * p["phase"]) - 7.0 * wind
	for end in [Vector2(3, 12), Vector2(10, 10)]:
		_paint(_cones([[b * Vector2(6, -7), b * (end + Vector2(sway, 0)), 1.9, 1.5]], 0.0, 0.0), ROPE, 1.9, 0.0)
	_paint(_cones([[b * Vector2(3, -7), b * Vector2(9, -7), 3.2, 3.2]], 0.0, 0.0), ROPE, 3.0, 0.0)


func _draw_shoulder(s: Transform2D) -> void:
	_lamellar(s * Transform2D(0.0, Vector2(0, -3)), 9.0, 12.5, 25.0, 4)
	_paint(_cones([[s * Vector2(-9, -3), s * Vector2(9, -3), 2.2, 2.2]], 0.0, 0.0), GOLD, 2.2, 0.0)


# El cuello de la capa rodea los hombros y se cierra con dos broches.
func _draw_collar(b: Transform2D) -> void:
	_paint(_cones([[b * Vector2(-17, -45), b * Vector2(2, -41), 5.0, 5.4], [b * Vector2(2, -41), b * Vector2(19, -46), 5.4, 4.8]], 2.0, 0.0), NAVY, 5.0, 0.12)
	for x in [-11, 15]:
		_paint(_cones([[b * Vector2(x, -41), b * Vector2(x, -41), 2.6, 2.6]], 0.0, 0.0), GOLD, 2.6, 0.0)


func _draw_head(h: Transform2D, p: Dictionary) -> void:
	# Cubrenuca de laminas, a los dos lados de la cara.
	for side in [-1.0, 1.0]:
		_paint(_poly(PackedVector2Array([h * Vector2(9 * side + 1, -8), h * Vector2(21 * side + 1, 2), h * Vector2(20 * side + 1, 10), h * Vector2(10 * side + 1, 8)])), RED, 4.0, 0.0)
		_dark(_cones([[h * Vector2(11 * side + 1, 1), h * Vector2(20 * side + 1, 5), 0.6, 0.6]], 0.0, 0.0), RED[0])
		_paint(_cones([[h * Vector2(11 * side + 1, 9), h * Vector2(20 * side + 1, 11), 1.0, 1.0]], 0.0, 0.0), GOLD, 1.3, 0.0)
	# Cara en sombra y mascara con colmillos.
	_dark(_cones([[h * Vector2(3, -2), h * Vector2(4, 5), 10.0, 8.0]], 0.0, 0.0), DARK)
	_paint(_poly(_smooth(h, [Vector2(-6, 2), Vector2(3, 4), Vector2(13, 2), Vector2(12, 10), Vector2(4, 15), Vector2(-4, 10)])), RED, 4.0, 0.0)
	_dark(_cones([[h * Vector2(0, 9), h * Vector2(8, 9), 1.5, 1.5]], 0.0, 0.0), DARK)
	for x in [0, 8]:
		_dark(_cones([[h * Vector2(x, 10), h * Vector2(x, 7), 0.9, 0.5]], 0.0, 0.0), ROPE[3])
	_paint(_cones([[h * Vector2(4, 1), h * Vector2(5, 5), 1.4, 2.0]], 0.0, 0.0), RED, 2.0, 0.0)
	# Ojos azules encendidos.
	var e: float = p["eyes"]
	if e > 0.0:
		for x in [-1.0, 9.0]:
			_dark(_cones([[h * Vector2(x - 2.4, -1.6), h * Vector2(x + 2.4, -0.6), 0.9 + 0.5 * e, 0.8 + 0.5 * e]], 0.0, 0.0), SPIRIT[2])
			_dark(_cones([[h * Vector2(x - 1.2, -1.2), h * Vector2(x + 1.4, -0.8), 0.5 + 0.3 * e, 0.5 + 0.3 * e]], 0.0, 0.0), SPIRIT[4])
	# Casco: cupula de acero con nervios, visera roja y cuernos dorados.
	_paint(_poly(_smooth(h, [Vector2(-12, -6), Vector2(-10, -17), Vector2(2, -23), Vector2(14, -17), Vector2(17, -6), Vector2(3, -4)])), CLOTH, 9.0, 0.0)
	for x in [-6, 1, 8]:
		_dark(_cones([[h * Vector2(x, -7), h * Vector2(x * 0.5 + 1, -20), 0.6, 0.5]], 0.0, 0.0), CLOTH[3])
	_paint(_cones([[h * Vector2(-13, -5), h * Vector2(4, -7), 2.4, 3.0], [h * Vector2(4, -7), h * Vector2(19, -5), 3.0, 2.2]], 1.0, 0.0), RED, 3.0, 0.0)
	for side in [-1.0, 1.0]:
		var pts := [Vector2(4 + 2 * side, -11), Vector2(4 + 11 * side, -15), Vector2(4 + 17 * side, -24), Vector2(4 + 15 * side, -36)]
		for i in 3:
			_paint(_cones([[h * pts[i], h * pts[i + 1], [2.9, 2.7, 2.2][i], [2.7, 2.2, 0.6][i]]], 0.0, 0.0), GOLD, 2.6, 0.0)
	_paint(_cones([[h * Vector2(4, -12), h * Vector2(4, -12), 4.0, 4.0]], 0.0, 0.0), GOLD, 4.0, 0.0)
	_dark(_cones([[h * Vector2(4, -12), h * Vector2(4, -12), 1.5, 1.5]], 0.0, 0.0), SPIRIT[3] if e > 1.0 else RED[2])


# Chispas azules que suben hacia la hoja.
func _draw_aura(p: Dictionary, k: Transform2D) -> void:
	var power: float = p["aura"]
	for i in int(12 * power):
		var u := fposmod(_hash(i, 4) + p["phase"], 1.0)
		var at := CENTER + Vector2(lerpf(-46, 50, _hash(i, 7)), lerpf(GROUND, -70, u))
		_spark(at, 1 if i % 3 else 2, SPIRIT[5], SPIRIT[3])
	if not p["sheathed"]:
		_spark(k * Vector2(90, -17), 5, SPIRIT[5], SPIRIT[3])
