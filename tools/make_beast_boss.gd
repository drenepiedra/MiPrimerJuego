extends SceneTree

# Dibuja la hoja de la Bestia Voraz: fiera de obsidiana con craneo de hueso,
# cuernos, melena de fuego y rayas de lava. Mira a la izquierda.
# Cada fotograma es una pose (cuerpo, cabeza, mandibula, patas) que se pinta
# por piezas, de atras adelante, con paleta corta.
# Ejecutar: godot --headless --path . --script res://tools/make_beast_boss.gd
# y despues tools/build_sprite_frames.gd (alli se repiten CELL y COLS).

const OUT := "res://assets/enemies/bestia/bestia.png"
const CELL := Vector2i(264, 236)
const COLS := 6
const GROUND := 160.0  # suelo dentro de la celda
const ORIGIN := Vector2(20, 28)  # margen para cuernos, llamas y saltos

const OUTLINE := Color8(14, 9, 16)
const FUR: Array[Color] = [
	Color8(28, 19, 30), Color8(44, 31, 45), Color8(66, 47, 62),
	Color8(94, 69, 82), Color8(130, 100, 108), Color8(172, 142, 142),
]
const FUR_FAR: Array[Color] = [
	Color8(20, 13, 22), Color8(28, 19, 30), Color8(40, 28, 41),
	Color8(54, 38, 52), Color8(70, 50, 64),
]
const BONE: Array[Color] = [
	Color8(74, 44, 48), Color8(122, 82, 72), Color8(172, 132, 104),
	Color8(214, 182, 144), Color8(240, 220, 184), Color8(255, 246, 222),
]
const TOOTH: Array[Color] = [Color8(122, 82, 72), Color8(214, 182, 144), Color8(240, 220, 184), Color8(255, 246, 222), Color8(255, 246, 222)]
const TOOTH_FAR: Array[Color] = [Color8(74, 44, 48), Color8(122, 82, 72), Color8(172, 132, 104)]
const HORN: Array[Color] = [
	Color8(26, 16, 24), Color8(48, 30, 38), Color8(80, 52, 54),
	Color8(122, 84, 74), Color8(170, 126, 100), Color8(212, 172, 134),
]
# De frio (borde) a caliente (corazon); igual que tools/make_beast_fire.gd.
const FIRE: Array[Color] = [
	Color8(140, 26, 24), Color8(206, 48, 20), Color8(240, 94, 22),
	Color8(253, 150, 34), Color8(255, 206, 74), Color8(255, 242, 170),
]
const LIGHT := Vector3(-0.46, -0.72, 0.52)

const SKULL := [
	Vector2(7, -9), Vector2(1, -17), Vector2(-9, -20), Vector2(-19, -17),
	Vector2(-25, -11), Vector2(-35, -9), Vector2(-46, -8), Vector2(-52, -3),
	Vector2(-51, 3), Vector2(-45, 5), Vector2(-34, 4), Vector2(-22, 6),
	Vector2(-14, 11), Vector2(-3, 13), Vector2(6, 6),
]
const JAW_PIVOT := Vector2(-5, 8)
const JAW := [
	Vector2(4, -5), Vector2(-7, 0), Vector2(-20, 3), Vector2(-33, 3),
	Vector2(-43, 0), Vector2(-46, 5), Vector2(-41, 11), Vector2(-28, 13),
	Vector2(-13, 13), Vector2(1, 9), Vector2(7, 2),
]

var _img: Image
var _solid := PackedByteArray()  # 1 donde hay cuerpo (no fuego)


func _initialize() -> void:
	var poses := _poses()
	var rows := ceili(float(poses.size()) / COLS)
	var sheet := Image.create_empty(CELL.x * COLS, CELL.y * rows, false, Image.FORMAT_RGBA8)
	for i in poses.size():
		_draw_pose(poses[i])
		sheet.blit_rect(_img, Rect2i(Vector2i.ZERO, CELL), Vector2i((i % COLS) * CELL.x, (i / COLS) * CELL.y))
	var err := sheet.save_png(OUT)
	if err != OK:
		push_error("No se pudo guardar bestia.png: %s" % error_string(err))
		quit(1)
		return
	print("Bestia: %d fotogramas, %s" % [poses.size(), sheet.get_size()])
	quit()


