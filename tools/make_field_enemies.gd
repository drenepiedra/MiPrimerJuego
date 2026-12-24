extends "res://tools/boss_painter.gd"

# Dibuja a los caidos del Campo de las Banderas Rotas y a la gente de la Aldea:
#  - assets/enemies/campo/ashigaru.png, arquero.png y capitan.png (soldados sin
#    descanso: sombrero de guerra, cara en sombra y ojos azules)
#  - assets/enemies/campo/cuervo.png
#  - assets/characters/aldea/hana.png y tobei.png
# Miran a la derecha. Las armas son rigidas: siempre la misma forma, girada.
# Ejecutar: godot --headless --path . --script res://tools/make_field_enemies.gd
# y despues tools/build_sprite_frames.gd (alli se repiten las celdas y columnas).

const ENEMIES := "res://assets/enemies/campo/"
const PEOPLE := "res://assets/characters/aldea/"
const COLS := 6
const GROUND := 25.0

const IRON: Array[Color] = [Color8(30, 30, 42), Color8(48, 50, 66), Color8(74, 78, 96), Color8(112, 118, 134), Color8(164, 170, 180)]
const RUST: Array[Color] = [Color8(62, 24, 28), Color8(98, 38, 36), Color8(136, 58, 46), Color8(176, 88, 62)]
const BLUE: Array[Color] = [Color8(24, 30, 54), Color8(36, 48, 80), Color8(54, 72, 110), Color8(82, 104, 142)]
const RAG: Array[Color] = [Color8(40, 34, 42), Color8(62, 54, 60), Color8(90, 80, 80), Color8(124, 112, 104)]
const BONE: Array[Color] = [Color8(104, 90, 88), Color8(152, 138, 124), Color8(200, 188, 164), Color8(236, 228, 206)]
const WOOD: Array[Color] = [Color8(54, 34, 32), Color8(86, 56, 44), Color8(124, 84, 58), Color8(164, 118, 80)]
const STEEL: Array[Color] = [Color8(94, 104, 124), Color8(150, 160, 176), Color8(208, 216, 226), Color8(250, 252, 255)]
const GOLD: Array[Color] = [Color8(94, 54, 24), Color8(150, 94, 34), Color8(208, 148, 52), Color8(246, 204, 96)]
const FEATHER: Array[Color] = [Color8(20, 18, 30), Color8(32, 30, 48), Color8(50, 48, 74), Color8(80, 80, 114), Color8(120, 124, 158)]
const SKIN: Array[Color] = [Color8(140, 88, 70), Color8(188, 128, 98), Color8(226, 172, 134), Color8(246, 208, 172)]
const EYE := Color8(96, 206, 255)
const EYE_CORE := Color8(226, 248, 255)
const DARK := Color8(16, 12, 22)

var z := 1.0  # escala de la figura (el capitan es mas grande)
var center := Vector2(80, 72)


func _initialize() -> void:
	outline = Color8(12, 8, 16)
	line = Color8(24, 18, 28)
	cell = Vector2i(160, 112)
	var ok := _write_sheet(ENEMIES + "ashigaru.png", _spear_poses("spear"), COLS, _draw_soldier)
	ok = _write_sheet(ENEMIES + "arquero.png", _archer_poses(), COLS, _draw_soldier) and ok
	z = 1.55
	cell = Vector2i(272, 192)
	center = Vector2(136, 122)
	ok = _write_sheet(ENEMIES + "capitan.png", _spear_poses("glaive"), COLS, _draw_soldier) and ok
	z = 1.0
	cell = Vector2i(96, 80)
	ok = _write_sheet(ENEMIES + "cuervo.png", _crow_poses(), COLS, _draw_crow) and ok
	center = Vector2(48, 48)
	ok = _write_sheet(PEOPLE + "hana.png", _idle_poses(), 4, _draw_hana) and ok
	ok = _write_sheet(PEOPLE + "tobei.png", _idle_poses(), 4, _draw_tobei) and ok
	quit(0 if ok else 1)


