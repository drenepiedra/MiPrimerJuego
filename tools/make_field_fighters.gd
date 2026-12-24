extends "res://tools/figure_painter.gd"

# Dibuja a los dos guerreros del Campo que conservan el cuerpo:
#  - arquero.png: casco de hierro, embozo azul, peto de cuero, carcaj y arco largo
#  - ronin.png: samurai de armadura azul, casco con media luna y katana
# Miran a la derecha. Arco y katana son rigidos: solo se giran (la cuerda del
# arco si se tensa). Ejecutar:
# godot --headless --path . --script res://tools/make_field_fighters.gd
# y despues tools/build_sprite_frames.gd (alli se repiten las celdas y columnas).

const OUT := "res://assets/enemies/campo/"
const COLS := 6
const GROUND := 25.0
const Z := 1.2  # escala de la figura

const IRON: Array[Color] = [Color8(44, 44, 54), Color8(70, 72, 84), Color8(104, 106, 118), Color8(146, 148, 158), Color8(196, 198, 204)]
const LEATHER: Array[Color] = [Color8(56, 32, 26), Color8(90, 53, 36), Color8(128, 78, 48), Color8(168, 110, 68)]
const BLACK: Array[Color] = [Color8(20, 18, 28), Color8(32, 30, 42), Color8(48, 46, 60), Color8(72, 70, 86)]
const SCARF: Array[Color] = [Color8(14, 34, 62), Color8(22, 56, 96), Color8(34, 84, 134), Color8(62, 122, 174)]
const FLESH: Array[Color] = [Color8(148, 88, 66), Color8(204, 140, 100), Color8(240, 190, 142)]
const WOOD: Array[Color] = [Color8(82, 46, 28), Color8(130, 78, 38), Color8(176, 116, 54), Color8(214, 160, 86)]
const FEATHER: Array[Color] = [Color8(150, 148, 156), Color8(208, 206, 210), Color8(246, 244, 242)]
const BLUE: Array[Color] = [Color8(44, 40, 92), Color8(58, 78, 146), Color8(78, 126, 194), Color8(112, 182, 228), Color8(176, 226, 246)]
const HELM: Array[Color] = [Color8(50, 40, 40), Color8(84, 72, 62), Color8(124, 106, 82), Color8(170, 148, 106), Color8(216, 198, 158)]
const TRIM: Array[Color] = [Color8(150, 84, 58), Color8(204, 142, 92), Color8(242, 206, 142)]
const STEEL: Array[Color] = [Color8(104, 88, 126), Color8(160, 146, 176), Color8(222, 214, 232), Color8(255, 255, 255)]
const DARK := Color8(18, 12, 22)
const EYE := Color8(255, 128, 58)
const STRING := Color8(236, 232, 226)


func _initialize() -> void:
	outline = Color8(12, 8, 16)
	line = Color8(24, 18, 28)
	cell = Vector2i(192, 136)
	center = Vector2(96, 90)
	var ok := _write_sheet(OUT + "arquero.png", _archer_poses(), COLS, _draw_archer)
	ok = _write_sheet(OUT + "ronin.png", _ronin_poses(), COLS, _draw_ronin) and ok
	quit(0 if ok else 1)


func _pose(over: Dictionary) -> Dictionary:
	return _merge({
		"hip": Vector2(0, 5), "lean": 0.06, "tilt": 0.0, "foot_f": Vector2(8, GROUND), "foot_b": Vector2(-8, GROUND),
		"grip": Vector2(14, 3), "ang": 0.9, "hand": Vector2(-9, 4), "draw": -1.0, "arrow": false, "side": 1.0,
		"trail": null, "phase": 0.0, "wind": 0.0, "eyes": 1.0, "burn": 0.0,
	}, over)


func _step(u: float) -> Vector2:
	u = fposmod(u, 1.0)
	if u < 0.5:
		return Vector2(lerpf(11, -10, u * 2.0), GROUND)
	var k := (u - 0.5) * 2.0
	return Vector2(lerpf(-10, 11, smoothstep(0.0, 1.0, k)), GROUND - 6.0 * sin(PI * k))


# Conos y trazos en unidades de la figura.
func _c(t: Transform2D, a: Vector2, b: Vector2, ra: float, rb: float, ramp: Array[Color], grain := 0.0) -> void:
	_cone(t, a, b, ra * Z, rb * Z, ramp, grain)