# ---------------------------------------------------------------------- poses
func _pose(over := {}) -> Dictionary:
	var p := {
		"body": Vector2.ZERO, "pitch": 0.0, "head": Vector2.ZERO, "tilt": 0.0, "jaw": 0.24,
		# desplazamiento de cada pata: delantera/trasera, cercana/lejana
		"fn": Vector2.ZERO, "ff": Vector2.ZERO, "hn": Vector2.ZERO, "hf": Vector2.ZERO,
		"phase": 0.0, "fire": 1.0, "wind": 0.0, "tail": 0.0, "eye": true, "burn": 0.0,
	}
	p.merge(over, true)
	return p


func _poses() -> Array:
	var out := []
	# 0-5 reposo: respira.
	for i in 6:
		var a := TAU * i / 6.0
		out.append(_pose({
			"body": Vector2(0, 1.4 * sin(a)), "head": Vector2(0, 1.6 * sin(a - 0.8)),
			"jaw": 0.32 + 0.08 * sin(a - 0.8), "phase": i / 6.0, "tail": sin(a) * 0.5,
		}))
	# 6-11 trote: las patas van en diagonal.
	for i in 6:
		var a := TAU * i / 6.0
		out.append(_pose({
			"body": Vector2(0, -2.0 * absf(sin(a))), "pitch": 0.025 * sin(a * 2.0),
			"head": Vector2(-1.5, 2.0 * sin(a * 2.0 + 0.6)), "tilt": -0.05, "jaw": 0.3 + 0.08 * sin(a),
			"fn": _step(a), "hf": _step(a + 0.4), "ff": _step(a + PI), "hn": _step(a + PI + 0.4),
			"phase": i / 6.0, "wind": 0.35, "tail": sin(a) * 0.8,
		}))
	# 12-17 mordisco: se agazapa, abre las fauces, salta y cierra.
	out.append(_pose({"body": Vector2(7, 7), "pitch": -0.07, "head": Vector2(4, 5), "jaw": 0.3, "phase": 0.0, "tail": 0.6}))
	out.append(_pose({"body": Vector2(11, 9), "pitch": -0.1, "head": Vector2(6, 3), "tilt": 0.12, "jaw": 0.55, "phase": 0.17, "tail": 1.0, "fire": 1.12}))
	out.append(_pose({"body": Vector2(9, 8), "pitch": -0.05, "head": Vector2(2, 0), "tilt": 0.24, "jaw": 0.9, "phase": 0.33, "tail": 1.0, "fire": 1.2}))
	out.append(_pose({"body": Vector2(-10, -6), "pitch": 0.06, "head": Vector2(-7, -3), "tilt": 0.26, "jaw": 1.0, "fn": Vector2(-24, -13), "ff": Vector2(-30, -17), "hn": Vector2(15, 0), "hf": Vector2(9, -1), "phase": 0.5, "wind": 1.0, "fire": 1.15}))
	out.append(_pose({"body": Vector2(-15, -4), "pitch": 0.0, "head": Vector2(-9, 1), "tilt": 0.1, "jaw": 0.75, "fn": Vector2(-28, -6), "ff": Vector2(-33, -10), "hn": Vector2(12, -5), "hf": Vector2(6, -7), "phase": 0.67, "wind": 1.0, "fire": 1.1}))
	out.append(_pose({"body": Vector2(-12, 3), "pitch": -0.05, "head": Vector2(-8, 5), "tilt": -0.1, "jaw": 0.05, "fn": Vector2(-21, 0), "ff": Vector2(-25, 0), "hn": Vector2(-3, 0), "hf": Vector2(-8, 0), "phase": 0.83, "wind": 0.6}))
	# 18-21 se alza para golpear el suelo.
	out.append(_pose({"body": Vector2(4, 4), "pitch": 0.04, "head": Vector2(2, 2), "tilt": 0.05, "phase": 0.0}))
	out.append(_pose({"body": Vector2(7, -3), "pitch": 0.2, "head": Vector2(3, -1), "tilt": 0.0, "jaw": 0.5, "fn": Vector2(-7, -17), "ff": Vector2(-3, -12), "phase": 0.17, "fire": 1.1}))
	out.append(_pose({"body": Vector2(10, -5), "pitch": 0.36, "head": Vector2(5, 0), "tilt": -0.05, "jaw": 0.8, "fn": Vector2(-10, -36), "ff": Vector2(-2, -29), "phase": 0.33, "fire": 1.2}))
	out.append(_pose({"body": Vector2(10, -6), "pitch": 0.41, "head": Vector2(4, 4), "tilt": -0.1, "jaw": 0.95, "fn": Vector2(-13, -41), "ff": Vector2(-5, -34), "phase": 0.5, "fire": 1.25}))
	# 22-23 zarpazo al suelo.
	out.append(_pose({"body": Vector2(-4, 9), "pitch": -0.13, "head": Vector2(-4, 5), "tilt": 0.1, "jaw": 0.85, "fn": Vector2(-15, 1), "ff": Vector2(-20, 0), "phase": 0.67, "fire": 1.3}))
	out.append(_pose({"body": Vector2(-3, 6), "pitch": -0.08, "head": Vector2(-3, 4), "tilt": 0.1, "jaw": 0.7, "fn": Vector2(-15, 0), "ff": Vector2(-20, 0), "phase": 0.83, "fire": 1.2}))
	# 24 golpe recibido.
	out.append(_pose({"body": Vector2(7, 1), "pitch": 0.08, "head": Vector2(5, -3), "tilt": 0.35, "jaw": 0.6, "phase": 0.4, "wind": -0.4, "fire": 0.8}))
	# 25-30 muerte: se desploma, se apaga y se vuelve ceniza.
	out.append(_pose({"body": Vector2(4, 4), "pitch": 0.05, "head": Vector2(4, -4), "tilt": 0.42, "jaw": 0.9, "phase": 0.1, "fire": 0.85}))
	out.append(_pose({"body": Vector2(2, 15), "pitch": -0.06, "head": Vector2(0, 8), "tilt": 0.1, "jaw": 0.6, "fn": Vector2(-12, 0), "ff": Vector2(-17, 0), "phase": 0.3, "fire": 0.6}))
	out.append(_pose({"body": Vector2(0, 25), "pitch": -0.05, "head": Vector2(-3, 16), "tilt": -0.02, "jaw": 0.3, "fn": Vector2(-22, 1), "ff": Vector2(-28, 0), "hn": Vector2(-8, 1), "hf": Vector2(-14, 0), "phase": 0.5, "fire": 0.35, "eye": false, "burn": 0.12}))
	for k in 3:
		out.append(_pose({"body": Vector2(0, 27), "pitch": -0.05, "head": Vector2(-3, 18), "tilt": -0.04, "jaw": 0.22, "fn": Vector2(-22, 1), "ff": Vector2(-28, 0), "hn": Vector2(-8, 1), "hf": Vector2(-14, 0), "phase": 0.6 + 0.15 * k, "fire": [0.2, 0.0, 0.0][k], "eye": false, "burn": [0.34, 0.55, 0.76][k]}))
	return out