# ------------------------------------------------------------ poses de soldado
func _pose(over := {}) -> Dictionary:
	var p := {
		"hip": Vector2(0, 5), "lean": 0.1, "tilt": 0.0, "foot_f": Vector2(7, GROUND), "foot_b": Vector2(-7, GROUND),
		"grip": Vector2(9, -3), "ang": -1.25, "hold": -11.0, "weapon": "spear", "draw": 0.0, "arrow": false,
		"phase": 0.0, "wind": 0.0, "eyes": 1.0, "burn": 0.0, "sweep": 0.0,
	}
	p.merge(over, true)
	return p


func _step(u: float) -> Vector2:
	u = fposmod(u, 1.0)
	if u < 0.5:
		return Vector2(lerpf(11, -10, u * 2.0), GROUND)
	var k := (u - 0.5) * 2.0
	return Vector2(lerpf(-10, 11, smoothstep(0.0, 1.0, k)), GROUND - 6.0 * sin(PI * k))


# 0-3 reposo, 4-9 andar, 10-12 aviso, 13-15 estocada, 16-17 barrido, 18 golpe, 19-23 muerte.
func _spear_poses(weapon: String) -> Array:
	var out := []
	for i in 4:
		var a := TAU * i / 4.0
		out.append(_pose({"weapon": weapon, "hip": Vector2(0, 5 + 0.8 * sin(a)), "grip": Vector2(9, -3 + 0.8 * sin(a - 0.6)), "phase": i / 4.0}))
	for i in 6:
		var u := i / 6.0
		out.append(_pose({"weapon": weapon, "hip": Vector2(1, 5.0 + cos(TAU * u * 2.0)), "lean": 0.26, "foot_f": _step(u), "foot_b": _step(u + 0.5), "grip": Vector2(9, 1), "ang": -0.75, "phase": u, "wind": 0.7}))
	for i in 3:
		var t := (i + 1) / 3.0
		out.append(_pose({"weapon": weapon, "hip": Vector2(-3 * t, 5 + 2 * t), "lean": -0.12 * t, "foot_f": Vector2(9, GROUND), "foot_b": Vector2(-10, GROUND), "grip": Vector2(9, -3).lerp(Vector2(-5, 0), t), "ang": lerpf(-1.25, 0.0, t), "hold": 12.0, "phase": 0.1 * i, "eyes": 1.0 + t}))
	for i in 3:
		out.append(_pose({"weapon": weapon, "hip": Vector2([6, 7, 3][i], 7), "lean": [0.42, 0.44, 0.24][i], "foot_f": Vector2(16, GROUND), "foot_b": Vector2(-13, GROUND), "grip": Vector2([22, 23, 14][i], 0), "ang": 0.02, "phase": 0.2 * i, "wind": [1.2, 0.8, 0.3][i], "eyes": 1.8}))
	for i in 2:
		out.append(_pose({"weapon": weapon, "hip": Vector2(4, 7), "lean": 0.3, "foot_f": Vector2(14, GROUND), "foot_b": Vector2(-13, GROUND), "grip": Vector2([18, 14][i], [-10, 8][i]), "ang": [-0.8, 0.7][i], "phase": 0.3 * i, "wind": 1.0, "eyes": 1.8, "sweep": [0.7, 1.0][i]}))
	out.append(_pose({"weapon": weapon, "hip": Vector2(-3, 5), "lean": -0.3, "tilt": -0.2, "grip": Vector2(6, -4), "ang": -1.6, "wind": -0.6, "eyes": 0.5}))
	return out + _death_poses(weapon)