func _d(t: Transform2D, a: Vector2, b: Vector2, r: float, color: Color) -> void:
	_dab(t, a, b, r * Z, color)


func _frame(at: Vector2, angle := 0.0, side := 1.0) -> Transform2D:
	return _at(at * Z, angle, Vector2(Z, Z * side))


# Punto a punto, en pixeles de la celda.
func _limb(a: Vector2, b: Vector2, ra: float, rb: float, ramp: Array[Color], grain := 0.0) -> void:
	_c(Transform2D.IDENTITY, a, b, ra, rb, ramp, grain)


# ------------------------------------------------------------------ arquero
# 0-3 reposo, 4-9 andar, 10-13 saca flecha y tensa, 14-15 suelta, 16 golpe, 17-21 muerte.
func _archer_poses() -> Array:
	var out := []
	for i in 4:
		var a := TAU * i / 4.0
		out.append(_pose({"hip": Vector2(0, 5 + 0.8 * sin(a)), "grip": Vector2(13, 3 + 0.8 * sin(a - 0.6)), "hand": Vector2(-10, 5 + 0.6 * sin(a - 0.9)), "phase": i / 4.0}))
	for i in 6:
		var u := i / 6.0
		out.append(_pose({"hip": Vector2(1, 5.0 + cos(TAU * u * 2.0)), "lean": 0.2, "foot_f": _step(u), "foot_b": _step(u + 0.5), "grip": Vector2(13, 3), "ang": 1.05, "hand": Vector2(-8 - 4 * cos(TAU * u), 2), "phase": u, "wind": 0.6}))
	out.append(_pose({"hip": Vector2(0, 6), "lean": 0.02, "foot_f": Vector2(11, GROUND), "foot_b": Vector2(-11, GROUND), "grip": Vector2(15, 1), "ang": 0.7, "hand": Vector2(-11, -25), "phase": 0.0, "eyes": 1.3}))
	for i in 3:
		var t: float = [0.3, 0.75, 1.0][i]
		out.append(_pose({"hip": Vector2(-1, 7), "lean": -0.08 * t, "foot_f": Vector2(13, GROUND), "foot_b": Vector2(-12, GROUND), "grip": Vector2(18, -5).lerp(Vector2(20, -10), t), "ang": lerpf(0.4, 0.0, t), "draw": 6.0 + 19.0 * t, "arrow": true, "phase": 0.1 * i, "eyes": 1.4}))
	for i in 2:
		out.append(_pose({"hip": Vector2(-1, 7), "lean": -0.1, "foot_f": Vector2(13, GROUND), "foot_b": Vector2(-12, GROUND), "grip": Vector2(21, -10), "ang": [0.0, 0.2][i], "hand": Vector2([-13, -11][i], [-13, -8][i]), "phase": 0.3, "wind": 0.4, "eyes": 1.2}))
	out.append(_pose({"hip": Vector2(-3, 5), "lean": -0.3, "tilt": -0.2, "grip": Vector2(12, 0), "ang": 0.6, "hand": Vector2(-10, -4), "wind": -0.6, "eyes": 0.0}))
	return out + _deaths({"grip": Vector2(17, 15), "ang": 1.4, "hand": Vector2(5, 16)})


func _deaths(over: Dictionary) -> Array:
	var out := [_pose(_merge(over, {"hip": Vector2(-2, 12), "lean": 0.12, "tilt": 0.3, "foot_f": Vector2(10, GROUND), "foot_b": Vector2(-14, GROUND), "eyes": 0.0}))]
	for k in 4:
		out.append(_pose(_merge(over, {"hip": Vector2(-2, 17), "lean": 0.5, "tilt": 0.5, "foot_f": Vector2(10, GROUND), "foot_b": Vector2(-17, GROUND), "eyes": 0.0, "burn": [0.0, 0.25, 0.45, 0.68][k]})))
	return out


