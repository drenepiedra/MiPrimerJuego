extends "res://tools/figure_painter.gd"

# Dibuja a la Luna Maldita: una luna agrietada con un ojo que se abre al
# conjurar, raices que cuelgan y trozos de su corteza en orbita.
# Ejecutar: godot --headless --path . --script res://tools/make_luna_boss.gd
# y despues tools/build_sprite_frames.gd (alli se repiten las celdas y columnas).

const OUT := "res://assets/enemies/luna/luna.png"
const COLS := 8
const MOON := Vector2(100, 78)
const R := 40.0

const CRUST: Array[Color] = [Color8(44, 62, 74), Color8(74, 102, 106), Color8(116, 150, 140), Color8(164, 196, 172), Color8(208, 230, 202), Color8(238, 250, 228)]
const PIT: Array[Color] = [Color8(40, 56, 68), Color8(62, 86, 92), Color8(92, 122, 118)]
const ROOT: Array[Color] = [Color8(14, 40, 46), Color8(20, 66, 64), Color8(30, 102, 84), Color8(56, 150, 104)]
const TOXIC: Array[Color] = [Color8(28, 108, 44), Color8(62, 190, 60), Color8(140, 246, 96), Color8(220, 255, 180), Color8(255, 255, 255)]
const DARK := Color8(10, 20, 26)


func _initialize() -> void:
	outline = Color8(8, 14, 20)
	line = Color8(18, 30, 38)
	cell = Vector2i(200, 200)
	_save_sheet(OUT, _poses(), COLS, _draw_luna)


# 0-7 reposo, 8-15 flota de lado, 16-23 conjuro (bucle), 24 golpe, 25-31 muerte.
func _poses() -> Array:
	var base := {"at": Vector2.ZERO, "tilt": 0.0, "open": 0.35, "look": 0.0, "wind": 0.0, "spread": 0.0, "glow": 0.6, "split": 0.0, "burn": 0.0, "phase": 0.0, "root": 1.0}
	var out := []
	for i in 8:
		var a := TAU * i / 8.0
		out.append(_merge(base, {"at": Vector2(0, 3.0 * sin(a)), "phase": i / 8.0, "open": 0.06 if i == 5 else 0.42, "tilt": 0.03 * sin(a), "glow": 0.6 + 0.2 * sin(a)}))
	for i in 8:
		var a := TAU * i / 8.0
		out.append(_merge(base, {"at": Vector2(2, 3.0 * sin(a)), "phase": i / 8.0, "open": 0.5, "look": 1.0, "tilt": 0.12, "wind": 1.0}))
	for i in 8:
		var a := TAU * i / 8.0
		out.append(_merge(base, {"at": Vector2(0, -4.0 + 1.5 * sin(a * 2.0)), "phase": i / 8.0, "open": 1.0 + 0.06 * sin(a * 2.0), "spread": 1.0, "glow": 1.5 + 0.4 * sin(a * 2.0)}))
	out.append(_merge(base, {"at": Vector2(-6, 0), "tilt": -0.2, "open": 0.05, "wind": -0.9, "split": 0.25, "glow": 1.4, "phase": 0.3}))
	for i in 7:
		var t := i / 6.0
		out.append(_merge(base, {"at": Vector2(0, [0, 2, 8, 16, 22, 26, 28][i]), "tilt": 0.1 * i, "open": [1.1, 1.2, 0.8, 0.0, 0.0, 0.0, 0.0][i], "split": [0.3, 0.6, 1.0, 1.7, 2.2, 2.6, 2.9][i],
			"glow": [2.0, 2.0, 1.6, 0.6, 0.0, 0.0, 0.0][i], "burn": [0.0, 0.0, 0.05, 0.2, 0.36, 0.52, 0.7][i], "phase": t, "root": 1.0 - 0.6 * t, "spread": 0.5}))
	return out