# 0-3 reposo, 4-9 andar, 10-12 tensa, 13-14 suelta, 15 golpe, 16-20 muerte.
func _archer_poses() -> Array:
	var out := []
	for i in 4:
		var a := TAU * i / 4.0
		out.append(_pose({"weapon": "bow", "hip": Vector2(0, 5 + 0.8 * sin(a)), "grip": Vector2(12, 1 + 0.8 * sin(a - 0.6)), "ang": 0.35, "phase": i / 4.0}))
	for i in 6:
		var u := i / 6.0
		out.append(_pose({"weapon": "bow", "hip": Vector2(1, 5.0 + cos(TAU * u * 2.0)), "lean": 0.22, "foot_f": _step(u), "foot_b": _step(u + 0.5), "grip": Vector2(11, 2), "ang": 0.5, "phase": u, "wind": 0.6}))
	for i in 3:
		var t := (i + 1) / 3.0
		out.append(_pose({"weapon": "bow", "hip": Vector2(-1, 6), "lean": -0.06 * t, "foot_f": Vector2(10, GROUND), "foot_b": Vector2(-10, GROUND), "grip": Vector2(12, 1).lerp(Vector2(19, -11), t), "ang": lerpf(0.35, 0.0, t), "draw": 13.0 * t, "arrow": true, "phase": 0.1 * i, "eyes": 1.0 + t}))
	for i in 2:
		out.append(_pose({"weapon": "bow", "hip": Vector2(0, 6), "lean": 0.02, "foot_f": Vector2(10, GROUND), "foot_b": Vector2(-10, GROUND), "grip": Vector2(20, -11), "ang": 0.0, "phase": 0.3, "wind": 0.4, "eyes": 1.5}))
	out.append(_pose({"weapon": "bow", "hip": Vector2(-3, 5), "lean": -0.3, "tilt": -0.2, "grip": Vector2(10, 0), "ang": 0.2, "wind": -0.6, "eyes": 0.5}))
	return out + _death_poses("bow")


func _death_poses(weapon: String) -> Array:
	var out := []
	out.append(_pose({"weapon": weapon, "hip": Vector2(-2, 12), "lean": 0.1, "tilt": 0.3, "foot_f": Vector2(9, GROUND), "foot_b": Vector2(-13, GROUND), "grip": Vector2(13, 6), "ang": -0.9, "eyes": 0.7}))
	for k in 4:
		out.append(_pose({"weapon": weapon, "hip": Vector2(-2, 17), "lean": 0.5, "tilt": 0.5, "foot_f": Vector2(10, GROUND), "foot_b": Vector2(-16, GROUND), "grip": Vector2(18, 17), "ang": -0.15, "eyes": 0.0, "burn": [0.0, 0.25, 0.45, 0.68][k]}))
	return out


# ----------------------------------------------------------------- soldado
# Conos con el tamaño y las posiciones escalados por z.
func _c(t: Transform2D, a: Vector2, b: Vector2, ra: float, rb: float, ramp: Array[Color], grain := 0.0) -> void:
	_paint(_cones([[t * a, t * b, ra * z, rb * z]], 0.0, 0.0), ramp, maxf(ra, rb) * z, grain)


func _d(t: Transform2D, a: Vector2, b: Vector2, r: float, color: Color) -> void:
	_dark(_cones([[t * a, t * b, r * z, r * z]], 0.0, 0.0), color)


func _p(t: Transform2D, pts: Array, ramp: Array[Color], bevel: float) -> void:
	var out := PackedVector2Array()
	for q in pts:
		out.append(t * q)
	_paint(_poly(out), ramp, bevel * z, 0.0)


func _frame(at: Vector2, angle := 0.0) -> Transform2D:
	return Transform2D(angle, Vector2(z, z), 0.0, center + at * z)