# Paso de una pata: medio ciclo apoyada hacia atras y medio adelantandose.
func _step(a: float) -> Vector2:
	return Vector2(-13.0 * cos(a), -10.0 * maxf(0.0, -sin(a)))


# --------------------------------------------------------------------- dibujo
func _draw_pose(p: Dictionary) -> void:
	_img = Image.create_empty(CELL.x, CELL.y, false, Image.FORMAT_RGBA8)
	_solid.resize(CELL.x * CELL.y)
	_solid.fill(0)
	# Marco del cuerpo: gira sobre la cadera.
	var hip0 := Vector2(152, 86)
	var body := Transform2D(p["pitch"], hip0 + ORIGIN + p["body"]) * Transform2D(0.0, -hip0)
	var neck_end: Vector2 = body * Vector2(64, 68) + p["head"]
	var head := Transform2D(p["pitch"] * 0.35 + p["tilt"], neck_end)
	var fire: float = p["fire"]

	_draw_tail(p, body)
	_draw_hind(body * Vector2(147, 87), Vector2(ORIGIN.x + 141, GROUND - 4) + p["hf"], FUR_FAR)
	_draw_front(body * Vector2(80, 88), Vector2(ORIGIN.x + 68, GROUND - 4) + p["ff"], FUR_FAR)
	_draw_horn(head, Vector2(-7, -2), true)
	# Llamas del lomo y la melena, detras del cuerpo.
	if fire > 0.05:
		var back := []
		for i in 7:
			var t := i / 6.0
			back.append([body * Vector2(lerpf(104, 160, t), lerpf(66, 74, t)), lerpf(23, 12, t), lerpf(7.0, 4.5, t), 0.9 + 0.1 * t])
		for i in 7:
			var t := i / 6.0
			back.append([neck_end.lerp(body * Vector2(104, 62), t) + Vector2(4, -7 - 7.0 * sin(t * PI)), lerpf(28, 37, sin(t * PI)), 9.5, 0.55 + 0.25 * t])
		_draw_flames(back, p, 0)
	# Tronco.
	var trunk := [
		[body * Vector2(90, 82), body * Vector2(120, 85), 25.0, 18.0],
		[body * Vector2(120, 85), body * Vector2(151, 84), 18.0, 18.5],
		[body * Vector2(96, 70), body * Vector2(118, 76), 18.0, 13.0],
		[body * Vector2(82, 80), neck_end + Vector2(4, 1), 23.0, 15.0],
	]
	_paint(_cones(trunk, 7.0, 2.6), FUR, 17.0, 0.16)
	_draw_stripes(body, p)
	_draw_hind(body * Vector2(156, 88), Vector2(ORIGIN.x + 154, GROUND) + p["hn"], FUR)
	_draw_front(body * Vector2(90, 90), Vector2(ORIGIN.x + 82, GROUND) + p["fn"], FUR)
	# Gorguera de fuego por delante del cuello.
	if fire > 0.05:
		var ruff := []
		for i in 6:
			var t := i / 5.0
			ruff.append([neck_end + Vector2(lerpf(9, 6, t), lerpf(-12, 17, t)), lerpf(31, 21, t), lerpf(8.5, 6.0, t), lerpf(0.95, 1.75, t)])
		_draw_flames(ruff, p, 40)
	_draw_head(head, p)
	_draw_horn(head, Vector2.ZERO, false)
	_outline()
	if p["burn"] > 0.0:
		_burn(p["burn"])


