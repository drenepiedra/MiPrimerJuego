extends "res://tools/boss_painter.gd"

# Dibuja a los caidos del Campo de las Banderas Rotas:
#  - assets/enemies/campo/ashigaru.png, arquero.png y capitan.png (soldados sin
#    descanso: sombrero de guerra, cara en sombra y ojos azules)
#  - assets/enemies/campo/cuervo.png
# Miran a la derecha. Las armas son rigidas: siempre la misma forma, girada.
# Ejecutar: godot --headless --path . --script res://tools/make_field_enemies.gd
# y despues tools/build_sprite_frames.gd (alli se repiten las celdas y columnas).

const ENEMIES := "res://assets/enemies/campo/"
const COLS := 6
const GROUND := 25.0

const IRON: Array[Color] = [Color8(30, 30, 42), Color8(48, 50, 66), Color8(74, 78, 96), Color8(112, 118, 134), Color8(164, 170, 180)]
const RUST: Array[Color] = [Color8(62, 24, 28), Color8(98, 38, 36), Color8(136, 58, 46), Color8(176, 88, 62)]
const BLUE: Array[Color] = [Color8(24, 30, 54), Color8(36, 48, 80), Color8(54, 72, 110), Color8(82, 104, 142)]
const RAG: Array[Color] = [Color8(40, 34, 42), Color8(62, 54, 60), Color8(90, 80, 80), Color8(124, 112, 104)]
const BONE: Array[Color] = [Color8(104, 90, 88), Color8(152, 138, 124), Color8(200, 188, 164), Color8(236, 228, 206)]
const WOOD: Array[Color] = [Color8(54, 34, 32), Color8(86, 56, 44), Color8(124, 84, 58), Color8(164, 118, 80)]
const STRAW: Array[Color] = [Color8(74, 56, 40), Color8(114, 88, 56), Color8(156, 126, 78), Color8(200, 170, 110)]
const STEEL: Array[Color] = [Color8(94, 104, 124), Color8(150, 160, 176), Color8(208, 216, 226), Color8(250, 252, 255)]
const GOLD: Array[Color] = [Color8(94, 54, 24), Color8(150, 94, 34), Color8(208, 148, 52), Color8(246, 204, 96)]
const FEATHER: Array[Color] = [Color8(20, 18, 30), Color8(32, 30, 48), Color8(50, 48, 74), Color8(80, 80, 114), Color8(120, 124, 158)]
const EYE := Color8(96, 206, 255)
const EYE_CORE := Color8(226, 248, 255)
const DARK := Color8(16, 12, 22)

var z := 1.0  # escala de la figura (el capitan es mas grande)
var center := Vector2(80, 72)


func _initialize() -> void:
	outline = Color8(12, 8, 16)
	line = Color8(24, 18, 28)
	z = 1.2
	cell = Vector2i(192, 136)
	center = Vector2(96, 90)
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
	quit(0 if ok else 1)


