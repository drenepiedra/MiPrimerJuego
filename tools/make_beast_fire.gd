extends SceneTree

# Genera el fuego en pixel art animado de la Bestia Voraz:
#  - assets/projectiles/fireball.png        bola con cola (bucle, mira a la derecha)
#  - assets/projectiles/fireball_burst.png  estallido al chocar o apagarse
#  - assets/environment/fire_eruption.png   llamarada que sale de la grieta
#  - assets/environment/lava_crack.png      grieta de lava que se va abriendo
# Los tamaños de celda se repiten en projectile.gd y hazard.gd.
# Ejecutar: godot --headless --path . --script res://tools/make_beast_fire.gd

const BALL_CELL := Vector2i(48, 28)
const BALL_FRAMES := 8
const BALL_HEAD := Vector2(35.0, 14.0)  # centro de la cabeza dentro de la celda
const BURST_CELL := 40
const BURST_FRAMES := 7
const FLAME_CELL := Vector2i(112, 112)
const FLAME_COLS := 7
const FLAME_FRAMES := 14
const FLAME_GROUND := 88.0  # altura del suelo dentro de la celda
const CRACK_CELL := Vector2i(104, 62)
const CRACK_FRAMES := 8
const CRACK_RADIUS := 49.0
const CRACK_SQUASH := 0.58

const EMBER := Color8(92, 18, 26)
const SMOKE := Color8(58, 36, 46)
# De más frío (borde) a más caliente (corazón).
const FIRE: Array[Color] = [
	Color8(140, 26, 24), Color8(206, 48, 20), Color8(240, 94, 22),
	Color8(253, 150, 34), Color8(255, 206, 74), Color8(255, 242, 170),
	Color8(255, 254, 236),
]

var _rng := RandomNumberGenerator.new()


func _initialize() -> void:
	_make_fireball()
	_make_burst()
	_make_eruption()
	_make_crack()
	quit()


# ------------------------------------------------------------------ utilidades
func _hash(x: int, y: int) -> float:
	var h := (x * 374761393 + y * 668265263) & 0x7fffffff
	h = ((h ^ (h >> 13)) * 1274126177) & 0x7fffffff
	return float((h ^ (h >> 16)) & 0xffff) / 65535.0


# Ruido suave 0..1; con period_x > 0 se repite en horizontal.
func _noise(x: float, y: float, period_x := 0) -> float:
	var xi := floori(x)
	var yi := floori(y)
	var fx := smoothstep(0.0, 1.0, x - xi)
	var fy := smoothstep(0.0, 1.0, y - yi)
	var x0 := posmod(xi, period_x) if period_x > 0 else xi
	var x1 := posmod(xi + 1, period_x) if period_x > 0 else xi + 1
	return lerpf(
		lerpf(_hash(x0, yi), _hash(x1, yi), fx),
		lerpf(_hash(x0, yi + 1), _hash(x1, yi + 1), fx), fy)


func _heat(v: float) -> Color:
	return FIRE[clampi(int(v * FIRE.size()), 0, FIRE.size() - 1)]


func _put(img: Image, cell: Rect2i, p: Vector2i, c: Color) -> void:
	if Rect2i(Vector2i.ZERO, cell.size).has_point(p):
		img.set_pixelv(cell.position + p, c)


func _save(img: Image, path: String) -> void:
	img.save_png(path)
	print("OK ", path, " ", img.get_size())


