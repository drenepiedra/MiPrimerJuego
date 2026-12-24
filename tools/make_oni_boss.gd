extends "res://tools/boss_painter.gd"

# Dibuja la hoja del Portaestandarte, jefe del Campo de las Banderas Rotas: un
# oni de piel roja con cuernos amarillos, melena morada, coraza roja sobre malla
# negra y un espadon. Lleva atado a la espalda lo que queda de su bandera.
# Mira a la derecha. El espadon es rigido: _draw_blade usa siempre la misma forma
# y solo la gira.
# Ejecutar: godot --headless --path . --script res://tools/make_oni_boss.gd
# y despues tools/build_sprite_frames.gd (alli se repiten la celda y las columnas).

const OUT := "res://assets/enemies/portaestandarte/portaestandarte.png"
const COLS := 8
const CENTER := Vector2(150, 154)
const GROUND := 62.0  # suelo respecto a CENTER

const RED: Array[Color] = [
	Color8(58, 14, 24), Color8(94, 22, 30), Color8(136, 32, 38), Color8(176, 46, 46), Color8(212, 78, 64), Color8(244, 136, 104),
]
const SKIN: Array[Color] = [
	Color8(84, 16, 26), Color8(130, 26, 34), Color8(178, 42, 44), Color8(216, 70, 58), Color8(246, 120, 86),
]
const GOLD: Array[Color] = [
	Color8(138, 78, 20), Color8(196, 132, 26), Color8(240, 192, 44), Color8(255, 228, 84), Color8(255, 248, 176),
]
const MANE: Array[Color] = [Color8(30, 18, 42), Color8(48, 30, 62), Color8(70, 46, 86), Color8(98, 68, 114), Color8(136, 100, 148)]
const CLOTH: Array[Color] = [Color8(16, 12, 20), Color8(26, 21, 32), Color8(40, 33, 48), Color8(62, 52, 72)]
const FLAG: Array[Color] = [Color8(46, 14, 32), Color8(74, 22, 42), Color8(108, 34, 52), Color8(144, 54, 62)]
const STEEL: Array[Color] = [Color8(62, 18, 28), Color8(96, 28, 36), Color8(128, 38, 42), Color8(158, 52, 50)]
const EDGE: Array[Color] = [Color8(214, 74, 62), Color8(250, 150, 112), Color8(255, 222, 190)]
const ROPE: Array[Color] = [Color8(118, 104, 98), Color8(170, 156, 140), Color8(214, 204, 184), Color8(244, 238, 222)]
const LEATHER: Array[Color] = [Color8(62, 34, 32), Color8(96, 54, 44), Color8(134, 80, 60), Color8(172, 112, 82)]
const SPIRIT: Array[Color] = [
	Color8(110, 16, 30), Color8(186, 34, 34), Color8(236, 84, 40), Color8(255, 164, 62), Color8(255, 226, 128), Color8(255, 252, 226),
]
const STANCE := 6.0  # sube el cuerpo entero: piernas mas largas
const DARK := Color8(22, 12, 20)


func _initialize() -> void:
	cell = Vector2i(320, 240)
	outline = Color8(13, 8, 16)
	line = Color8(34, 12, 24)
	_save_sheet(OUT, _poses(), COLS, _draw_pose)


# ---------------------------------------------------------------------- poses
# hip: cadera respecto a CENTER. foot_f/foot_b: tobillos. grip: mano delantera
# sobre la empuñadura. ang: direccion de la hoja. two: la otra mano tambien la
# sujeta. behind: el espadon cruza por detras de la cintura en la mano trasera,
# y la delantera (hand_b) queda libre.
func _pose(over := {}) -> Dictionary:
	var p := {
		"hip": Vector2(0, 14), "lean": 0.06, "tilt": 0.0,
		"foot_f": Vector2(21, GROUND), "foot_b": Vector2(-20, GROUND),
		"grip": Vector2(9, -8), "ang": -2.5, "two": true, "side": 1.0, "hand_b": Vector2(-22, -2),
		"behind": false, "phase": 0.0, "wind": 0.0, "eyes": 1.0,
		"trail": null, "burn": 0.0, "aura": 0.0,
	}
	p.merge(over, true)
	return p