func _draw_archer(p: Dictionary) -> void:
	var b := _frame(p["hip"], p["lean"])
	var root := _frame(Vector2.ZERO)
	var w := _frame(p["grip"], p["ang"])
	var pulled: bool = p["draw"] >= 0.0
	var hand: Vector2 = w * Vector2(-p["draw"], 0) if pulled else root * p["hand"]
	# Carcaj a la espalda con las plumas asomando.
	for i in 4:
		var top := Vector2(-15 + 2.6 * i, -29 - (i % 2) * 2)
		_c(b, Vector2(-9 + i, -14), top, 0.6, 0.6, WOOD)
		_c(b, top, top + Vector2(-0.8, -4), 1.7, 1.0, FEATHER)
	_c(b, Vector2(-11, -21), Vector2(-5, -5), 3.8, 3.2, LEATHER, 0.15)
	_archer_leg(b * Vector2(-3.4, 0), root * p["foot_b"], -1.0)
	_archer_arm(b * Vector2(-6, -15), hand, -1.0)
	_archer_leg(b * Vector2(3.4, 0), root * p["foot_f"], 1.0)
	# Faldon azul, peto de cuero con correa cruzada y cinturon.
	for i in 3:
		var x := -5.0 + 5.0 * i
		_c(b, Vector2(x, 0), Vector2(x * 1.25 - 2.0 * p["wind"] + 0.6 * sin(TAU * p["phase"] + i), 8), 3.4, 1.8, SCARF)
	_curve(b, [Vector2(-7.5, -18), Vector2(0, -19), Vector2(7, -18), Vector2(7.5, -9), Vector2(6, 1), Vector2(-6, 1), Vector2(-7.5, -8)], LEATHER, 5.0 * Z, 0.1)
	_c(b, Vector2(-6, -16), Vector2(6, -3), 1.2, 1.2, BLACK)
	_d(b, Vector2(0.4, -9.2), Vector2(0.4, -9.2), 1.2, IRON[3])
	_c(b, Vector2(-6.4, -0.6), Vector2(6.4, -0.6), 1.5, 1.5, BLACK)
	_d(b, Vector2(2, -0.6), Vector2(3, -0.6), 1.2, TRIM[1])
	var h := b * Transform2D(p["tilt"], Vector2(1.5, -25))
	# Cara: solo se ven los ojos entre el casco y el embozo.
	_c(h, Vector2(1.4, 0), Vector2(2.6, 1.6), 5.4, 4.6, FLESH)
	if p["eyes"] > 0.1:
		_d(h, Vector2(3.0, -0.4), Vector2(3.0, 0.4), 0.75, DARK)
		_d(h, Vector2(6.2, -0.4), Vector2(6.2, 0.4), 0.75, DARK)
	_curve(h, [Vector2(-5, 1.4), Vector2(2, 3), Vector2(8, 1.6), Vector2(7, 7), Vector2(1, 11), Vector2(-6, 7)], SCARF, 4.0 * Z, 0.12)
	_c(h, Vector2(-5, 6), Vector2(-12 - 4.0 * p["wind"], 12 + 1.2 * sin(TAU * p["phase"])), 2.4, 0.7, SCARF)
	_curve(h, [Vector2(-5.6, 2), Vector2(-5.4, -5), Vector2(1, -9), Vector2(7.4, -5.4), Vector2(8.2, -1.6), Vector2(1, -2.6), Vector2(-2.6, 2.4)], IRON, 5.0 * Z)
	_d(h, Vector2(-4, -2.8), Vector2(7.4, -2.6), 0.5, IRON[0])
	_draw_bow(w, p, hand)
	_archer_arm(b * Vector2(6, -15), w.origin, 1.0)
	if pulled:
		_limb(hand, hand, 2.6, 2.6, LEATHER)
	_outline()
	if p["burn"] > 0.0:
		_dissolve(p["burn"], EYE, SCARF[2])


func _archer_leg(from: Vector2, foot: Vector2, side: float) -> void:
	var knee := _joint(from, foot, 12.0 * Z, 12.0 * Z, side * 0.9)
	_limb(from, knee, 4.2, 3.4, BLACK, 0.1)
	_limb(knee.lerp(foot, 0.15), foot, 3.2, 2.9, LEATHER, 0.1)
	_limb(knee.lerp(foot, 0.42) + Vector2(-2.6, 0), knee.lerp(foot, 0.42) + Vector2(2.6, 0), 1.6, 1.6, LEATHER)
	_limb(knee, knee, 2.9, 2.9, IRON)
	_limb(foot + Vector2(-1.5, 0), foot + Vector2(5.5, 1), 2.7, 1.9, LEATHER)