# ---------------------------------------------------------------- bola de fuego
func _make_fireball() -> void:
	var img := Image.create(BALL_CELL.x * BALL_FRAMES, BALL_CELL.y, false, Image.FORMAT_RGBA8)
	var radius := 8.0
	var tail := 32.0
	for f in BALL_FRAMES:
		var cell := Rect2i(Vector2i(f * BALL_CELL.x, 0), BALL_CELL)
		var turn := float(f) / BALL_FRAMES
		for y in BALL_CELL.y:
			for x in BALL_CELL.x:
				var s := BALL_HEAD.x - (x + 0.5)  # distancia hacia la cola
				var back := clampf(s / tail, 0.0, 1.0)
				# El ruido corre hacia la cola y cierra el bucle justo en 8 frames.
				var n := _noise(s / 4.0 - turn * 8.0, (y + 0.5) / 3.6 + 20.0, 8)
				var half := 0.0
				if s <= 0.0:
					half = sqrt(maxf(0.0, radius * radius - s * s))
				else:
					half = radius * pow(1.0 - back, 0.6) * (1.0 + (n - 0.5) * 1.7 * minf(back * 2.6, 1.0))
				var center := BALL_HEAD.y + sin(s * 0.27 - turn * TAU) * 2.6 * back
				if half < 0.7:
					continue
				var edge := 1.0 - absf(y + 0.5 - center) / half
				if edge <= 0.0:
					continue
				var core := 1.0 - Vector2(s + 1.0, y + 0.5 - BALL_HEAD.y).length() / (radius * 1.12)
				var v := maxf(edge * (0.92 - back * 0.85) + (n - 0.5) * 0.3, core * 1.35 + (n - 0.5) * 0.18)
				_put(img, cell, Vector2i(x, y), _heat(v))
		# Pavesas que se sueltan de la cola.
		for i in 4:
			var life := fposmod(turn + i * 0.27, 1.0)
			var p := Vector2(BALL_HEAD.x - 13.0 - life * 20.0, BALL_HEAD.y + (float(i % 2) * 2.0 - 1.0) * (4.0 + life * 3.0 + i * 0.6))
			_put(img, cell, Vector2i(p), FIRE[4 - int(life * 4.0)])
			if life < 0.4:
				_put(img, cell, Vector2i(p) + Vector2i(1, 0), FIRE[3])
	_save(img, "res://assets/projectiles/fireball.png")


# ------------------------------------------------------------------- estallido
func _make_burst() -> void:
	var img := Image.create(BURST_CELL * BURST_FRAMES, BURST_CELL, false, Image.FORMAT_RGBA8)
	var mid := Vector2.ONE * BURST_CELL * 0.5
	_rng.seed = 5
	var sparks: Array[Vector2] = []
	for i in 11:
		sparks.append(Vector2.RIGHT.rotated(TAU * i / 11.0 + _rng.randf_range(-0.2, 0.2)) * _rng.randf_range(13.0, 19.0))
	for f in BURST_FRAMES:
		var cell := Rect2i(f * BURST_CELL, 0, BURST_CELL, BURST_CELL)
		var t := float(f) / (BURST_FRAMES - 1)
		var outer := lerpf(8.0, 15.0, ease(t, 0.35))
		var hollow := lerpf(-6.0, 13.0, t * t)  # el centro se vacía
		for y in BURST_CELL:
			for x in BURST_CELL:
				var d := Vector2(x + 0.5, y + 0.5) - mid
				var n := _noise(x * 0.24 + 7.0, y * 0.24 + f * 0.35)
				var r := d.length() + (n - 0.5) * 9.0
				if r > outer or r < hollow:
					continue
				var v := (1.0 - r / outer) * 1.1 + 0.42 - t * 0.62
				if t > 0.6 and v < 0.12:
					_put(img, cell, Vector2i(x, y), SMOKE)
				else:
					_put(img, cell, Vector2i(x, y), _heat(v))
		if f > 0 and f < BURST_FRAMES - 1:
			for s in sparks:
				var p := Vector2i(mid + s * ease(t, 0.5))
				_put(img, cell, p, FIRE[5 - int(t * 4.0)])
				if t < 0.5:
					_put(img, cell, p + Vector2i(1, 0), FIRE[3])
	_save(img, "res://assets/projectiles/fireball_burst.png")