# ------------------------------------------------------------ poses de soldado
func _pose(over := {}) -> Dictionary:
	var p := {
		"hip": Vector2(0, 5), "lean": 0.1, "tilt": 0.0, "foot_f": Vector2(7, GROUND), "foot_b": Vector2(-7, GROUND),
		"grip": Vector2(9, -3), "ang": -1.25, "hold": -11.0, "weapon": "spear", "draw": 0.0, "arrow": false,
		"phase": 0.0, "wind": 0.0, "eyes": 1.0, "burn": 0.0,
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
		out.append(_pose({"weapon": weapon, "hip": Vector2(4, 7), "lean": 0.3, "foot_f": Vector2(14, GROUND), "foot_b": Vector2(-13, GROUND), "grip": Vector2([18, 14][i], [-10, 8][i]), "ang": [-0.8, 0.7][i], "phase": 0.3 * i, "wind": 1.0, "eyes": 1.8}))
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
	elif p["weapon"] == "spear":
		_draw_pennant(b, p)
	else:
		_draw_quiver(b)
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
	# Emblema borrado del peto, remaches y cuerdas del cinturon.
	_d(b, Vector2(2, -10.5), Vector2(2, -10.5), 2.5, BONE[1])
	_d(b, Vector2(2, -10.5), Vector2(2, -10.5), 1.3, armor[1])
	for q in [Vector2(-5, -15.5), Vector2(5, -15.5), Vector2(-5, -5.5), Vector2(5, -5.5)]:
		_d(b, q, q, 0.6, GOLD[2])
	_c(b, Vector2(4, 0), Vector2(5 - 2.0 * p["wind"], 9), 0.9, 0.7, BONE)
	_c(b, Vector2(-7, -19), Vector2(6, -19), 2.8, 2.6, RAG, 0.1)
	if p["weapon"] == "bow":
		for i in 5:
			_c(b, Vector2(-7 + 2.4 * i, -20), Vector2(-14 + 3.4 * i - 3.0 * p["wind"], -7 + (i % 2) * 3), 2.3, 1.0, STRAW, 0.15)
	_soldier_head(b * Transform2D(p["tilt"], Vector2(1.5, -25)), p, captain)
	_draw_weapon(w, p, back_hand)
	_soldier_arm(b * Vector2(6, -15), w.origin, armor)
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
	# Hombrera de tres laminas con el canto a la luz.
	for i in 3:
		var at := from.lerp(elbow, 0.08 + 0.26 * i) + Vector2(0, -1) * z
		_paint(_cones([[at + Vector2(-2.4, 0) * z, at + Vector2(2.4, 0) * z, 2.6 * z, 2.6 * z]], 0.0, 0.0), armor, 2.6 * z, 0.0)
		_dark(_cones([[at + Vector2(-2.6, 1.9) * z, at + Vector2(2.6, 1.9) * z, 0.4 * z, 0.4 * z]], 0.0, 0.0), armor[3])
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
			_d(h, Vector2(x - 0.6 * e, -0.2 * e), Vector2(x + 0.8, 0), 0.9 + 0.35 * e, EYE)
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
		# Costillas del sombrero, mella y emblema dorado.
		for x in [-7.0, -2.5, 4.5, 9.0]:
			_d(h, Vector2(lerpf(1.0, x, 0.25), -7.6), Vector2(x, -1.4), 0.35, IRON[0])
		_d(h, Vector2(1.4, -4.4), Vector2(1.4, -4.4), 1.9, GOLD[1])
		_d(h, Vector2(1.2, -4.7), Vector2(1.2, -4.7), 1.1, GOLD[3])
		_c(h, Vector2(-3, 2), Vector2(-1, 7), 0.6, 0.5, BONE)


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


# Banderin roto de la tropa, con el asta a la espalda.
func _draw_pennant(b: Transform2D, p: Dictionary) -> void:
	_c(b, Vector2(-7, -4), Vector2(-10, -44), 0.9, 0.8, WOOD)
	var sway: float = 1.2 * sin(TAU * p["phase"]) - 4.0 * p["wind"]
	_p(b, [Vector2(-10, -44), Vector2(-19 + sway, -42), Vector2(-20 + sway, -31), Vector2(-17 + sway, -33), Vector2(-15 + sway, -25), Vector2(-12 + sway * 0.5, -30), Vector2(-9, -26)], RUST, 4.0)
	_d(b, Vector2(-14.5 + sway * 0.6, -37), Vector2(-14.5 + sway * 0.6, -37), 1.8, BONE[2])


func _draw_quiver(b: Transform2D) -> void:
	for i in 4:
		var top := Vector2(-15 + 2.4 * i, -31 - (i % 2) * 2)
		_c(b, Vector2(-9 + i, -14), top, 0.6, 0.6, WOOD)
		_c(b, top, top + Vector2(-0.8, -4), 1.5, 0.9, BONE)
	_c(b, Vector2(-11, -21), Vector2(-5, -5), 3.6, 3.0, WOOD, 0.15)
	_c(b, Vector2(-12.4, -21.6), Vector2(-8.4, -23), 1.2, 1.2, GOLD)


# El estandarte roto que el capitan lleva a la espalda.
func _draw_back_banner(b: Transform2D, p: Dictionary) -> void:
	_c(b, Vector2(-7, 0), Vector2(-9, -46), 1.0, 1.0, WOOD)
	var sway: float = 1.5 * sin(TAU * p["phase"]) - 3.0 * p["wind"]
	_p(b, [Vector2(-9, -46), Vector2(-22 + sway, -44), Vector2(-23 + sway, -26), Vector2(-20 + sway, -29), Vector2(-17 + sway, -20), Vector2(-14 + sway, -25), Vector2(-9, -18)], RUST, 6.0)
	_d(b, Vector2(-16 + sway * 0.6, -36), Vector2(-16 + sway * 0.6, -36), 3.0, BONE[2])
	_d(b, Vector2(-16 + sway * 0.6, -36), Vector2(-16 + sway * 0.6, -36), 1.6, RUST[1])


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
	for i in 3:
		_c(b, Vector2(5 - 2 * i, -7 + i), Vector2(1 - 3 * i, -12 + 2 * i), 1.8, 0.5, FEATHER)
	for x in [-3, 2]:
		_c(b, Vector2(x, 4), Vector2(x - 3, 8), 0.8, 0.5, IRON)
	_c(b, Vector2(14, -5), Vector2(23, -2), 2.6, 0.5, BONE)
	_d(b, Vector2(14, -3.6), Vector2(21, -2), 0.5, DARK)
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