func _draw_soldier(p: Dictionary) -> void:
	var b := _frame(p["hip"], p["lean"])
	var root := _frame(Vector2.ZERO)
	var w := _frame(p["grip"], p["ang"])
	var captain := z > 1.2
	var armor: Array[Color] = RUST if captain or p["weapon"] == "spear" else BLUE
	if captain:
		_draw_back_banner(b, p)
	var back_hand: Vector2 = w * Vector2(p["hold"], 0)
	if p["weapon"] == "bow":
		back_hand = w * Vector2(-6.0 - p["draw"], 0) if p["arrow"] else b * Vector2(-7, 3)
	_soldier_leg(b * Vector2(-3, 0), root * p["foot_b"], armor)
	_soldier_arm(b * Vector2(-6, -15), back_hand, armor)
	_soldier_leg(b * Vector2(3, 0), root * p["foot_f"], armor)
	# Peto abollado, faldar y trapos.
	for i in 4:
		var x := -6.0 + 4.0 * i
		_c(b, Vector2(x, 0), Vector2(x * 1.25 - 3.0 * p["wind"] + 0.8 * sin(TAU * p["phase"] + i), [10, 12, 9, 11][i]), 2.6, 0.9, RAG if i % 2 else armor)
	_p(b, [Vector2(-7, -18), Vector2(6, -18), Vector2(7, -8), Vector2(6, 1), Vector2(-6, 1), Vector2(-7.5, -8)], armor, 4.5)
	for y in [-13, -8, -3]:
		_d(b, Vector2(-6.5, y), Vector2(6.5, y), 0.5, armor[0])
	_c(b, Vector2(-7, 0), Vector2(6.5, 0), 1.4, 1.4, RAG)
	_c(b, Vector2(-7, -19), Vector2(6, -19), 2.8, 2.6, RAG, 0.1)
	_soldier_head(b * Transform2D(p["tilt"], Vector2(1.5, -25)), p, captain)
	_draw_weapon(w, p, back_hand)
	_soldier_arm(b * Vector2(6, -15), w.origin, armor)
	if p["sweep"] > 0.0:
		_draw_sweep(b * Vector2(0, -8), p["sweep"])
	_outline()
	if p["burn"] > 0.0:
		_dissolve(p["burn"], EYE_CORE, EYE)


func _soldier_leg(from: Vector2, foot: Vector2, armor: Array[Color]) -> void:
	var knee := _joint(from, foot, 12.0 * z, 12.0 * z, 1.0)
	_paint(_cones([[from, knee, 3.6 * z, 3.0 * z]], 0.0, 0.0), RAG, 3.4 * z, 0.1)
	_paint(_cones([[knee, foot, 2.7 * z, 2.2 * z]], 0.0, 0.0), armor, 2.6 * z, 0.0)
	_paint(_cones([[foot + Vector2(-1, 0) * z, foot + Vector2(4.5, 1) * z, 2.3 * z, 1.6 * z]], 0.0, 0.0), WOOD, 2.2 * z, 0.0)


func _soldier_arm(from: Vector2, hand: Vector2, armor: Array[Color]) -> void:
	var to := from + (hand - from).limit_length(21.0 * z)
	var elbow := _joint(from, to, 10.8 * z, 10.8 * z, -1.0)
	_paint(_cones([[from, elbow, 3.0 * z, 2.4 * z]], 0.0, 0.0), RAG, 2.8 * z, 0.0)
	_paint(_cones([[elbow, hand, 2.3 * z, 1.8 * z]], 0.0, 0.0), BONE, 2.2 * z, 0.0)
	_paint(_cones([[from + Vector2(0, -1) * z, from.lerp(elbow, 0.55), 4.0 * z, 3.6 * z]], 0.0, 0.0), armor, 3.8 * z, 0.0)
	_paint(_cones([[hand, hand, 2.4 * z, 2.4 * z]], 0.0, 0.0), BONE, 2.2 * z, 0.0)


# Calavera en sombra bajo el sombrero de guerra.
func _soldier_head(h: Transform2D, p: Dictionary, captain: bool) -> void:
	_c(h, Vector2(1.5, 0), Vector2(3, 3), 5.0, 4.0, BONE)
	_dark(_cones([[h * Vector2(0, 0), h * Vector2(2.4, 0.6), 5.4 * z, 4.0 * z]], 0.0, 0.0), DARK)
	for x in [1, 3, 5]:
		_d(h, Vector2(x, 5.4), Vector2(x, 6.4), 0.5, BONE[2])
	var e: float = p["eyes"]
	if e > 0.0:
		for x in [0.6, 4.8]:
			_d(h, Vector2(x, 0), Vector2(x + 0.6, 0), 0.8 + 0.3 * e, EYE)
			_d(h, Vector2(x + 0.3, 0), Vector2(x + 0.3, 0), 0.4 + 0.1 * e, EYE_CORE)
	if captain:
		# Casco con cresta en media luna.
		_p(h, [Vector2(-8, -2), Vector2(-6, -9), Vector2(1, -12), Vector2(8, -9), Vector2(10, -2), Vector2(1, -4)], IRON, 5.0)
		_c(h, Vector2(-10, -1), Vector2(-7, 6), 2.2, 2.4, RUST)
		for side in [-1.0, 1.0]:
			_c(h, Vector2(2, -8), Vector2(2 + 8 * side, -12), 1.5, 1.4, GOLD)
			_c(h, Vector2(2 + 8 * side, -12), Vector2(2 + 9 * side, -19), 1.4, 0.4, GOLD)
	else:
		_p(h, [Vector2(-12, 0), Vector2(1, -10), Vector2(14, 0), Vector2(7, 1.5), Vector2(1, 0.5), Vector2(-6, 1.5)], IRON, 5.0)
		_d(h, Vector2(1, -4.5), Vector2(1, -4.5), 1.5, RUST[2])


