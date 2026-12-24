extends "res://tools/boss_painter.gd"

# Dibuja la hoja del Espectro Arcano: manto rasgado que se deshace en humo,
# capucha vacia con ojos encendidos, corona de cristales flotantes y manos de
# hueso que sostienen un orbe arcano. Mira a la derecha.
# Ejecutar: godot --headless --path . --script res://tools/make_specter_boss.gd
# y despues tools/build_sprite_frames.gd (alli se repiten la celda y las columnas).

const OUT := "res://assets/enemies/espectro/espectro.png"
const COLS := 6
const CENTER := Vector2(110, 114)

const CLOAK: Array[Color] = [
	Color8(26, 14, 52), Color8(40, 22, 78), Color8(60, 34, 110),
	Color8(84, 50, 146), Color8(122, 82, 190), Color8(178, 142, 232),
]
const CLOAK_IN: Array[Color] = [
	Color8(20, 11, 42), Color8(28, 16, 56), Color8(40, 24, 78), Color8(56, 34, 104),
]
const BONE: Array[Color] = [
	Color8(84, 66, 122), Color8(134, 116, 164), Color8(184, 170, 204),
	Color8(224, 214, 234), Color8(250, 246, 255),
]
const TRIM: Array[Color] = [
	Color8(70, 62, 110), Color8(116, 110, 160), Color8(168, 166, 206), Color8(220, 220, 244),
]
const ARCANE: Array[Color] = [
	Color8(92, 28, 188), Color8(140, 56, 238), Color8(186, 110, 255),
	Color8(226, 178, 255), Color8(255, 246, 255),
]


func _initialize() -> void:
	cell = Vector2i(220, 224)
	outline = Color8(14, 7, 32)
	line = Color8(24, 13, 50)
	_save_sheet(OUT, _poses(), COLS, _draw_pose)


# ---------------------------------------------------------------------- poses
func _pose(over := {}) -> Dictionary:
	var p := {
		"body": Vector2.ZERO, "lean": 0.05, "head": Vector2.ZERO, "tilt": 0.0,
		"front": Vector2(33, -3), "back": Vector2(-33, 1), "claw": 0.4,
		"orb": 7.0, "orb_at": Vector2(9, -9), "phase": 0.0, "wind": 0.0,
		"crown": 0.0, "eyes": 1.0, "squash": 1.0, "burn": 0.0,
	}
	p.merge(over, true)
	return p