func _draw_tail(p: Dictionary, body: Transform2D) -> void:
	var pts: Array[Vector2] = [body * Vector2(164, 80)]
	var ang: float = -0.55 + p["pitch"] + 0.3 * float(p["wind"])
	for i in 5:
		ang += (0.26 if i < 2 else -0.42) + 0.16 * p["tail"]
		pts.append(pts[-1] + Vector2(9, 0).rotated(ang))
	var cones := []
	for i in 5:
		cones.append([pts[i], pts[i + 1], lerpf(7.5, 3.0, i / 5.0), lerpf(7.5, 3.0, (i + 1) / 5.0)])
	if p["fire"] > 0.05:
		_draw_flames([[pts[5], 22, 7.0, 0.75], [pts[5] + Vector2(-3, 1), 15, 5.0, 0.2], [pts[4], 14, 5.0, 1.0]], p, 80)
	_paint(_cones(cones, 3.0, 1.6), FUR, 6.0, 0.14)


# Dos huesos: devuelve la articulacion entre a y b.
func _joint(a: Vector2, b: Vector2, l1: float, l2: float, side: float) -> Vector2:
	var d := clampf(a.distance_to(b), absf(l1 - l2) + 0.5, l1 + l2 - 0.1)
	var x := (l1 * l1 - l2 * l2 + d * d) / (2.0 * d)
	var dir := (b - a).normalized()
	return a + dir * x + dir.orthogonal() * side * sqrt(maxf(0.0, l1 * l1 - x * x))


func _draw_front(shoulder: Vector2, foot: Vector2, ramp: Array[Color]) -> void:
	var wrist := foot + Vector2(5, -10)
	var elbow := _joint(shoulder, wrist, 20.0, 19.0, -1.0)
	_draw_claws(foot, ramp)
	_paint(_cones([
		[shoulder, elbow, 14.5, 9.0], [elbow, wrist, 9.0, 6.8],
		[wrist, foot + Vector2(-3, -5), 7.0, 7.0], [foot + Vector2(-3, -5), foot + Vector2(-8, -4), 6.5, 4.6],
	], 4.0, 1.7), ramp, 11.0, 0.14)


func _draw_hind(hip: Vector2, foot: Vector2, ramp: Array[Color]) -> void:
	var hock := foot + Vector2(11, -15)
	var knee := _joint(hip, hock, 21.0, 19.0, 1.0)
	_draw_claws(foot, ramp)
	_paint(_cones([
		[hip, knee, 17.5, 10.0], [knee, hock, 9.5, 5.6],
		[hock, foot + Vector2(2, -5), 5.6, 5.6], [foot + Vector2(2, -5), foot + Vector2(-7, -4), 6.2, 4.4],
	], 4.0, 1.7), ramp, 12.0, 0.14)