func _poses() -> Array:
	var out := []
	# 0-5 en guardia: el espadon cruzado a la cintura y la garra en alto.
	for i in 6:
		var a := TAU * i / 6.0
		out.append(_pose({
			"hip": Vector2(0, 14.5 + 1.5 * sin(a)), "lean": 0.06 + 0.015 * sin(a - 0.6), "tilt": 0.02 * sin(a - 1.2),
			"behind": true, "two": false, "grip": Vector2(-33, 9 + 1.4 * sin(a - 0.5)), "ang": 0.03, "foot_f": Vector2(27, GROUND), "foot_b": Vector2(-26, GROUND), "hand_b": Vector2(50, -48 + 2.0 * sin(a - 0.9)), "phase": i / 6.0,
		}))
	# 6-13 camina con peso, el espadon bajo y atras.
	for i in 8:
		var u := i / 8.0
		out.append(_pose({
			"hip": Vector2(2, 14.0 + 2.2 * cos(TAU * u * 2.0)), "lean": 0.17, "tilt": -0.06,
			"foot_f": _step(u), "foot_b": _step(u + 0.5),
			"grip": Vector2(12 + 2.0 * sin(TAU * u), 10 + 1.2 * cos(TAU * u * 2.0)), "ang": 2.86 + 0.03 * sin(TAU * u), "side": -1.0,
			"phase": u, "wind": 0.75 + 0.1 * sin(TAU * u * 2.0),
		}))
	# 14-16 alza el espadon sobre el hombro: aviso del primer tajo.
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
	out.append(_pose({"hip": Vector2(6, 21), "lean": 0.26, "foot_f": Vector2(31, GROUND), "foot_b": Vector2(-28, GROUND), "grip": Vector2(30, 14), "ang": 0.6, "phase": 0.0, "wind": 0.3, "eyes": 1.4, "side": -1.0}))
	out.append(_pose({"hip": Vector2(9, 17), "lean": 0.2, "tilt": 0.08, "foot_f": Vector2(34, GROUND), "foot_b": Vector2(-28, GROUND), "grip": Vector2(46, -20), "ang": -0.5, "phase": 0.15, "wind": 0.9, "eyes": 1.6, "side": -1.0, "trail": [0.9, -0.5]}))
	out.append(_pose({"hip": Vector2(8, 14), "lean": 0.06, "tilt": 0.14, "foot_f": Vector2(32, GROUND), "foot_b": Vector2(-26, GROUND), "grip": Vector2(34, -38), "ang": -1.3, "phase": 0.3, "wind": 0.6, "eyes": 1.5, "side": -1.0, "trail": [0.1, -1.3]}))
	out.append(_pose({"hip": Vector2(4, 14), "lean": 0.02, "tilt": 0.06, "foot_f": Vector2(27, GROUND), "foot_b": Vector2(-24, GROUND), "grip": Vector2(26, -36), "ang": -1.7, "phase": 0.45, "wind": 0.2, "side": -1.0}))
	# 25-28 se agacha con el espadon atras: aviso del corte fulminante.
	out.append(_pose({"hip": Vector2(0, 18), "lean": 0.12, "grip": Vector2(4, 10), "ang": 2.75, "side": -1.0, "phase": 0.0, "eyes": 1.2}))
	out.append(_pose({"hip": Vector2(-3, 25), "lean": 0.34, "tilt": -0.2, "foot_f": Vector2(27, GROUND), "foot_b": Vector2(-30, GROUND), "grip": Vector2(-6, 16), "ang": 2.95, "side": -1.0, "phase": 0.12, "eyes": 1.5}))
	out.append(_pose({"hip": Vector2(-5, 29), "lean": 0.46, "tilt": -0.28, "foot_f": Vector2(29, GROUND), "foot_b": Vector2(-33, GROUND), "grip": Vector2(-12, 20), "ang": 3.02, "side": -1.0, "phase": 0.24, "eyes": 2.0, "aura": 0.6}))
	out.append(_pose({"hip": Vector2(-5, 30), "lean": 0.47, "tilt": -0.28, "foot_f": Vector2(29, GROUND), "foot_b": Vector2(-33, GROUND), "grip": Vector2(-14, 21), "ang": 3.04, "side": -1.0, "phase": 0.36, "eyes": 2.4, "aura": 1.0}))
	# 29-31 cruza de una zancada larguisima con la hoja al frente.
	out.append(_pose({"hip": Vector2(12, 26), "lean": 0.62, "tilt": -0.36, "foot_f": Vector2(44, GROUND - 2), "foot_b": Vector2(-40, GROUND - 4), "grip": Vector2(56, -8), "ang": -0.06, "two": false, "hand_b": Vector2(-24, 8), "phase": 0.1, "wind": 1.6, "eyes": 2.0}))
	out.append(_pose({"hip": Vector2(12, 27), "lean": 0.64, "tilt": -0.38, "foot_f": Vector2(45, GROUND - 2), "foot_b": Vector2(-42, GROUND - 4), "grip": Vector2(57, -9), "ang": -0.1, "two": false, "hand_b": Vector2(-26, 6), "phase": 0.35, "wind": 1.7, "eyes": 2.0}))
	out.append(_pose({"hip": Vector2(8, 26), "lean": 0.4, "tilt": -0.2, "foot_f": Vector2(38, GROUND), "foot_b": Vector2(-34, GROUND), "grip": Vector2(50, -12), "ang": -0.16, "two": false, "hand_b": Vector2(-24, 6), "phase": 0.6, "wind": 0.7, "eyes": 1.4}))
	# 32-35 alza el espadon al cielo: llama a los estandartes.
	for i in 4:
		var t := minf(1.0, (i + 1) / 3.0)
		out.append(_pose({
			"hip": Vector2(0, 14 - 3 * t), "lean": lerpf(0.06, -0.06, t), "tilt": 0.12 * t, "foot_f": Vector2(20, GROUND), "foot_b": Vector2(-20, GROUND),
			"grip": Vector2(9, -8).lerp(Vector2(24, -40), t), "ang": lerpf(-2.5, -1.48, t), "two": false, "hand_b": Vector2(-26, 4),
			"phase": 0.12 * i, "wind": 0.35 * t, "eyes": 1.0 + 0.9 * t, "aura": t,
		}))
	# 36-37 la baja señalando al frente.
	out.append(_pose({"hip": Vector2(6, 18), "lean": 0.24, "foot_f": Vector2(30, GROUND), "foot_b": Vector2(-24, GROUND), "grip": Vector2(50, -22), "ang": -0.1, "two": false, "hand_b": Vector2(-24, 2), "phase": 0.5, "wind": 0.9, "eyes": 1.8, "trail": [-1.5, -0.1]}))
	out.append(_pose({"hip": Vector2(6, 18), "lean": 0.24, "foot_f": Vector2(30, GROUND), "foot_b": Vector2(-24, GROUND), "grip": Vector2(50, -20), "ang": -0.06, "two": false, "hand_b": Vector2(-24, 2), "phase": 0.65, "wind": 0.5, "eyes": 1.5}))
	# 38 golpe recibido.
	out.append(_pose({"hip": Vector2(-6, 15), "lean": -0.22, "tilt": -0.2, "foot_f": Vector2(18, GROUND - 4), "foot_b": Vector2(-24, GROUND), "grip": Vector2(16, -8), "ang": -2.0, "phase": 0.3, "wind": -0.7, "eyes": 0.6}))
	# 39-46 muerte: clava el espadon, cae de rodillas, inclina la cabeza y se deshace.
	out.append(_pose({"hip": Vector2(-6, 18), "lean": -0.18, "tilt": -0.28, "foot_f": Vector2(18, GROUND), "foot_b": Vector2(-24, GROUND), "grip": Vector2(22, -10), "ang": -1.7, "phase": 0.0, "wind": -0.6, "eyes": 1.8}))
	out.append(_pose({"hip": Vector2(-2, 32), "lean": 0.12, "tilt": 0.1, "foot_f": Vector2(22, GROUND), "foot_b": Vector2(-34, GROUND), "grip": Vector2(38, -22), "ang": 1.52, "phase": 0.15, "wind": -0.1, "eyes": 1.2}))
	out.append(_pose({"hip": Vector2(-3, 40), "lean": 0.2, "tilt": 0.24, "foot_f": Vector2(22, GROUND), "foot_b": Vector2(-38, GROUND), "grip": Vector2(38, -20), "ang": 1.54, "phase": 0.3, "eyes": 0.8}))
	for k in 5:
		out.append(_pose({
			"hip": Vector2(-3, 42), "lean": 0.26, "tilt": 0.46, "foot_f": Vector2(22, GROUND), "foot_b": Vector2(-39, GROUND),
			"grip": Vector2(38, -20), "ang": 1.55, "phase": 0.4, "eyes": [0.4, 0.0, 0.0, 0.0, 0.0][k], "burn": [0.0, 0.0, 0.26, 0.46, 0.68][k],
		}))
	# 47-50 duelo: planta los pies, el espadon cruzado, y llama con la garra.
	for i in 4:
		var a := TAU * i / 4.0
		out.append(_pose({
			"hip": Vector2(0, 21), "lean": 0.02, "tilt": 0.1, "foot_f": Vector2(29, GROUND), "foot_b": Vector2(-30, GROUND),
			"behind": true, "two": false, "grip": Vector2(-33, 14), "ang": 0.0, "hand_b": Vector2(54 + 4.0 * sin(a), -36 - 6.0 * sin(a)),
			"phase": i / 4.0, "eyes": 2.0, "aura": 0.8,
		}))
	# 51-53 giro completo: la hoja pasa delante, detras y vuelve.
	out.append(_pose({"hip": Vector2(2, 24), "lean": 0.24, "foot_f": Vector2(32, GROUND), "foot_b": Vector2(-28, GROUND), "grip": Vector2(36, 4), "ang": 0.12, "phase": 0.1, "wind": 1.2, "eyes": 1.8}))
	out.append(_pose({"hip": Vector2(0, 24), "lean": -0.1, "tilt": -0.1, "foot_f": Vector2(28, GROUND), "foot_b": Vector2(-32, GROUND), "grip": Vector2(-18, 2), "ang": 3.05, "side": -1.0, "phase": 0.4, "wind": -1.2, "eyes": 1.8}))
	out.append(_pose({"hip": Vector2(4, 23), "lean": 0.3, "foot_f": Vector2(34, GROUND), "foot_b": Vector2(-28, GROUND), "grip": Vector2(40, 0), "ang": -0.05, "phase": 0.7, "wind": 1.0, "eyes": 1.6}))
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
	var grip: Vector2 = CENTER + p["grip"]
	var k := Transform2D(p["ang"], Vector2(1.0, p["side"]), 0.0, grip)
	var hand_b: Vector2 = CENTER + p["hand_b"]
	if p["two"]:
		hand_b = k * Vector2(-15, 0)
	var behind: bool = p["behind"]
	if p["trail"] != null:
		_draw_trail(b * Vector2(4, -34), p["trail"])
	_draw_flag(b, p)
	_draw_mane_back(b, p)
	if behind:
		_draw_blade(k)
	_draw_arm(b * Vector2(-18, -38), grip if behind else hand_b)
	_draw_leg(b * Vector2(-9, 1), CENTER + p["foot_b"], -1.0)
	_draw_leg(b * Vector2(9, 1), CENTER + p["foot_f"], 1.0)
	_draw_torso(b)
	_draw_skirt(b, p)
	_draw_shoulder(b * Transform2D(0.34, Vector2(-20, -43)))
	_draw_mane_front(b)
	_draw_head(b * Transform2D(p["tilt"], Vector2(5, -58)), p)
	if not behind:
		_draw_blade(k)
	_draw_arm(b * Vector2(19, -38), hand_b if behind else grip, behind)
	_draw_shoulder(b * Transform2D(-0.34, Vector2(23, -43)))
	if p["aura"] > 0.0:
		_draw_aura(p, k)
	_outline()
	if p["burn"] > 0.0:
		_dissolve(p["burn"], SPIRIT[4], SPIRIT[2])