func _draw_luna(p: Dictionary) -> void:
	var m := Transform2D(p["tilt"], MOON + p["at"])
	_roots(m, p, true)
	_shards(m, p, true)
	if p["split"] > 0.9:
		_broken_moon(m, p)
	else:
		_moon(m, p)
	_roots(m, p, false)
	_shards(m, p, false)
	_outline()
	if p["glow"] > 1.0:
		for i in 6:
			var a: float = TAU * (i / 6.0 + p["phase"] * 0.5)
			_spark(m * (Vector2(cos(a), sin(a)) * (R + 13.0)), 2 if i % 2 else 3, TOXIC[3], TOXIC[1])
	if p["burn"] > 0.0:
		_dissolve(p["burn"], TOXIC[3], TOXIC[1])


func _moon(m: Transform2D, p: Dictionary) -> void:
	_paint(_cones([[m * Vector2.ZERO, m * Vector2.ZERO, R, R]], 0.0, 0.0), CRUST, R, 0.12)
	# Crateres: hoyo oscuro con el borde de abajo a la luz.
	for c in [[-22, -16, 7.0], [-9, -30, 4.6], [16, -27, 6.0], [30, -8, 4.4], [-31, 3, 4.6], [-22, 19, 6.4], [27, 17, 5.4], [-4, 31, 4.6], [13, 29, 3.6], [-13, -19, 2.4], [24, -19, 2.2], [-29, -9, 2.2]]:
		var at := Vector2(c[0], c[1])
		_dab(m, at + Vector2(0.8, 1.2), at + Vector2(0.8, 1.2), c[2] + 0.4, CRUST[4])
		_cone(m, at, at, c[2], c[2], PIT)
		_dab(m, at + Vector2(0.6, 1.0), at + Vector2(0.6, 1.0), c[2] * 0.5, PIT[0])
	var glow: float = p["glow"]
	for path in [
		[Vector2(-13, -3), Vector2(-20, -8), Vector2(-26, -4), Vector2(-36, -12)], [Vector2(13, 3), Vector2(20, 6), Vector2(24, 2), Vector2(36, 8)],
		[Vector2(4, -13), Vector2(2, -20), Vector2(7, -26), Vector2(3, -37)], [Vector2(-5, 13), Vector2(-10, 20), Vector2(-6, 26), Vector2(-14, 35)], [Vector2(9, 11), Vector2(17, 18), Vector2(16, 26)],
	]:
		for i in path.size() - 1:
			var thick: float = lerpf(1.9, 1.0, float(i) / path.size()) + 2.2 * p["split"]
			_dab(m, path[i], path[i + 1], thick, DARK)
			if glow > 0.2:
				_dab(m, path[i], path[i + 1], thick * 0.3 + 0.28 * glow, TOXIC[1] if glow < 1.2 else TOXIC[2])
	_eye(m, p)


func _eye(m: Transform2D, p: Dictionary) -> void:
	var open := clampf(p["open"], 0.05, 1.2)
	var hgt := 3.0 + 12.0 * open
	var lids := []
	for i in 12:
		var a := TAU * i / 12.0
		lids.append(Vector2(cos(a) * (17.0 + 2.0 * open), sin(a) * hgt))
	_curve(m, lids.map(func(q: Vector2) -> Vector2: return q * 1.16), PIT, 4.0)
	_curve(m, lids, [DARK, Color8(16, 40, 36), Color8(22, 62, 46)] as Array[Color], 5.0)
	if open < 0.15:
		_dab(m, Vector2(-14, 0), Vector2(14, 0), 0.9, TOXIC[1])
		return
	var r := minf(hgt * 0.86, 11.5)
	var at := Vector2(3.0 * p["look"], 0)
	_cone(m, at, at, r, r, [TOXIC[0], TOXIC[1], TOXIC[2], TOXIC[3]] as Array[Color])
	_dab(m, at + Vector2(0, -r * 0.62), at + Vector2(0, r * 0.62), 1.7 + 0.9 * open, DARK)
	_dab(m, at + Vector2(-r * 0.4, -r * 0.4), at + Vector2(-r * 0.4, -r * 0.4), 1.3, TOXIC[4])
	if p["glow"] > 1.0:
		_dab(m, at + Vector2(0, -r * 0.4), at + Vector2(0, r * 0.4), 0.7, TOXIC[3])