func _poses() -> Array:
	var out := []
	# 0-5 flota en el sitio.
	for i in 6:
		var a := TAU * i / 6.0
		out.append(_pose({
			"body": Vector2(0, 3.0 * sin(a)), "head": Vector2(0, sin(a - 0.9)), "phase": i / 6.0,
			"front": Vector2(33, -3 + 1.6 * sin(a - 0.6)), "back": Vector2(-33, 1 + 1.6 * sin(a - 1.2)), "orb": 7.0 + sin(a),
		}))
	# 6-11 se desliza: el manto queda atras.
	for i in 6:
		var a := TAU * i / 6.0
		out.append(_pose({
			"body": Vector2(2, 2.5 * sin(a)), "lean": 0.17, "head": Vector2(2, 1), "phase": i / 6.0, "wind": 1.0 + 0.12 * sin(a),
			"front": Vector2(35, 0), "back": Vector2(-36, -4 + 1.5 * sin(a)), "orb": 7.0 + sin(a),
		}))
	# 12-16 portal: abre los brazos, se enciende y se estira hacia dentro.
	for i in 5:
		var t := i / 4.0
		out.append(_pose({
			"body": Vector2(0, -2.0 - 6.0 * t), "lean": lerpf(0.05, 0.0, t), "tilt": -0.12 * t, "phase": i / 6.0,
			"front": Vector2(33, -3).lerp(Vector2(34, -45), minf(1.0, t * 1.8)), "back": Vector2(-33, 1).lerp(Vector2(-34, -45), minf(1.0, t * 1.8)),
			"claw": 0.9, "orb": lerpf(7.0, 13.0, minf(1.0, t * 1.5)), "orb_at": Vector2(9, -9).lerp(Vector2(-34, -28), minf(1.0, t * 1.8)),
			"crown": 0.8 * t, "eyes": 1.0 + 0.5 * t, "squash": [1.0, 1.0, 0.94, 0.7, 0.38][i], "burn": [0.0, 0.0, 0.0, 0.14, 0.3][i],
		}))
	# 17-22 disparo: recoge el orbe, lo carga y lo suelta en el fotograma 20.
	out.append(_pose({"lean": -0.04, "front": Vector2(24, -8), "back": Vector2(-13, -8), "orb": 9.0, "orb_at": Vector2(6, -8), "phase": 0.0, "crown": 0.2}))
	out.append(_pose({"body": Vector2(-4, 0), "lean": -0.12, "head": Vector2(-1, 0), "front": Vector2(17, -12), "back": Vector2(-12, -10), "orb": 11.0, "orb_at": Vector2(9, -5), "phase": 0.17, "wind": -0.3, "crown": 0.45, "eyes": 1.25}))
	out.append(_pose({"body": Vector2(-5, -1), "lean": -0.16, "head": Vector2(-2, 0), "front": Vector2(15, -14), "back": Vector2(-14, -12), "orb": 14.0, "orb_at": Vector2(10, -4), "phase": 0.33, "wind": -0.4, "crown": 0.7, "eyes": 1.45}))
	out.append(_pose({"body": Vector2(5, 0), "lean": 0.24, "head": Vector2(3, 1), "front": Vector2(44, -19), "back": Vector2(-29, -12), "claw": 1.0, "orb": 15.0, "orb_at": Vector2(13, 0), "phase": 0.5, "wind": 1.1, "crown": 0.9, "eyes": 1.5}))
	out.append(_pose({"body": Vector2(4, 0), "lean": 0.2, "head": Vector2(3, 1), "front": Vector2(43, -16), "back": Vector2(-28, -8), "claw": 1.0, "orb": 7.0, "orb_at": Vector2(13, 0), "phase": 0.67, "wind": 0.8, "crown": 0.5, "eyes": 1.2}))
	out.append(_pose({"body": Vector2(2, 0), "lean": 0.12, "head": Vector2(1, 0), "front": Vector2(38, -9), "back": Vector2(-26, 0), "claw": 0.6, "orb": 5.0, "phase": 0.83, "wind": 0.4, "crown": 0.2}))
	# 23 golpe recibido.
	out.append(_pose({"body": Vector2(-6, 0), "lean": -0.24, "head": Vector2(-3, 0), "tilt": -0.25, "front": Vector2(33, -26), "back": Vector2(-31, -20), "claw": 1.0, "orb": 4.0, "phase": 0.4, "wind": -0.8, "crown": 1.0, "eyes": 0.7}))
	# 24-29 muerte: se retuerce, se apaga y se deshace; caen los cristales.
	out.append(_pose({"body": Vector2(-4, 0), "lean": -0.22, "tilt": -0.35, "front": Vector2(31, -34), "back": Vector2(-31, -30), "claw": 1.0, "orb": 11.0, "orb_at": Vector2(-20, 14), "phase": 0.1, "crown": 1.2, "eyes": 1.5}))
	for k in 5:
		var t := k / 4.0
		out.append(_pose({
			"body": Vector2(-2, 5 + 20.0 * t), "lean": 0.1, "head": Vector2(2, 2 + 7.0 * t), "tilt": 0.2 + 0.25 * t,
			"front": Vector2(23, 12), "back": Vector2(-19, 15), "orb": [6.0, 3.0, 0.0, 0.0, 0.0][k], "orb_at": Vector2(-12, 12),
			"phase": 0.2 + k / 6.0, "crown": 1.4 + 2.2 * t, "eyes": [0.9, 0.6, 0.0, 0.0, 0.0][k], "burn": [0.08, 0.24, 0.4, 0.55, 0.7][k],
		}))
	return out


# --------------------------------------------------------------------- dibujo
func _draw_pose(p: Dictionary) -> void:
	var sq: float = p["squash"]
	var b := Transform2D(p["lean"], Vector2(sq, 2.0 - sq if sq > 0.8 else 1.2), 0.0, CENTER + p["body"])
	var head := b * Transform2D(p["tilt"], Vector2(3, -36) + p["head"])
	_draw_cloak(b, p, true)
	_draw_arm(b, Vector2(-15, -24), p["back"], -1.0, p["claw"])
	_draw_cloak(b, p, false)
	_draw_mantle(b)
	_draw_head(head, p)
	_draw_arm(b, Vector2(15, -23), p["front"], 1.0, p["claw"])
	_shade_hem(p)
	_draw_crown(head, p)
	_outline()
	_fade_hem(p)
	if p["orb"] > 0.5:
		var at: Vector2 = b * (p["front"] + p["orb_at"])
		_orb(at, p["orb"], ARCANE, p["phase"])
		for i in 3:
			var a: float = TAU * (p["phase"] + i / 3.0)
			_spark(at + Vector2(cos(a), sin(a) * 0.45) * (p["orb"] + 6.0), 1, ARCANE[4], ARCANE[2])
	if p["burn"] > 0.0:
		_dissolve(p["burn"], ARCANE[3], ARCANE[1])
	_draw_wisps(p)