func _draw_weapon(w: Transform2D, p: Dictionary, back_hand: Vector2) -> void:
	match p["weapon"]:
		"spear":
			_c(w, Vector2(-26, 0), Vector2(33, 0), 1.1, 1.1, WOOD)
			_c(w, Vector2(33, 0), Vector2(35, 0), 1.7, 1.7, GOLD)
			_p(w, [Vector2(35, -2), Vector2(39, -2.8), Vector2(49, 0), Vector2(39, 2.8), Vector2(35, 2)], STEEL, 2.4)
		"glaive":
			_c(w, Vector2(-28, 0), Vector2(27, 0), 1.2, 1.2, WOOD)
			_c(w, Vector2(27, -2), Vector2(27, 2), 1.4, 1.4, GOLD)
			_p(w, [Vector2(28, -2), Vector2(40, -3.5), Vector2(52, -9), Vector2(48, -1.5), Vector2(40, 3), Vector2(28, 2.4)], STEEL, 2.6)
		"bow":
			var pts := [Vector2(-4, -21), Vector2(0, -13), Vector2(2, 0), Vector2(0, 11), Vector2(-4, 17)]
			for i in 4:
				_c(w, pts[i], pts[i + 1], [0.8, 1.4, 1.4, 1.1][i], [1.4, 1.5, 1.2, 0.8][i], WOOD)
			var nock: Vector2 = back_hand if p["arrow"] else w * Vector2(-4, 0)
			for tip in [pts[0], pts[4]]:
				_dark(_cones([[w * tip, nock, 0.4, 0.4]], 0.0, 0.0), BONE[3])
			if p["arrow"]:
				var tip := w * Vector2(16, 0)
				_dark(_cones([[nock, tip, 0.7, 0.7]], 0.0, 0.0), WOOD[3])
				_dark(_cones([[tip, w * Vector2(20, 0), 1.6, 0.4]], 0.0, 0.0), STEEL[3])


# El estandarte roto que el capitan lleva a la espalda.
func _draw_back_banner(b: Transform2D, p: Dictionary) -> void:
	_c(b, Vector2(-7, 0), Vector2(-9, -46), 1.0, 1.0, WOOD)
	var sway: float = 1.5 * sin(TAU * p["phase"]) - 3.0 * p["wind"]
	_p(b, [Vector2(-9, -46), Vector2(-22 + sway, -44), Vector2(-23 + sway, -26), Vector2(-20 + sway, -29), Vector2(-17 + sway, -20), Vector2(-14 + sway, -25), Vector2(-9, -18)], RUST, 6.0)
	_d(b, Vector2(-16 + sway * 0.6, -36), Vector2(-16 + sway * 0.6, -36), 3.0, BONE[2])
	_d(b, Vector2(-16 + sway * 0.6, -36), Vector2(-16 + sway * 0.6, -36), 1.6, RUST[1])


func _draw_sweep(pivot: Vector2, power: float) -> void:
	var ramp := [IRON[3], STEEL[1], STEEL[2], STEEL[3]]
	for y in cell.y:
		for x in cell.x:
			var v := Vector2(x, y) - pivot
			var t := (v.angle() + 1.7) / (2.5 * power)
			if t < 0.0 or t > 1.0:
				continue
			var k := (v.length() / z - lerpf(68.0, 52.0, t)) / lerpf(2.0, 16.0, t * (1.0 - 0.6 * maxf(0.0, t - 0.8) / 0.2))
			if k > 0.0 and k < 1.0:
				_img.set_pixel(x, y, ramp[clampi(int(t * 0.6 * 4 + k * 1.8), 0, 3)])