func _draw_claws(foot: Vector2, ramp: Array[Color]) -> void:
	var cones := []
	for i in 3:
		var o := foot + Vector2(-9 + i * 5, -3 + i * 0.6)
		cones.append([o, o + Vector2(-6, 4.0), 2.4, 0.5])
	_paint(_cones(cones, 0.0, 0.0), BONE if ramp == FUR else HORN, 3.0, 0.0)


# Rayas de lava en el costado, pegadas al marco del cuerpo.
func _draw_stripes(body: Transform2D, p: Dictionary) -> void:
	var glow: float = 0.5 + 0.5 * sin(TAU * p["phase"])
	var hot := clampf(p["fire"], 0.0, 1.0)
	for i in 5:
		var x := 109.0 + i * 9.0
		var pts := [Vector2(x + 5, 65 + i), Vector2(x, 73 + i), Vector2(x - 2, 82 + i), Vector2(x + 1, [92, 97, 94, 98, 91][i])]
		_stripe(body, pts, 2.7 - 0.2 * absf(i - 1.5), glow, hot)


func _stripe(body: Transform2D, pts: Array, width: float, glow: float, hot: float) -> void:
	var cones := []
	for i in pts.size() - 1:
		cones.append([body * pts[i], body * pts[i + 1], width * sin(PI * (i + 0.35) / 3.7), width * sin(PI * (i + 1.35) / 3.7)])
	var f := _cones(cones, 1.0, 0.0)
	var r: Rect2i = f["rect"]
	for y in r.size.y:
		for x in r.size.x:
			var d: float = f["sd"][y * r.size.x + x]
			var q := r.position + Vector2i(x, y)
			if d > 0.9 or not _inside(q) or _solid[q.y * CELL.x + q.x] == 0:
				continue
			var c := FUR[0]
			if d < 0.0:
				c = FIRE[clampi(int((-d * 1.5 + 0.8 + glow * 0.9) * hot), 0, 4)]
			_img.set_pixelv(q, c)


func _draw_horn(head: Transform2D, off: Vector2, far: bool) -> void:
	var pts := [Vector2(-5, -13), Vector2(6, -23), Vector2(11, -35), Vector2(6, -47), Vector2(-6, -55), Vector2(-17, -56)]
	var rad := [7.5, 6.6, 5.4, 4.2, 2.7, 0.6]
	var cones := []
	for i in 5:
		cones.append([head * (pts[i] * (0.9 if far else 1.0) + off), head * (pts[i + 1] * (0.9 if far else 1.0) + off), rad[i], rad[i + 1]])
	var f := _cones(cones, 1.0, 0.0)
	f["rings"] = true
	var ramp: Array[Color] = HORN
	if far:
		ramp = [HORN[0], HORN[0], HORN[1], HORN[2], HORN[3]] as Array[Color]
	_paint(f, ramp, 6.0, 0.05)