# ------------------------------------------------------------------- llamarada
func _make_eruption() -> void:
	var rows := ceili(float(FLAME_FRAMES) / FLAME_COLS)
	var img := Image.create(FLAME_CELL.x * FLAME_COLS, FLAME_CELL.y * rows, false, Image.FORMAT_RGBA8)
	_rng.seed = 41
	# x, y (respecto al suelo), alto, medio ancho y retraso; de atrás adelante.
	var tongues := [
		[-20.0, -10.0, 46.0, 9.0, 0.05], [17.0, -11.0, 52.0, 10.0, 0.02],
		[-2.0, -7.0, 80.0, 14.0, 0.0], [-33.0, -1.0, 34.0, 8.0, 0.09],
		[33.0, 0.0, 38.0, 8.5, 0.07], [-15.0, 5.0, 55.0, 11.0, 0.03],
		[16.0, 7.0, 47.0, 10.5, 0.05], [0.0, 12.0, 34.0, 9.5, 0.08],
	]
	var sparks := []
	for i in 22:
		sparks.append([_rng.randf_range(-38.0, 38.0), _rng.randf_range(-10.0, 10.0), _rng.randf_range(45.0, 95.0), _rng.randf_range(0.0, 0.3), _rng.randf_range(0.0, TAU)])
	for f in FLAME_FRAMES:
		var cell := Rect2i(Vector2i(f % FLAME_COLS, f / FLAME_COLS) * FLAME_CELL, FLAME_CELL)
		var t := (f + 1.0) / FLAME_FRAMES
		for i in tongues.size():
			_draw_tongue(img, cell, tongues[i], t, i)
		for s in sparks:
			var life: float = (t - s[3]) / 0.7
			if life <= 0.0 or life >= 1.0:
				continue
			var p := Vector2(
				FLAME_CELL.x * 0.5 + s[0] * (1.0 + life * 0.25) + sin(life * 7.0 + s[4]) * 2.5,
				FLAME_GROUND + s[1] - s[2] * ease(life, 0.6))
			var c := FIRE[5 - int(life * 5.0)]
			_put(img, cell, Vector2i(p), c)
			if life < 0.55:
				_put(img, cell, Vector2i(p) + Vector2i(0, 1), c)
	_save(img, "res://assets/environment/fire_eruption.png")


func _draw_tongue(img: Image, cell: Rect2i, tongue: Array, t: float, index: int) -> void:
	var local := t - float(tongue[4])
	if local <= 0.0:
		return
	var rise := ease(clampf(local / 0.24, 0.0, 1.0), 0.45)
	var dying := clampf((t - 0.5) / 0.5, 0.0, 1.0)
	var height: float = tongue[2] * rise * (1.0 + dying * 0.12)
	var half: float = tongue[3] * (1.45 - 0.25 * rise)
	var base := Vector2(FLAME_CELL.x * 0.5 + tongue[0], FLAME_GROUND + tongue[1])
	for y in range(maxi(0, int(base.y - height * 1.1)), mini(FLAME_CELL.y, int(base.y + 5.0))):
		var up := (base.y - (y + 0.5)) / height  # 0 en la base, 1 en la punta
		var climb := clampf(up, 0.0, 1.0)
		var sway := sin(climb * 5.2 - t * 15.0 + index * 1.9) * (1.0 + half * 0.55) * climb
		var profile := pow(1.0 - climb, 0.62) * (0.8 + 0.35 * sin(climb * PI))
		if up < 0.0:
			profile *= sqrt(maxf(0.0, 1.0 - pow((y + 0.5 - base.y) / 4.0, 2.0)))
		for x in range(maxi(0, int(base.x - half * 2.4)), mini(FLAME_CELL.x, int(base.x + half * 2.4))):
			# El ruido sube con el fuego y muerde los bordes.
			var n := _noise(x * 0.17 + index * 13.0, y * 0.11 + t * 13.0)
			var fine := _noise(x * 0.34 + index * 5.0, y * 0.22 + t * 21.0)
			var lick := (n * 0.65 + fine * 0.35 - 0.5) * (0.9 + climb * 1.6)
			var width := half * profile * (1.0 + lick * 0.9)
			if width < 0.6:
				continue
			var edge := 1.0 - absf(x + 0.5 - base.x - sway) / width
			# Al morir se deshace en jirones, empezando por la base.
			edge -= dying * (0.5 + (1.0 - climb) * 0.5) * (fine * 1.5 + n * 0.8 - 0.25)
			if edge <= 0.0:
				continue
			var v := edge * (1.0 - climb * 0.45) + lick * 0.4 - dying * 0.3
			var c := _heat(v)
			if edge < 0.1 and climb > 0.22:
				c = SMOKE if dying > 0.45 else EMBER
			_put(img, cell, Vector2i(x, y), c)