# Manto en tiras; cada una ondea con retraso y acaba en punta.
func _draw_cloak(b: Transform2D, p: Dictionary, inner: bool) -> void:
	var a: float = TAU * p["phase"]
	var n := 6 if inner else 7
	# De los lados al centro para que los pliegues solapen bien.
	for k in n:
		var i := k / 2 if k % 2 == 0 else n - 1 - k / 2
		var t := i / float(n - 1)
		var wave := sin(a - t * 3.0 + (1.4 if inner else 0.0)) * 3.6
		var x0 := lerpf(-14, 14, t)
		var hem := lerpf(-42, 38, t) - 27.0 * float(p["wind"]) + wave
		var long: float = 56.0 + [4, 20, 6, 30, 12, 24, 2][i] + (8.0 if inner else 0.0)
		var knee := Vector2(lerpf(x0, hem, 0.36) + lerpf(-5, 5, t), 20)
		_paint(_cones([
			[b * Vector2(x0, -19), b * knee, 7.0, 8.6],
			[b * knee, b * Vector2(lerpf(knee.x, hem, 0.6) - wave * 0.5, long * 0.68), 8.6, 6.0],
			[b * Vector2(lerpf(knee.x, hem, 0.6) - wave * 0.5, long * 0.68), b * Vector2(hem, long), 6.0, 0.6],
		], 2.0, 0.8), CLOAK_IN if inner else CLOAK, 9.0, 0.1)


# Esclavina con ribete de plata y broche.
func _draw_mantle(b: Transform2D) -> void:
	for i in [0, 4, 1, 3, 2]:
		var x: float = lerpf(-19, 19, i / 4.0)
		_paint(_cones([[b * Vector2(x * 0.5, -28), b * Vector2(x, -15), 8.0, 7.0], [b * Vector2(x, -15), b * Vector2(x * 1.16, -3 + 3 * (i % 2)), 7.0, 0.8]], 0.0, 0.0), CLOAK, 8.0, 0.06)
	for i in 4:
		var u := Vector2(lerpf(-16, 17, i / 4.0), -23 + 6.0 * sin(PI * i / 4.0))
		var v := Vector2(lerpf(-16, 17, (i + 1) / 4.0), -23 + 6.0 * sin(PI * (i + 1) / 4.0))
		_paint(_cones([[b * u, b * v, 1.9, 1.9]], 0.0, 0.0), TRIM, 2.0, 0.0)
	_paint(_cones([[b * Vector2(1, -18), b * Vector2(1, -12), 4.4, 1.4]], 0.0, 0.0), TRIM, 3.6, 0.0)
	_dark(_cones([[b * Vector2(1, -18), b * Vector2(1, -16), 2.0, 1.4]], 0.0, 0.0), ARCANE[2])


# Capucha: punta caida hacia atras, hueco negro y ojos.
func _draw_head(h: Transform2D, p: Dictionary) -> void:
	_paint(_poly(_smooth(h, [
		Vector2(16, -13), Vector2(10, -25), Vector2(-2, -31), Vector2(-15, -32), Vector2(-24, -26),
		Vector2(-17, -20), Vector2(-17, -7), Vector2(-15, 7), Vector2(-4, 13), Vector2(9, 11), Vector2(16, 0),
	])), CLOAK, 12.0, 0.08)
	var hole := [Vector2(14, -12), Vector2(6, -20), Vector2(-5, -15), Vector2(-8, -3), Vector2(-3, 7), Vector2(6, 9), Vector2(14, 0)]
	_paint(_poly(_smooth(h, hole.map(func(v: Vector2) -> Vector2: return (v - Vector2(4, -5)) * 1.17 + Vector2(4, -5)))), TRIM, 3.0, 0.0)
	_dark(_poly(_smooth(h, hole)), Color8(9, 4, 22))
	var e: float = p["eyes"]
	if e <= 0.0:
		return
	# Resplandor tenue dentro del hueco y ojos rasgados.
	_dark(_cones([[h * Vector2(1, 2), h * Vector2(9, 2), 2.6 * e, 2.2 * e]], 0.0, 0.0), Color8(38, 14, 82))
	for eye in [[Vector2(-3, -9), Vector2(2, -5)], [Vector2(12, -9), Vector2(8, -5)]]:
		_dark(_cones([[h * eye[0], h * eye[1], 1.4 * e, 2.4 * e]], 0.0, 0.0), ARCANE[1])
		_dark(_cones([[h * eye[0], h * eye[1], 0.6 * e, 1.5 * e]], 0.0, 0.0), ARCANE[4])