func _draw_head(head: Transform2D, p: Dictionary) -> void:
	var jaw := head * Transform2D(-p["jaw"], JAW_PIVOT)
	var alive: bool = p["eye"]
	# Garganta encendida entre las dos mandibulas.
	var mouth := PackedVector2Array([
		head * Vector2(0, 6), head * Vector2(-20, 4), head * Vector2(-44, 3),
		jaw * Vector2(-40, 5), jaw * Vector2(-20, 8), jaw * Vector2(2, 5),
	])
	var throat := head * Vector2(-10, 9)
	var m := _poly(mouth)
	var r: Rect2i = m["rect"]
	for y in r.size.y:
		for x in r.size.x:
			var q := r.position + Vector2i(x, y)
			if m["sd"][y * r.size.x + x] > 0.0 or not _inside(q):
				continue
			var heat: float = 1.0 - Vector2(q).distance_to(throat) / 34.0 + 0.12 * (_noise(q.x * 0.3, q.y * 0.3 + p["phase"] * 9.0) - 0.5)
			var c := Color8(58, 14, 24)
			if alive and heat > 0.18:
				c = FIRE[clampi(int((heat - 0.18) * 7.0), 0, 5)]
			_put(q, c)
	# Lengua.
	_paint(_cones([[jaw * Vector2(-8, 2), jaw * Vector2(-24, 0), 3.4, 3.4], [jaw * Vector2(-24, 0), jaw * Vector2(-35, -2), 3.4, 1.6]], 1.0, 0.0),
		[Color8(104, 20, 34), Color8(150, 32, 40), Color8(200, 58, 54), Color8(232, 102, 82)] as Array[Color], 3.0, 0.0)
	# Colmillos lejanos, mandibula, colmillos cercanos, craneo.
	_teeth(jaw, [[-38, 2, 10, 2.4]], -1.0, true)
	_paint(_poly(_smooth(jaw, JAW)), BONE, 7.0, 0.07)
	_teeth(jaw, [[-42, 3, 15, 3.0], [-33, 4, 7, 2.2], [-26, 4, 6, 2.0], [-19, 4, 5, 1.9]], -1.0, false)
	_teeth(head, [[-42, 3, 11, 2.4]], 1.0, true)
	_teeth(head, [[-47, 2, 17, 3.3], [-38, 3, 8, 2.3], [-31, 3, 7, 2.2], [-24, 4, 6, 2.0], [-18, 6, 5, 1.8]], 1.0, false)
	_paint(_poly(_smooth(head, SKULL)), BONE, 9.0, 0.07)
	# Grietas del hueso, fosa nasal, cuenca y ojo.
	for seg in [[Vector2(-31, -8), Vector2(-28, -3)], [Vector2(-28, -3), Vector2(-31, 1)], [Vector2(-3, -15), Vector2(-1, -8)], [Vector2(-1, -8), Vector2(-4, -3)], [Vector2(-9, 9), Vector2(-7, 4)]]:
		_dark(_cones([[head * seg[0], head * seg[1], 0.55, 0.45]], 0.0, 0.0), BONE[1])
	_dark(_cones([[head * Vector2(-47, -3), head * Vector2(-43, -5), 1.9, 0.9]], 0.0, 0.0), OUTLINE)
	_dark(_poly(PackedVector2Array([head * Vector2(-26, -6), head * Vector2(-12, -14), head * Vector2(-6, -8), head * Vector2(-9, -1), head * Vector2(-18, 0)])), OUTLINE)
	# Ceja: hueso que cae sobre la cuenca y le da el gesto.
	_paint(_cones([[head * Vector2(-28, -8), head * Vector2(-8, -16), 2.4, 3.6]], 0.0, 0.0), BONE, 4.0, 0.0)
	if alive:
		_dark(_poly(PackedVector2Array([head * Vector2(-23, -5), head * Vector2(-9, -10), head * Vector2(-11, -4), head * Vector2(-18, -2)])), FIRE[2])
		_dark(_cones([[head * Vector2(-19, -4.4), head * Vector2(-12, -6.6), 1.0, 1.4]], 0.0, 0.0), FIRE[5])


func _teeth(t: Transform2D, list: Array, down: float, far: bool) -> void:
	for d in list:
		var root := Vector2(d[0], d[1])
		var mid := root + Vector2(-1.5, d[2] * 0.55 * down)
		var tip := root + Vector2(1.0, d[2] * down)
		_paint(_cones([[t * root, t * mid, d[3], d[3] * 0.72], [t * mid, t * tip, d[3] * 0.72, 0.3]], 0.5, 0.0),
			TOOTH_FAR if far else TOOTH, 2.6, 0.0)