# Espadon rigido: x a lo largo de la hoja, desde la guarda; y, hacia el filo.
func _draw_blade(k: Transform2D) -> void:
	_paint(_poly(PackedVector2Array([
		k * Vector2(6, -6.5), k * Vector2(86, -7.5), k * Vector2(104, -13), k * Vector2(98, 1), k * Vector2(90, 6.5), k * Vector2(6, 6.5),
	])), STEEL, 4.0, 0.0)
	# Filo a la luz, con dos mellas de la guerra.
	_paint(_poly(PackedVector2Array([
		k * Vector2(8, 3), k * Vector2(38, 3), k * Vector2(41, 5), k * Vector2(44, 3), k * Vector2(66, 2.6), k * Vector2(68, 4.6), k * Vector2(71, 2.6),
		k * Vector2(88, 2), k * Vector2(103, -11), k * Vector2(98, 1), k * Vector2(90, 6.5), k * Vector2(8, 6.5),
	])), EDGE, 1.6, 0.0)
	# Canal y tres sellos dorados grabados.
	_dark(_cones([[k * Vector2(12, -2.4), k * Vector2(82, -3), 0.7, 0.7]], 0.0, 0.0), STEEL[0])
	for i in 3:
		_dark(_cones([[k * Vector2(18 + 9 * i, -2.4), k * Vector2(20 + 9 * i, -2.4), 1.2, 1.2]], 0.0, 0.0), GOLD[1])
	_paint(_cones([[k * Vector2(-26, 0), k * Vector2(3, 0), 2.8, 2.9]], 0.0, 0.0), LEATHER, 2.8, 0.0)
	for i in 5:
		_dark(_cones([[k * Vector2(-22 + 5 * i, -2), k * Vector2(-20 + 5 * i, 2.2), 0.6, 0.6]], 0.0, 0.0), GOLD[1])
	_paint(_cones([[k * Vector2(4, -8), k * Vector2(4, 8), 2.6, 2.6]], 0.0, 0.0), MANE, 2.8, 0.0)
	for y in [-8.0, 8.0]:
		_dark(_cones([[k * Vector2(4, y), k * Vector2(4, y), 1.3, 1.3]], 0.0, 0.0), GOLD[3])
	# Tira de tela en el pomo.
	var pommel := k * Vector2(-27, 0)
	_paint(_cones([[pommel, pommel, 3.4, 3.4]], 0.0, 0.0), MANE, 3.0, 0.0)
	_paint(_cones([[pommel, pommel + Vector2(-3, 13), 1.8, 1.0]], 0.0, 0.0), FLAG, 1.8, 0.0)