func _archer_arm(from: Vector2, hand: Vector2, side: float) -> void:
	var to := from + (hand - from).limit_length(21.5 * Z)
	var elbow := _joint(from, to, 11.0 * Z, 11.0 * Z, -1.0)
	_limb(from, elbow, 3.2, 2.7, BLACK)
	_limb(elbow, hand, 2.7, 2.4, LEATHER)
	_limb(hand, hand, 2.6, 2.6, LEATHER)
	if side > 0.0:
		_limb(from + Vector2(1.5, 2), from + Vector2(3, 4.5), 3.4, 3.2, IRON.slice(0, 4))


# Arco largo recurvado; la cuerda va a la mano solo mientras tensa.
func _draw_bow(w: Transform2D, p: Dictionary, hand: Vector2) -> void:
	var pts := [Vector2(-7, -25), Vector2(-4.4, -21), Vector2(0.4, -13), Vector2(2, 0), Vector2(0.4, 13), Vector2(-4.4, 21), Vector2(-7, 25)]
	for i in 6:
		_c(w, pts[i], pts[i + 1], [0.9, 1.2, 1.7, 1.8, 1.7, 1.2][i], [1.2, 1.7, 1.8, 1.7, 1.2, 0.9][i], WOOD)
	_c(w, Vector2(1.8, -3), Vector2(1.8, 3), 2.1, 2.1, BLACK)
	var nock: Vector2 = hand if p["draw"] >= 0.0 else w * Vector2(-7, 0)
	for tip in [pts[0], pts[6]]:
		_dab(Transform2D.IDENTITY, w * tip, nock, 0.6, STRING)
	if p["arrow"]:
		var tip := w * Vector2(9, 0)
		_dab(Transform2D.IDENTITY, nock, tip, 0.9, WOOD[2])
		_dark(_cones([[tip, w * Vector2(14, 0), 2.2, 0.4]], 0.0, 0.0), IRON[4])
		_dab(Transform2D.IDENTITY, nock, nock.lerp(tip, 0.14), 1.5, FEATHER[2])


# -------------------------------------------------------------------- ronin
# 0-3 guardia, 4-9 andar, 10-12 aviso, 13-15 tajo, 16-18 tajo de vuelta, 19 para un disparo, 20 golpe, 21-25 muerte.
func _ronin_poses() -> Array:
	var wide := {"foot_f": Vector2(15, GROUND), "foot_b": Vector2(-13, GROUND)}
	var out := []
	for i in 4:
		var a := TAU * i / 4.0
		out.append(_pose(_merge(wide, {"hip": Vector2(0, 8 + 0.8 * sin(a)), "lean": 0.12, "grip": Vector2(-10, -7 + 0.8 * sin(a - 0.6)), "ang": -1.62, "phase": i / 4.0})))
	for i in 6:
		var u := i / 6.0
		out.append(_pose({"hip": Vector2(1, 6.0 + cos(TAU * u * 2.0)), "lean": 0.24, "foot_f": _step(u) * Vector2(1.2, 1), "foot_b": _step(u + 0.5) * Vector2(1.2, 1), "grip": Vector2(-9, -5), "ang": -1.9, "phase": u, "wind": 0.7}))
	for i in 3:
		var t := (i + 1) / 3.0
		out.append(_pose(_merge(wide, {"hip": Vector2(-4 * t, 8 + 3 * t), "lean": 0.1 - 0.14 * t, "grip": Vector2(-10, -7).lerp(Vector2(-13, -14), t), "ang": lerpf(-1.62, -2.5, t), "phase": 0.1 * i, "eyes": 1.0 + t})))
	for i in 3:
		out.append(_pose({"hip": Vector2([6, 7, 5][i], 10), "lean": [0.36, 0.4, 0.3][i], "foot_f": Vector2(20, GROUND), "foot_b": Vector2(-17, GROUND), "grip": Vector2([21, 20, 17][i], [-9, 2, 5][i]), "ang": [-0.5, 0.3, 0.5][i], "trail": [[-2.4, -0.5], [-1.5, 0.3], null][i], "phase": 0.2 * i, "wind": [1.2, 0.9, 0.4][i], "eyes": 1.8}))
	for i in 3:
		out.append(_pose({"hip": Vector2([6, 6, 4][i], [10, 8, 7][i]), "lean": [0.24, 0.12, 0.08][i], "foot_f": Vector2(19, GROUND), "foot_b": Vector2(-15, GROUND), "grip": Vector2([21, 18, 13][i], [-4, -14, -14][i]), "ang": [-0.2, -1.1, -1.5][i], "side": -1.0, "trail": [[0.9, -0.2], [0.2, -1.1], null][i], "phase": 0.2 * i, "wind": [1.0, 0.7, 0.2][i], "eyes": 1.8}))
	out.append(_pose(_merge(wide, {"hip": Vector2(0, 9), "lean": 0.02, "grip": Vector2(15, -1), "ang": -1.35, "eyes": 1.8})))
	out.append(_pose({"hip": Vector2(-3, 6), "lean": -0.28, "tilt": -0.2, "grip": Vector2(2, -6), "ang": -2.0, "wind": -0.6, "eyes": 0.4}))
	return out + _deaths({"grip": Vector2(16, 8), "ang": 1.0})