# ------------------------------------------------------------------- cuervo
# 0-5 aletea, 6-7 en picado, 8 golpe, 9-11 cae.
func _crow_poses() -> Array:
	var out := []
	for i in 6:
		out.append({"flap": sin(TAU * i / 6.0), "ang": 0.0, "burn": 0.0, "y": -2.0 * sin(TAU * i / 6.0)})
	out.append({"flap": 0.9, "ang": 0.35, "burn": 0.0, "y": 0.0})
	out.append({"flap": 1.15, "ang": 0.45, "burn": 0.0, "y": 0.0})
	out.append({"flap": -0.2, "ang": -0.5, "burn": 0.0, "y": 0.0})
	for k in 3:
		out.append({"flap": -0.5, "ang": 0.9, "burn": [0.0, 0.35, 0.62][k], "y": 6.0 + 4.0 * k})
	return out


func _draw_crow(p: Dictionary) -> void:
	var b := Transform2D(p["ang"], Vector2(48, 42 + p["y"]))
	_wing(b * Transform2D(0.0, Vector2(2, -4)), p["flap"], 0.85)
	for i in 3:
		_c(b, Vector2(-8, 0), Vector2(-20, -2 + 3 * i), 2.6, 1.0, FEATHER)
	_c(b, Vector2(-8, 0), Vector2(6, -1), 5.0, 5.6, FEATHER, 0.1)
	_c(b, Vector2(10, -5), Vector2(11, -5), 4.6, 4.4, FEATHER)
	_c(b, Vector2(14, -5), Vector2(22, -3), 2.2, 0.5, IRON)
	_d(b, Vector2(11.5, -6), Vector2(12, -6), 1.2, EYE)
	_d(b, Vector2(12, -6), Vector2(12, -6), 0.5, EYE_CORE)
	_wing(b * Transform2D(0.0, Vector2(-1, -3)), p["flap"], 1.0)
	_outline()
	if p["burn"] > 0.0:
		_dissolve(p["burn"], EYE_CORE, EYE)


# flap 1 = ala arriba, -1 = abajo.
func _wing(w: Transform2D, flap: float, long: float) -> void:
	var up := -flap
	var elbow := Vector2(-5, 10.0 * up) * long
	for i in 5:
		var t := i / 4.0
		var tip := elbow + Vector2(lerpf(-20, 2, t), (lerpf(16, 12, t)) * up + absf(up) * 2.0 + 3.0) * long
		_c(w, Vector2(lerpf(-5, 4, t), 0).lerp(elbow, 0.6), tip, 3.0, 0.7, FEATHER, 0.08)
	_c(w, Vector2(1, 0), elbow, 3.6, 3.0, FEATHER)


# -------------------------------------------------------------------- aldea
func _idle_poses() -> Array:
	return [0.0, 0.25, 0.5, 0.75]