# Estela del tajo: media luna de brasas que se afila hacia donde empezo el golpe.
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


# Lo que queda de su bandera, atado a la espalda: tiras rotas de largo desigual.
func _draw_flag(b: Transform2D, p: Dictionary) -> void:
	var a: float = TAU * p["phase"]
	var wind: float = p["wind"]
	var floor_y := CENTER.y + GROUND - 2.0
	for i in 5:
		var t := i / 4.0
		var wave := sin(a - t * 2.6) * (2.4 + absf(wind))
		var top := b * Vector2(lerpf(-16, 8, t), -40)
		var long: float = [62, 84, 58, 76, 52][i]
		var hem := b * Vector2(lerpf(-46, -10, t) - 34.0 * wind * (1.0 - 0.4 * t) + wave, -40 + long * (1.0 - 0.22 * minf(absf(wind), 1.7)))
		var knee := top.lerp(hem, 0.45) + Vector2(-4.0 + wave * 0.3, 3.0)
		knee.y = minf(knee.y, floor_y)
		hem.y = minf(hem.y, floor_y)
		_paint(_cones([[top, knee, 6.0, 7.0], [knee, hem, 7.0, 2.0]], 2.0, 0.6), FLAG, 6.0, 0.12)
		if i in [1, 3]:
			_dark(_cones([[knee + Vector2(-2, 6), knee + Vector2(3, 7), 1.3, 1.3]], 0.0, 0.0), ROPE[1])