func _draw_ronin(p: Dictionary) -> void:
	var b := _frame(p["hip"], p["lean"])
	var root := _frame(Vector2.ZERO)
	var w := _frame(p["grip"], p["ang"], p["side"])
	if p["trail"] != null:
		_draw_arc(b * Vector2(1, -14), p["trail"])
	_ronin_arm(b * Vector2(-6.5, -15), w * Vector2(-6, 0), -1.0)
	_ronin_leg(b * Vector2(-4, 0), root * p["foot_b"], -1.0)
	_ronin_leg(b * Vector2(4, 0), root * p["foot_f"], 1.0)
	_curve(b, [Vector2(-8, -18), Vector2(0, -19.5), Vector2(8, -18), Vector2(8, -8), Vector2(6, 1), Vector2(-6, 1), Vector2(-8, -8)], HELM, 5.0 * Z)
	for i in 3:
		_c(b, Vector2(-6.4, -13.5 + 4.6 * i), Vector2(6.4, -13.5 + 4.6 * i), 1.9, 1.9, BLUE)
	# Faldar de tres placas ribeteadas.
	for i in [0, 2, 1]:
		var t := b * Transform2D(0.42 * (1 - i) + 0.12 * p["wind"], Vector2(-6 + 6 * i, 0))
		_shape(t, [Vector2(-3.8, 0), Vector2(3.8, 0), Vector2(4.8, 10), Vector2(-4.8, 10)], BLUE, 3.0 * Z)
		_d(t, Vector2(-4, 5), Vector2(4, 5), 0.45, BLUE[0])
		_c(t, Vector2(-4.4, 10), Vector2(4.4, 10), 0.9, 0.9, TRIM)
	_c(b, Vector2(-6.4, -0.6), Vector2(6.4, -0.6), 1.6, 1.6, HELM)
	_ronin_head(b * Transform2D(p["tilt"], Vector2(2, -25)), p)
	_draw_sword(w)
	_ronin_arm(b * Vector2(6.5, -15), w.origin, 1.0)
	_outline()
	if p["burn"] > 0.0:
		_dissolve(p["burn"], BLUE[4], BLUE[2])


func _ronin_leg(from: Vector2, foot: Vector2, side: float) -> void:
	var knee := _joint(from, foot, 13.0 * Z, 13.0 * Z, side if side > 0.0 else -0.8)
	_limb(from, knee, 4.4, 3.6, HELM, 0.1)
	_limb(knee, foot, 3.0, 2.5, BLUE)
	_limb(knee + Vector2(-0.5, -1), knee + Vector2(0.5, 1), 3.4, 3.2, BLUE)
	var under := knee.lerp(foot, 0.3)
	var across := (foot - knee).normalized().orthogonal() * 2.8
	_limb(under - across, under + across, 0.8, 0.8, TRIM)
	_limb(foot + Vector2(-2, 0), foot + Vector2(6, 1), 2.5, 1.8, HELM)
	_limb(foot + Vector2(-2.6, 2.6), foot + Vector2(7, 2.6), 0.8, 0.8, TRIM)