# -------------------------------------------------------------- grieta de lava
func _make_crack() -> void:
	var img := Image.create(CRACK_CELL.x * CRACK_FRAMES, CRACK_CELL.y, false, Image.FORMAT_RGBA8)
	_rng.seed = 77
	# Tramos [desde, hasta, distancia recorrida al empezar y al acabar, grosor].
	var segments := []
	for i in 7:
		var ang := TAU * i / 7.0 + _rng.randf_range(-0.22, 0.22)
		var p := Vector2.ZERO
		var steps := 5
		for s in steps:
			var reach := (s + 1.0) / steps
			var q := Vector2.RIGHT.rotated(ang + _rng.randf_range(-0.3, 0.3)) * CRACK_RADIUS * 0.93 * reach
			segments.append([p, q, float(s) / steps, reach, 2.5 - reach * 1.5])
			if s == 1 or s == 3:
				var side := q + (q - p).rotated(_rng.randf_range(0.7, 1.1) * (1.0 if i % 2 == 0 else -1.0)) * 1.1
				segments.append([q, side, reach, minf(reach + 0.2, 1.0), 1.0])
			p = q
	for f in CRACK_FRAMES:
		var cell := Rect2i(Vector2i(f * CRACK_CELL.x, 0), CRACK_CELL)
		var grow := (f + 1.0) / CRACK_FRAMES
		for y in CRACK_CELL.y:
			for x in CRACK_CELL.x:
				var p := (Vector2(x + 0.5, y + 0.5) - Vector2(CRACK_CELL) * 0.5) / Vector2(1.0, CRACK_SQUASH)
				var c := _crack_pixel(p, grow, segments)
				if c.a > 0.0:
					_put(img, cell, Vector2i(x, y), c)
	_save(img, "res://assets/environment/lava_crack.png")


func _crack_pixel(p: Vector2, grow: float, segments: Array) -> Color:
	var r := p.length()
	var n := _noise(p.x * 0.16 + 31.0, p.y * 0.16 + 17.0)
	if r > CRACK_RADIUS + 1.0:
		return Color.TRANSPARENT
	var best := INF
	var along := 0.0
	for s in segments:
		if s[2] >= grow:
			continue
		var tip: Vector2 = s[0].lerp(s[1], clampf((grow - s[2]) / (s[3] - s[2]), 0.0, 1.0))
		var d: float = p.distance_to(Geometry2D.get_closest_point_to_segment(p, s[0], tip)) - s[4] * (0.5 + 0.5 * grow)
		if d < best:
			best = d
			along = s[2]
	# Lava dentro de la grieta y roca quemada en el borde.
	if best <= 0.0:
		return _heat(0.5 + 0.35 * grow - along * 0.42 + (n - 0.5) * 0.2 - best * 0.12)
	if best <= 1.7:
		return Color8(30, 12, 18)
	# Borde de brasas: marca desde el principio hasta dónde llega el daño.
	var rim := CRACK_RADIUS - 1.0 - (n - 0.5) * 2.4
	if absf(r - rim) < 1.5:
		return FIRE[clampi(int(1.0 + n * 3.6 + grow), 0, 4)]
	if r > rim:
		return Color.TRANSPARENT
	# Suelo que se calienta desde el centro.
	var glow := grow * 1.15 - r / CRACK_RADIUS + (n - 0.5) * 0.5
	if best < 4.5 and glow > 0.0:
		return Color(FIRE[1], 0.5)
	return Color(FIRE[0], 0.5 if glow > 0.2 else 0.28)