# Lenguas de fuego: [raiz, largo, grosor, angulo hacia atras].
func _draw_flames(tongues: Array, p: Dictionary, salt: int) -> void:
	var heat := PackedFloat32Array()
	heat.resize(CELL.x * CELL.y)
	for i in tongues.size():
		var tg: Array = tongues[i]
		var seed_i := _hash(i + salt, 7)
		var a: float = TAU * (p["phase"] + seed_i)
		var length: float = tg[1] * p["fire"] * (0.86 + 0.2 * sin(a) + 0.16 * (_hash(i, salt) - 0.5))
		var ang: float = -PI * 0.5 + tg[3] * 0.62 + 0.45 * p["wind"]
		var pos: Vector2 = tg[0]
		var n := 14
		for s in n:
			var t := s / float(n - 1)
			var rad: float = tg[2] * (0.35 + 0.65 * minf(1.0, p["fire"])) * pow(1.0 - t, 0.75) * (0.8 + 0.5 * sin(PI * minf(1.0, t * 1.6 + 0.2)) * 0.6) + 0.4
			var bend := sin(a - t * 4.4) * 0.55 * t
			var dir := Vector2.from_angle(ang + bend - 0.35 * t)
			pos += dir * length / n
			for y in range(floori(pos.y - rad), ceili(pos.y + rad) + 1):
				for x in range(floori(pos.x - rad), ceili(pos.x + rad) + 1):
					if not _inside(Vector2i(x, y)):
						continue
					var k := 1.0 - Vector2(x, y).distance_to(pos) / rad
					if k > 0.0:
						var v := (0.1 + 0.9 * k) * (1.0 - 0.55 * t)
						heat[y * CELL.x + x] = maxf(heat[y * CELL.x + x] * 0.9, v)
	for y in CELL.y:
		for x in CELL.x:
			var v := heat[y * CELL.x + x]
			if v <= 0.07:
				continue
			v += 0.12 * (_noise(x * 0.22, y * 0.12 + p["phase"] * 6.0 + salt) - 0.5)
			_img.set_pixel(x, y, FIRE[clampi(int(v * 6.6), 0, 5)])
			_solid[y * CELL.x + x] = 0
	# Chispas sueltas.
	for i in tongues.size():
		var up: float = fposmod(p["phase"] + _hash(i, salt + 3), 1.0)
		if p["fire"] > 0.5 and _hash(i, salt + 5) > 0.45:
			var q := Vector2i(tongues[i][0] + Vector2(10.0 * up + 4.0 * sin(up * 9.0 + i), -tongues[i][1] - 16.0 * up))
			if _inside(q):
				_img.set_pixelv(q, FIRE[4 - int(up * 4.0)])


# ---------------------------------------------------------------- formas (SDF)
# Conos redondeados [a, b, ra, rb] fundidos; tuft = mechones en el borde.
func _cones(list: Array, blend: float, tuft: float) -> Dictionary:
	var box := Rect2(list[0][0], Vector2.ZERO)
	for c in list:
		box = box.merge(Rect2(c[0], Vector2.ZERO).grow(c[2])).merge(Rect2(c[1], Vector2.ZERO).grow(c[3]))
	var r := Rect2i(box.grow(4.0))
	var sd := PackedFloat32Array()
	sd.resize(r.size.x * r.size.y)
	for y in r.size.y:
		for x in r.size.x:
			var q := Vector2(r.position + Vector2i(x, y))
			var d := 1e6
			for c in list:
				var ab: Vector2 = c[1] - c[0]
				var t := clampf((q - c[0]).dot(ab) / maxf(ab.length_squared(), 0.001), 0.0, 1.0)
				var e: float = q.distance_to(c[0] + ab * t) - lerpf(c[2], c[3], t)
				if blend > 0.0:
					var h := maxf(blend - absf(d - e), 0.0) / blend
					d = minf(d, e) - h * h * blend * 0.25
				else:
					d = minf(d, e)
			if tuft > 0.0:
				d += tuft * (_fur(q) - 0.45) * 2.0
			sd[y * r.size.x + x] = d
	return {"rect": r, "sd": sd}


func _poly(pts: PackedVector2Array) -> Dictionary:
	var box := Rect2(pts[0], Vector2.ZERO)
	for q in pts:
		box = box.expand(q)
	var r := Rect2i(box.grow(3.0))
	var sd := PackedFloat32Array()
	sd.resize(r.size.x * r.size.y)
	for y in r.size.y:
		for x in r.size.x:
			var q := Vector2(r.position + Vector2i(x, y))
			var d := 1e6
			for i in pts.size():
				d = minf(d, q.distance_to(Geometry2D.get_closest_point_to_segment(q, pts[i], pts[(i + 1) % pts.size()])))
			sd[y * r.size.x + x] = -d if Geometry2D.is_point_in_polygon(q, pts) else d
	return {"rect": r, "sd": sd}


# Contorno curvo que pasa por los puntos.
func _smooth(t: Transform2D, pts: Array) -> PackedVector2Array:
	var out := PackedVector2Array()
	var n := pts.size()
	for i in n:
		for k in 3:
			var a: Vector2 = pts[i]
			out.append(t * a.cubic_interpolate(pts[(i + 1) % n], pts[(i - 1 + n) % n], pts[(i + 2) % n], k / 3.0))
	return out