func _ronin_arm(from: Vector2, hand: Vector2, side: float) -> void:
	var to := from + (hand - from).limit_length(21.5 * Z)
	var elbow := _joint(from, to, 11.0 * Z, 11.0 * Z, -1.0)
	_limb(from, elbow, 3.2, 2.7, HELM)
	_limb(elbow, hand, 2.9, 2.3, BLUE)
	var cuff := elbow.lerp(hand, 0.62)
	var across := (hand - elbow).normalized().orthogonal() * 2.8
	_limb(cuff - across, cuff + across, 0.8, 0.8, TRIM)
	_limb(hand, hand, 2.6, 2.6, FLESH)
	# Hombrera de laminas.
	var s := Transform2D(-0.3 * side, Vector2(Z, Z), 0.0, from + Vector2(1.5 * side, -3))
	_shape(s, [Vector2(-4.4, -1), Vector2(4.4, -1), Vector2(6.4, 9), Vector2(-6.4, 9)], BLUE, 3.4 * Z)
	for y in [2.6, 5.8]:
		_d(s, Vector2(-5, y), Vector2(5, y), 0.45, BLUE[0])
	_c(s, Vector2(-5.8, 9), Vector2(5.8, 9), 0.9, 0.9, TRIM)


func _ronin_head(h: Transform2D, p: Dictionary) -> void:
	# Cubrenuca, cara en sombra con un ojo encendido y casco con media luna azul.
	_shape(h, [Vector2(-5, -4), Vector2(-10, 5), Vector2(-7, 8), Vector2(0, 5)], HELM, 3.0 * Z)
	_d(h, Vector2(-8, 3.4), Vector2(-2, 3.4), 0.45, HELM[0])
	_c(h, Vector2(2, 1), Vector2(3.4, 3), 5.0, 4.2, FLESH)
	_c(h, Vector2(0, 5.4), Vector2(6.4, 5.2), 2.2, 1.9, BLUE)
	_d(h, Vector2(0, -0.6), Vector2(7, -0.4), 1.8, DARK)
	if p["eyes"] > 0.0:
		for x in [2.4, 6.0]:
			_d(h, Vector2(x - 0.4 * p["eyes"], -0.4), Vector2(x + 0.5, -0.3), 0.5 + 0.3 * p["eyes"], EYE)
	_curve(h, [Vector2(-7, 0), Vector2(-6, -7), Vector2(1, -10.5), Vector2(8, -7), Vector2(11, -1.4), Vector2(2, -2.6)], HELM, 5.0 * Z)
	_c(h, Vector2(2, -2.4), Vector2(11, -1.4), 1.0, 0.9, TRIM)
	var root := Vector2(5, -8)
	_c(h, root + Vector2(-2, 0), root + Vector2(2, 0), 2.2, 2.2, BLUE)
	for side in [-1.0, 1.0]:
		_c(h, root + Vector2(2 * side, -0.6), root + Vector2(5.4 * side, -4.4), 2.0, 1.7, BLUE)
		_c(h, root + Vector2(5.4 * side, -4.4), root + Vector2(4.8 * side, -12), 1.7, 0.6, BLUE)


func _draw_sword(w: Transform2D) -> void:
	_shape(w, [Vector2(3, -1.7), Vector2(26, -2.8), Vector2(43, -6.6), Vector2(40, -2.6), Vector2(26, 1.2), Vector2(3, 1.7)], STEEL, 2.0 * Z)
	_d(w, Vector2(5, 0.8), Vector2(26, 0.2), 0.45, STEEL[3])
	_d(w, Vector2(26, 0.2), Vector2(39, -3.2), 0.45, STEEL[3])
	_c(w, Vector2(-9, 0), Vector2(2, 0), 1.6, 1.6, BLACK)
	for i in 3:
		_d(w, Vector2(-7 + 3 * i, -1), Vector2(-6 + 3 * i, 1.2), 0.45, TRIM[2])
	_c(w, Vector2(2.4, -3.4), Vector2(2.4, 3.4), 1.2, 1.2, BLUE)


# Media luna del tajo, que se afila hacia donde empezo.
func _draw_arc(pivot: Vector2, span: Array) -> void:
	var from: float = span[0]
	var total: float = span[1] - span[0]
	for y in cell.y:
		for x in cell.x:
			var v := Vector2(x, y) - pivot
			var t := fposmod((v.angle() - from) * signf(total), TAU) / absf(total)
			if t > 1.0:
				continue
			var width := lerpf(1.0, 17.0, t) * sqrt(maxf(0.0, 1.0 - pow(maxf(0.0, t - 0.75) / 0.25, 2.0)))
			var k := (v.length() - 66.0 + width) / maxf(width, 0.5)
			if k > 0.0 and k < 1.0:
				_img.set_pixel(x, y, BLUE[clampi(int((0.25 + 0.75 * t) * (0.35 + 0.8 * k) * BLUE.size()), 0, 4)])