# Al morir se parte en pedazos que se separan del nucleo.
func _broken_moon(m: Transform2D, p: Dictionary) -> void:
	if p["glow"] > 0.1:
		_orb(m * Vector2.ZERO, 22.0 * minf(1.0, p["glow"]), TOXIC, p["phase"])
	var gap: float = 6.0 * p["split"]
	for i in 6:
		var a0 := TAU * i / 6.0 + 0.2
		var a1 := TAU * (i + 1) / 6.0 + 0.2
		var mid := (a0 + a1) * 0.5
		var off := Vector2.from_angle(mid) * gap + Vector2(0, gap * 0.5)
		var pts := [off + Vector2.from_angle(mid + 0.4) * R * 0.2]
		for k in 5:
			pts.append(off + Vector2.from_angle(lerpf(a0, a1, k / 4.0)) * R)
		pts.append(off + Vector2.from_angle(mid - 0.5) * R * 0.36)
		_shape(m * Transform2D(0.1 * p["split"] * (1 if i % 2 else -1), Vector2.ZERO), pts, CRUST, 11.0, 0.14)
		var c := off + Vector2.from_angle(mid) * R * 0.72
		_cone(m, c, c, 4.0, 4.0, PIT)


func _roots(m: Transform2D, p: Dictionary, back: bool) -> void:
	var a: float = TAU * p["phase"]
	var count := 6 if back else 5
	for i in count:
		var t := i / float(count - 1)
		var x := lerpf(-27, 27, t)
		var from := Vector2(x, sqrt(R * R - x * x) - 5.0)
		var long: float = ([30, 44, 38, 48, 40, 28] if back else [36, 52, 60, 50, 34])[i] * p["root"]
		var out := lerpf(-1.0, 1.0, t)
		var prev := from
		var parts := 5
		for k in parts:
			var u := (k + 1.0) / parts
			var sway := sin(a - u * 2.6 + i * 1.3) * 5.0 * u - 22.0 * u * u * float(p["wind"])
			var q := from + Vector2(out * (6.0 + 26.0 * p["spread"]) * u + sway, long * u * (1.0 - 0.25 * p["spread"]))
			_cone(m, prev, q, lerpf(4.0, 0.9, k / float(parts)), lerpf(4.0, 0.9, u), ROOT, 0.15)
			if k in [1, 3] and not back:
				_cone(m, q, q + Vector2(4.0 * (1 if (i + k) % 2 else -1), 4.0), 1.3, 0.4, ROOT)
			prev = q
		if p["glow"] > 0.1:
			_dab(m, prev, prev, 1.4, TOXIC[2])
			_dab(m, prev, prev, 0.5, TOXIC[3])


func _shards(m: Transform2D, p: Dictionary, back: bool) -> void:
	if p["split"] > 0.9:
		return
	for i in 5:
		var a: float = TAU * (i / 5.0 + p["phase"] / 5.0)
		if (sin(a) < 0.0) != back:
			continue
		var at := Vector2(cos(a) * (R + 18.0 + 6.0 * p["spread"]), sin(a) * 17.0 + 13.0)
		var s := 3.4 + 1.4 * sin(a) + i % 2
		_shape(m, [at + Vector2(-s, 0), at + Vector2(-s * 0.3, -s), at + Vector2(s, -s * 0.4), at + Vector2(s * 0.6, s * 0.9), at + Vector2(-s * 0.5, s * 0.8)], CRUST, 3.0)