# Melena: mechones que caen por la espalda, y delante un cuello en picos.
func _draw_mane_back(b: Transform2D, p: Dictionary) -> void:
	var a: float = TAU * p["phase"]
	for i in 6:
		var t := i / 5.0
		var tip := Vector2(lerpf(-34, 14, t) - 12.0 * p["wind"] + 1.8 * sin(a - t * 2.0), [-26, -18, -15, -17, -22, -30][i])
		_paint(_cones([[b * Vector2(lerpf(-4, 10, t), -68), b * Vector2(lerpf(-20, 16, t), -46), 8.0, 7.6], [b * Vector2(lerpf(-20, 16, t), -46), b * tip, 7.6, 1.2]], 2.0, 0.5), MANE, 7.0, 0.25)


func _draw_mane_front(b: Transform2D) -> void:
	for q in [[-17, -26], [-9, -23], [12, -25], [20, -30], [2, -18]]:
		_paint(_cones([[b * Vector2(q[0] * 0.7 + 1, -47), b * Vector2(q[0], q[1]), 6.6, 0.9]], 0.0, 0.0), MANE, 5.0, 0.25)


func _claws(foot: Vector2, dir: float) -> void:
	_paint(_cones([[foot + Vector2(-3 * dir, 0), foot + Vector2(9 * dir, 2), 4.8, 3.2]], 0.0, 0.0), SKIN, 4.0, 0.0)
	for i in 3:
		_dark(_cones([[foot + Vector2((7 + 2.4 * i) * dir, 3.6 - i * 0.4), foot + Vector2((10 + 2.4 * i) * dir, 4.0), 0.9, 0.5]], 0.0, 0.0), GOLD[3])