# ------------------------------------------------------------------- pintado
# Volumen a partir de la distancia al borde, luz arriba a la izquierda.
func _paint(f: Dictionary, ramp: Array[Color], bevel: float, grain: float) -> void:
	var r: Rect2i = f["rect"]
	var w := r.size.x
	var sd: PackedFloat32Array = f["sd"]
	var hgt := PackedFloat32Array()
	hgt.resize(sd.size())
	for i in sd.size():
		var k := 1.0 - clampf(-sd[i] / bevel, 0.0, 1.0)
		hgt[i] = bevel * sqrt(1.0 - k * k)
	var light := LIGHT.normalized()
	for y in range(1, r.size.y - 1):
		for x in range(1, w - 1):
			var i := y * w + x
			var q := r.position + Vector2i(x, y)
			if sd[i] > 0.0 or not _inside(q):
				continue
			var nx := hgt[i - 1] - hgt[i + 1]
			var ny := hgt[i - w] - hgt[i + w]
			var s := Vector3(nx, ny, 2.0).normalized().dot(light) * 0.62 + 0.3
			if grain > 0.0:
				s += grain * 2.0 * (_fur(Vector2(q)) - 0.5)
			if f.has("rings") and posmod(q.y + int(q.x * 0.4), 5) == 0:
				s -= 0.2
			var c := ramp[clampi(int(s * ramp.size()), 0, ramp.size() - 1)]
			# Trazo oscuro entre piezas, solo por el lado en sombra.
			if sd[i] > -1.0 and nx + ny > -0.2 and bevel > 3.5:
				c = OUTLINE
			_put(q, c)


func _dark(f: Dictionary, c: Color) -> void:
	var r: Rect2i = f["rect"]
	for y in r.size.y:
		for x in r.size.x:
			if f["sd"][y * r.size.x + x] <= 0.0 and _inside(r.position + Vector2i(x, y)):
				_put(r.position + Vector2i(x, y), c)


func _put(q: Vector2i, c: Color) -> void:
	_img.set_pixelv(q, c)
	_solid[q.y * CELL.x + q.x] = 1


func _inside(q: Vector2i) -> bool:
	return q.x >= 0 and q.y >= 0 and q.x < CELL.x and q.y < CELL.y


func _outline() -> void:
	var src := _img.duplicate() as Image
	for y in CELL.y:
		for x in CELL.x:
			if src.get_pixel(x, y).a > 0.0:
				continue
			for o in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
				var q: Vector2i = Vector2i(x, y) + o
				if _inside(q) and _solid[q.y * CELL.x + q.x] == 1:
					_img.set_pixel(x, y, OUTLINE)
					break


# Se consume: huecos que crecen con borde de brasa.
func _burn(amount: float) -> void:
	for y in CELL.y:
		for x in CELL.x:
			if _img.get_pixel(x, y).a == 0.0:
				continue
			var n := 0.65 * _noise(x * 0.13, y * 0.13) + 0.35 * _noise(x * 0.4 + 9.0, y * 0.4)
			if n < amount:
				_img.set_pixel(x, y, Color(0, 0, 0, 0))
			elif n < amount + 0.05:
				_img.set_pixel(x, y, FIRE[3])
			elif n < amount + 0.1:
				_img.set_pixel(x, y, FIRE[1])


# --------------------------------------------------------------------- ruido
func _hash(x: int, y: int) -> float:
	var h := (x * 374761393 + y * 668265263) & 0x7fffffff
	h = ((h ^ (h >> 13)) * 1274126177) & 0x7fffffff
	return float((h ^ (h >> 16)) & 0xffff) / 65535.0


func _noise(x: float, y: float) -> float:
	var xi := floori(x)
	var yi := floori(y)
	var fx := smoothstep(0.0, 1.0, x - xi)
	var fy := smoothstep(0.0, 1.0, y - yi)
	return lerpf(lerpf(_hash(xi, yi), _hash(xi + 1, yi), fx), lerpf(_hash(xi, yi + 1), _hash(xi + 1, yi + 1), fx), fy)


# Pelo: ruido estirado hacia atras y abajo.
func _fur(q: Vector2) -> float:
	var u := q.dot(Vector2(0.62, 0.78))
	var v := q.dot(Vector2(-0.78, 0.62))
	return _noise(v * 0.42 + 40.0, u * 0.11 + 40.0)