# Hana, la farolera: kimono claro, pelo recogido y un farol en la mano.
func _draw_hana(u: float) -> void:
	var y := 0.8 * sin(TAU * u)
	var b := Transform2D(0.0, Vector2(44, 44 + y))
	var plum: Array[Color] = [Color8(74, 34, 58), Color8(112, 50, 78), Color8(154, 74, 98), Color8(196, 112, 124)]
	var hair: Array[Color] = [Color8(30, 22, 32), Color8(48, 36, 48), Color8(74, 58, 72)]
	_p(b, [Vector2(-6, -8), Vector2(6, -8), Vector2(9, 24 - y), Vector2(-9, 24 - y)], plum, 6.0)
	_d(b, Vector2(1, -8), Vector2(3, 24 - y), 0.6, plum[0])
	_p(b, [Vector2(-7, 0), Vector2(7, 0), Vector2(7, 6), Vector2(-7, 6)], GOLD, 3.0)
	_c(b, Vector2(-5, -6), Vector2(-7, 6), 3.6, 4.2, plum)
	_c(b, Vector2(0, -15), Vector2(1, -14), 6.6, 6.0, SKIN)
	_c(b, Vector2(-3, -19), Vector2(3, -20), 5.4, 4.6, hair)
	_c(b, Vector2(-6, -16), Vector2(-6, -11), 3.0, 2.0, hair)
	_c(b, Vector2(-5, -25), Vector2(-4, -25), 3.6, 3.4, hair)
	_d(b, Vector2(-9, -27), Vector2(0, -23), 0.6, GOLD[3])
	for x in [0.5, 4.5]:
		_d(b, Vector2(x, -14), Vector2(x, -13.4), 0.7, DARK)
	_c(b, Vector2(5, -5), Vector2(13, 1), 3.4, 4.0, plum)
	_c(b, Vector2(15, 1), Vector2(15, 1), 1.9, 1.9, SKIN)
	_draw_lantern(b * Vector2(16.5, 10) + Vector2(sin(TAU * u), 0))
	_outline()


# Tobei, el viejo soldado: barba blanca, capa de paja y bastón.
func _draw_tobei(u: float) -> void:
	var y := 0.7 * sin(TAU * u)
	var b := Transform2D(0.08, Vector2(46, 44 + y))
	var straw: Array[Color] = [Color8(82, 60, 40), Color8(124, 94, 58), Color8(168, 134, 82), Color8(208, 176, 114)]
	var white: Array[Color] = [Color8(150, 146, 152), Color8(196, 192, 194), Color8(236, 232, 228)]
	for x in [-4, 4]:
		_c(b, Vector2(x, 8), Vector2(x, 23 - y), 3.4, 2.6, BLUE)
	_p(b, [Vector2(-7, -8), Vector2(7, -8), Vector2(8, 14), Vector2(-8, 14)], BLUE, 6.0)
	for i in 7:
		_c(b, Vector2(-7 + 2.2 * i, -9), Vector2(-13 + 4.2 * i, 8 + (i % 2) * 3), 2.4, 1.2, straw, 0.15)
	_c(b, Vector2(1, -15), Vector2(2, -14), 6.4, 5.6, SKIN)
	_c(b, Vector2(3, -10), Vector2(4, -2), 4.2, 0.8, white, 0.1)
	_c(b, Vector2(-5, -15), Vector2(-4, -11), 2.6, 2.2, white)
	_d(b, Vector2(0, -17.4), Vector2(3, -16.6), 0.8, white[2])
	_d(b, Vector2(5, -16.6), Vector2(8, -17.4), 0.8, white[2])
	for x in [2.0, 6.0]:
		_d(b, Vector2(x, -14.6), Vector2(x + 0.8, -14.6), 0.5, DARK)
	_p(b, [Vector2(-11, -17), Vector2(1, -27), Vector2(14, -17), Vector2(6, -18), Vector2(-4, -18)], straw, 5.0)
	var root := Transform2D(0.0, Vector2(46, 44))
	_c(root, Vector2(16, -20), Vector2(15, 24), 1.4, 1.3, WOOD)
	_c(b, Vector2(6, -5), Vector2(15, -3), 3.0, 2.4, BLUE)
	_c(b, Vector2(15.5, -3), Vector2(15.5, -3), 2.1, 2.1, SKIN)
	_outline()


func _draw_lantern(at: Vector2) -> void:
	var glow: Array[Color] = [Color8(214, 116, 48), Color8(246, 168, 74), Color8(255, 212, 124), Color8(255, 240, 190)]
	var t := Transform2D(0.0, at)
	_d(t, Vector2(0, -8), Vector2(0, -4), 0.4, WOOD[2])
	_c(t, Vector2(0, -1), Vector2(0, 3), 4.2, 4.2, glow)
	_d(t, Vector2(-2.6, -5), Vector2(2.6, -5), 0.9, WOOD[0])
	_d(t, Vector2(-2.6, 7), Vector2(2.6, 7), 0.9, WOOD[0])