# Pierna de malla negra con vendas, rodillera y espinillera; pies descalzos.
func _draw_leg(from: Vector2, foot: Vector2, side: float) -> void:
	var knee := _joint(from, foot, 28.0, 28.0, side)
	_paint(_cones([[from, knee, 10.5, 7.6]], 0.0, 0.0), CLOTH, 8.0, 0.1)
	_paint(_cones([[knee, foot, 6.6, 4.4]], 0.0, 0.0), CLOTH, 5.0, 0.05)
	var down := (foot - knee).normalized()
	var s := Transform2D(down, -down.orthogonal(), knee)
	_paint(_poly(PackedVector2Array([s * Vector2(0, -6.4), s * Vector2(15, -5.0), s * Vector2(15, 4.4), s * Vector2(0, 5.8)])), RED, 5.0, 0.0)
	_dark(_cones([[s * Vector2(2, -0.4), s * Vector2(14, -0.2), 0.5, 0.5]], 0.0, 0.0), RED[0])
	_paint(_cones([[s * Vector2(-2, -3.6), s * Vector2(-2, 3.6), 5.2, 5.2]], 0.0, 0.0), RED, 5.0, 0.0)
	for x in [18.0, 22.0]:
		_paint(_cones([[s * Vector2(x, -4), s * Vector2(x, 4), 1.6, 1.6]], 0.0, 0.0), MANE, 1.8, 0.0)
	_claws(foot, 1.0 if side > 0.0 else -1.0)