# Cristales que levitan sobre la capucha; crown los separa.
func _draw_crown(h: Transform2D, p: Dictionary) -> void:
	var spread: float = p["crown"]
	for i in 5:
		var t := i / 4.0 - 0.5
		var ang := -PI * 0.5 - 0.12 + t * (1.9 + 0.5 * spread)
		var bob := 1.6 * sin(TAU * p["phase"] + i * 1.3)
		var c := Vector2(-2, -8) + Vector2.from_angle(ang) * (34.0 + 7.0 * spread + bob)
		if spread > 1.3:  # al morir caen girando
			c.y += 13.0 * (spread - 1.3) * (1.0 + 0.4 * _hash(i, 5))
			ang += (spread - 1.3) * (1.0 if i % 2 == 0 else -1.4)
		var dir := Vector2.from_angle(ang)
		var size: float = [6.5, 8.5, 12.0, 8.5, 6.5][i]
		var side := dir.orthogonal() * size * 0.36
		var top := h * (c + dir * size)
		var low := h * (c - dir * size * 0.75)
		_dark(_poly(PackedVector2Array([top, h * (c + side), low, h * (c - side)])), ARCANE[1])
		_dark(_poly(PackedVector2Array([top, h * (c + side * 0.1), low, h * (c + side)])), ARCANE[3])
		_dark(_cones([[top, h * c, 0.4, 0.7]], 0.0, 0.0), ARCANE[4])


# Manga ancha y mano de hueso de dedos largos.
func _draw_arm(b: Transform2D, from: Vector2, to: Vector2, side: float, claw: float) -> void:
	var sh := b * from
	var hand := b * to
	var elbow := _joint(sh, hand, 20.0, 20.0, -side)
	var dir := (hand - elbow).normalized()
	# Dedos.
	for i in 4:
		var a := (i - 1.5) * 0.42 * (0.5 + claw)
		var d1 := dir.rotated(a)
		var d2 := dir.rotated(a + side * (0.75 - 0.6 * claw))
		var k := hand + d1 * 7.5
		_paint(_cones([[hand, k, 1.9, 1.5], [k, k + d2 * 8.0, 1.5, 0.4]], 0.0, 0.0), BONE, 2.0, 0.0)
	_paint(_cones([[hand - dir * 6, hand, 2.2, 3.2]], 0.0, 0.0), BONE, 3.0, 0.0)
	# Manga: se abre hacia la muneca y cuelga.
	var cuff := hand - dir * 7.0
	_paint(_cones([[cuff, cuff + Vector2(-side * 4, 15), 6.0, 0.6]], 0.0, 0.0), CLOAK_IN, 5.0, 0.0)
	_paint(_cones([[sh, elbow, 7.5, 7.0], [elbow, cuff, 7.0, 7.4], [elbow.lerp(cuff, 0.6), cuff + Vector2(-side * 9, 13), 6.0, 0.8]], 2.0, 0.6), CLOAK, 7.5, 0.08)


# El manto se oscurece hacia abajo, un tono por tramo y con tramado.
func _shade_hem(p: Dictionary) -> void:
	var top: float = CENTER.y + p["body"].y + 8.0
	for y in range(int(top), cell.y):
		for x in cell.x:
			var k := CLOAK.find(_img.get_pixel(x, y))
			if k > 0:
				var drop := (y - top) / 26.0 + (0.25 if (x + y) % 2 == 0 else -0.25)
				_img.set_pixel(x, y, CLOAK[maxi(0, k - clampi(int(drop), 0, 2))])


# El bajo se pierde en humo: huecos verticales con canto encendido.
func _fade_hem(p: Dictionary) -> void:
	var top: float = CENTER.y + p["body"].y + 44.0
	for y in range(int(top), cell.y):
		for x in cell.x:
			if _img.get_pixel(x, y).a == 0.0:
				continue
			var k := (y - top) / 46.0
			var n := _noise(x * 0.24, y * 0.07 + p["phase"] * 6.0)
			if n < k * 0.62:
				_img.set_pixel(x, y, Color(0, 0, 0, 0))
				_solid[y * cell.x + x] = 0
			elif n < k * 0.62 + 0.08:
				_img.set_pixel(x, y, ARCANE[1] if k < 0.6 else ARCANE[0])


# Motas arcanas que suben desde el bajo.
func _draw_wisps(p: Dictionary) -> void:
	for i in 9:
		var u := fposmod(p["phase"] + _hash(i, 1), 1.0)
		var at := CENTER + Vector2(lerpf(-40, 40, _hash(i, 2)) - 18.0 * float(p["wind"]) + 4.0 * sin(u * 6.0 + i), 74.0 - 62.0 * u)
		var q := Vector2i(at)
		if _inside(q) and _img.get_pixelv(q).a == 0.0:
			if u < 0.45:
				_spark(at, 1, ARCANE[2], ARCANE[1])
			else:
				_img.set_pixelv(q, ARCANE[2] if u < 0.75 else ARCANE[0])