# claw: la mano libre, abierta en garra.
func _draw_arm(from: Vector2, hand: Vector2, claw := false) -> void:
	var to := from + (hand - from).limit_length(49.0)
	var elbow := _joint(from, to, 25.0, 25.0, -1.0)
	_paint(_cones([[from, elbow, 9.4, 7.0]], 0.0, 0.0), CLOTH, 7.0, 0.08)
	_paint(_cones([[elbow, hand, 6.6, 4.8]], 0.0, 0.0), CLOTH, 5.0, 0.05)
	var s := Transform2D((hand - elbow).angle(), elbow)
	var long := elbow.distance_to(hand)
	_paint(_poly(PackedVector2Array([s * Vector2(1, -7.2), s * Vector2(long - 5, -5.4), s * Vector2(long - 5, 5.4), s * Vector2(1, 7.2)])), RED, 5.0, 0.0)
	for x in [6.0, 12.0]:
		if x < long - 6.0:
			_dark(_cones([[s * Vector2(x, -5.6), s * Vector2(x, 5.6), 0.5, 0.5]], 0.0, 0.0), RED[0])
	_paint(_cones([[hand, hand, 5.6, 5.6]], 0.0, 0.0), CLOTH, 5.0, 0.0)
	if claw:
		for i in 4:
			var out := Vector2.from_angle(-1.9 + 0.5 * i)
			_paint(_cones([[hand + out * 3.0, hand + out * 9.0, 2.2, 1.7]], 0.0, 0.0), CLOTH, 2.0, 0.0)
			_dark(_cones([[hand + out * 9.0, hand + out * 13.0 + Vector2(1.5, 0), 1.3, 0.5]], 0.0, 0.0), GOLD[3])
	else:
		for i in 3:
			_dark(_cones([[hand + Vector2(-2.6 + 2.6 * i, 1.6), hand + Vector2(-2.6 + 2.6 * i, 2.4), 0.8, 0.8]], 0.0, 0.0), GOLD[2])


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
	_paint(_cones([[t * Vector2(-bottom, height + 0.6), t * Vector2(bottom, height + 0.6), 1.2, 1.2]], 0.0, 0.0), LEATHER, 1.4, 0.0)


func _draw_torso(b: Transform2D) -> void:
	_paint(_cones([[b * Vector2(0, -38), b * Vector2(0, -4), 22.0, 14.0]], 0.0, 0.0), CLOTH, 13.0, 0.05)
	_lamellar(b * Transform2D(0.0, Vector2(1, -44)), 19.0, 15.0, 35.0, 5)


# Faldar de tres placas; encima, la cuerda sagrada anudada.
func _draw_skirt(b: Transform2D, p: Dictionary) -> void:
	var wind: float = p["wind"]
	for i in [0, 2, 1]:
		var hang: float = 0.36 * (1 - i) + 0.16 * wind
		_lamellar(b * Transform2D(hang, Vector2(-16 + 16.5 * i, -5)), 8.0, 9.4, [20.0, 27.0, 20.0][i], 4)
	_paint(_cones([[b * Vector2(-16, -8), b * Vector2(17, -7), 3.8, 3.8]], 0.0, 0.0), ROPE, 3.4, 0.1)
	for i in 7:
		_dark(_cones([[b * Vector2(-15 + 5 * i, -10.5), b * Vector2(-12.5 + 5 * i, -5), 0.6, 0.6]], 0.0, 0.0), ROPE[0])
	var sway := 2.0 * sin(TAU * p["phase"]) - 7.0 * wind
	for end in [Vector2(-8, 12), Vector2(-3, 15)]:
		_paint(_cones([[b * Vector2(-6, -6), b * (end + Vector2(sway, 0)), 2.2, 1.5]], 0.0, 0.0), ROPE, 1.9, 0.0)


func _draw_shoulder(s: Transform2D) -> void:
	_lamellar(s * Transform2D(0.0, Vector2(0, -3)), 9.0, 12.5, 25.0, 4)
	_paint(_cones([[s * Vector2(-9, -3), s * Vector2(9, -3), 2.2, 2.2]], 0.0, 0.0), GOLD, 2.2, 0.0)


# Cara de oni: ceño, colmillos y ojos encendidos entre la melena.
func _draw_head(h: Transform2D, p: Dictionary) -> void:
	_paint(_cones([[h * Vector2(-3, -10), h * Vector2(-7, 4), 12.0, 9.0], [h * Vector2(-3, -10), h * Vector2(6, -12), 12.0, 9.0]], 3.0, 1.2), MANE, 9.0, 0.3)
	_paint(_poly(_smooth(h, [Vector2(-7, -10), Vector2(3, -14), Vector2(13, -10), Vector2(14, 0), Vector2(11, 9), Vector2(4, 13), Vector2(-3, 9), Vector2(-7, 0)])), SKIN, 6.0, 0.0)
	# Barba negra y boca con colmillos hacia arriba.
	_paint(_poly(PackedVector2Array([h * Vector2(-5, 7), h * Vector2(4, 9), h * Vector2(13, 6), h * Vector2(9, 14), h * Vector2(4, 22), h * Vector2(-1, 14)])), CLOTH, 3.0, 0.1)
	_dark(_cones([[h * Vector2(0, 6.4), h * Vector2(9, 6.0), 1.5, 1.4]], 0.0, 0.0), DARK)
	for x in [0.4, 8.6]:
		_dark(_cones([[h * Vector2(x, 7), h * Vector2(x, 2.6), 1.2, 0.5]], 0.0, 0.0), ROPE[3])
	_paint(_cones([[h * Vector2(4.6, -3), h * Vector2(5.4, 2), 1.6, 2.4]], 0.0, 0.0), SKIN, 2.2, 0.0)
	# Cejas cerradas hacia la nariz.
	for q in [[Vector2(-5, -7.5), Vector2(2.6, -4.2)], [Vector2(13, -7.5), Vector2(7, -4.2)]]:
		_dark(_cones([[h * q[0], h * q[1], 1.5, 1.7]], 0.0, 0.0), DARK)
	var e: float = p["eyes"]
	if e > 0.0:
		for x in [-1.0, 9.6]:
			_dark(_cones([[h * Vector2(x - 1.8, -2.2), h * Vector2(x + 1.8, -1.6), 0.9 + 0.4 * e, 0.8 + 0.4 * e]], 0.0, 0.0), GOLD[2])
			_dark(_cones([[h * Vector2(x - 0.8, -2.0), h * Vector2(x + 1.0, -1.8), 0.5 + 0.25 * e, 0.5 + 0.25 * e]], 0.0, 0.0), GOLD[4])
	# Mechon sobre la frente y cuernos; el izquierdo, partido.
	for q in [[-4, -8], [3, -9], [10, -9]]:
		_paint(_cones([[h * Vector2(q[0] * 0.8 + 1, -17), h * Vector2(q[0], q[1]), 4.6, 1.0]], 0.0, 0.0), MANE, 4.0, 0.2)
	for side in [-1.0, 1.0]:
		var pts := [Vector2(3 + 7 * side, -14), Vector2(3 + 15 * side, -19), Vector2(3 + 17 * side, -28), Vector2(3 + 11 * side, -38)]
		for i in (2 if side < 0.0 else 3):
			_paint(_cones([[h * pts[i], h * pts[i + 1], [3.8, 3.3, 2.5][i], [3.3, 2.5, 0.6][i]]], 0.0, 0.0), GOLD, 3.0, 0.0)
		_dark(_cones([[h * (pts[0] + Vector2(-2, 1)), h * (pts[0] + Vector2(2, 1)), 1.2, 1.2]], 0.0, 0.0), MANE[1])


# Brasas que suben hacia la hoja.
func _draw_aura(p: Dictionary, k: Transform2D) -> void:
	var power: float = p["aura"]
	for i in int(12 * power):
		var u := fposmod(_hash(i, 4) + p["phase"], 1.0)
		var at := CENTER + Vector2(lerpf(-46, 50, _hash(i, 7)), lerpf(GROUND, -70, u))
		_spark(at, 1 if i % 3 else 2, SPIRIT[5], SPIRIT[3])
	_spark(k * Vector2(100, -9), 5, SPIRIT[5], SPIRIT[3])
