extends SceneTree

# Genera los ataques que caen al piso (pixel art, se dibujan a 2x):
#  - assets/environment/strike_mark.png   diana roja que avisa donde va a caer
#  - assets/projectiles/strike_fall.png   lo que cae: roca, orbe arcano y luna
#  - assets/environment/strike_burst.png  estallido al tocar el piso (una fila por tipo)
# Los tamaños de celda se repiten en hazard.gd.
# Ejecutar: godot --headless --path . --script res://tools/make_ground_strike.gd

const MARK_CELL := Vector2i(72, 44)
const MARK_FRAMES := 8  # 0-5 se abre, 6-7 parpadeo
const MARK_RADIUS := 28.0
const SQUASH := 0.58
const FALL_CELL := Vector2i(28, 56)
const FALL_FRAMES := 4
const FALL_HEAD := Vector2(14, 41)
const BURST_CELL := Vector2i(88, 72)
const BURST_FRAMES := 10
const BURST_GROUND := Vector2(44, 46)

const MARK_EDGE := Color8(244, 84, 52)
const MARK_FILL := Color8(150, 52, 38)
const MARK_CORE := Color8(92, 30, 30)
const OUTLINE := Color8(14, 12, 20)
# Por tipo: brillo, anillo, humo claro, humo oscuro.
const BURSTS := [
	[Color8(255, 252, 226), Color8(255, 206, 128), Color8(150, 132, 122), Color8(82, 70, 76)],
	[Color8(250, 238, 255), Color8(196, 128, 255), Color8(128, 88, 190), Color8(66, 42, 112)],
	[Color8(244, 255, 226), Color8(158, 255, 140), Color8(74, 142, 112), Color8(34, 78, 74)],
]

var _rng := RandomNumberGenerator.new()


func _initialize() -> void:
	_make_mark()
	_make_fall()
	_make_burst()
	quit()


func _hash(x: int, y: int) -> float:
	var h := (x * 374761393 + y * 668265263) & 0x7fffffff
	h = ((h ^ (h >> 13)) * 1274126177) & 0x7fffffff
	return float((h ^ (h >> 16)) & 0xffff) / 65535.0


func _put(img: Image, cell: Rect2i, p: Vector2i, c: Color) -> void:
	if Rect2i(Vector2i.ZERO, cell.size).has_point(p):
		img.set_pixelv(cell.position + p, c)


# ------------------------------------------------------------------ diana
func _make_mark() -> void:
	var img := Image.create(MARK_CELL.x * MARK_FRAMES, MARK_CELL.y, false, Image.FORMAT_RGBA8)
	for f in MARK_FRAMES:
		var cell := Rect2i(Vector2i(f * MARK_CELL.x, 0), MARK_CELL)
		var open := minf(1.0, 0.35 + 0.13 * f)
		var r := MARK_RADIUS * open
		var hot := f == 7
		for y in MARK_CELL.y:
			for x in MARK_CELL.x:
				var d := Vector2(x + 0.5, y + 0.5) - Vector2(MARK_CELL) * 0.5
				d.y /= SQUASH
				var ang := d.angle()
				var len := d.length()
				# Borde irregular, como tierra levantada.
				var edge := r - 1.0 + (_hash(roundi(ang * 7.0) + 40, 3) - 0.5) * 1.8
				var tick := absf(wrapf(ang, -PI / 8.0, PI / 8.0)) * len < 1.7
				if tick and len >= edge and len < edge + 4.5 * open:
					_put(img, cell, Vector2i(x, y), MARK_EDGE)
				elif len < edge and len > edge - 3.4:
					_put(img, cell, Vector2i(x, y), MARK_EDGE.lightened(0.35) if hot else MARK_EDGE)
				elif len <= edge:
					var core := len < r * 0.42
					var fill := MARK_CORE if core else MARK_FILL
					_put(img, cell, Vector2i(x, y), Color(fill.lightened(0.12) if hot else fill, 0.80))
	img.save_png("res://assets/environment/strike_mark.png")


# ------------------------------------------------------------------ lo que cae
func _make_fall() -> void:
	var img := Image.create(FALL_CELL.x * FALL_FRAMES, FALL_CELL.y * 3, false, Image.FORMAT_RGBA8)
	for f in FALL_FRAMES:
		_draw_rock(img, Rect2i(Vector2i(f * FALL_CELL.x, 0), FALL_CELL), f)
		_draw_ball(img, Rect2i(Vector2i(f * FALL_CELL.x, FALL_CELL.y), FALL_CELL), f, 1)
		_draw_ball(img, Rect2i(Vector2i(f * FALL_CELL.x, FALL_CELL.y * 2), FALL_CELL), f, 2)
	img.save_png("res://assets/projectiles/strike_fall.png")


# Roca alargada con facetas; las caras cambian de luz al girar.
func _draw_rock(img: Image, cell: Rect2i, f: int) -> void:
	var tones := [Color8(38, 36, 50), Color8(60, 58, 74), Color8(88, 86, 102), Color8(128, 126, 140)]
	for y in range(-17, 14):
		var v := (y + 17) / 30.0
		var half := 9.0 * sqrt(maxf(0.0, sin(PI * pow(v, 0.8)))) + (_hash(y / 3, 5) - 0.5) * 2.0
		for x in range(-12, 13):
			if absf(x) > half:
				continue
			var u := x / maxf(half, 1.0)
			var tone := 1
			if absf(x) > half - 1.0 or y == -17 or y == 13:
				_put(img, cell, Vector2i(FALL_HEAD) + Vector2i(x, y), OUTLINE)
				continue
			var turn := f * 0.22
			var face := u + (v - 0.5) * 0.7 + turn - 0.33
			if face < -0.45:
				tone = 2
			elif face < -0.05:
				tone = 3 if v < 0.55 else 2
			elif face > 0.5:
				tone = 0
			if absf(face - 0.12) < 0.07:
				tone = 0
			_put(img, cell, Vector2i(FALL_HEAD) + Vector2i(x, y), tones[tone])


# Orbe (tipo 1) o luna con crateres (tipo 2), con estela hacia arriba.
func _draw_ball(img: Image, cell: Rect2i, f: int, kind: int) -> void:
	var pal: Array = BURSTS[kind]
	for y in range(0, int(FALL_HEAD.y)):
		var k := y / FALL_HEAD.y
		var sway := sin(y * 0.33 + f * PI * 0.5) * 2.0 * (1.0 - k)
		var half := 8.0 * k * k + (_hash(y + f * 13, kind) - 0.5) * 2.5
		for x in FALL_CELL.x:
			var dx := absf(x - FALL_HEAD.x - sway)
			if dx > half or (k < 0.4 and _hash(x + f * 7, y) < 0.35):
				continue
			var heat := (1.0 - dx / maxf(half, 0.5)) * k
			var col: Color = pal[3]
			if heat > 0.62:
				col = pal[0]
			elif heat > 0.38:
				col = pal[1]
			elif heat > 0.16:
				col = pal[2]
			_put(img, cell, Vector2i(x, y), col)
	for y in range(-11, 12):
		for x in range(-11, 12):
			var len := Vector2(x, y).length()
			if len > 10.4:
				continue
			var col: Color = pal[1]
			if len > 9.3:
				col = OUTLINE
			elif kind == 1:
				var swirl := sin(Vector2(x, y).angle() * 2.0 + len * 0.7 - f * PI * 0.5)
				col = pal[0] if len < 3.6 or swirl > 0.55 else (pal[1] if swirl > -0.35 else pal[2])
			else:
				var light := Vector2(x, y).dot(Vector2(-0.6, -0.8))
				col = pal[0] if light > 3.5 else (pal[1] if light > -3.0 else pal[2])
				for crater in [Vector2(-3, 1), Vector2(4, -3), Vector2(2, 5)]:
					var c: Vector2 = crater + Vector2(f - 1.5, 0)
					if Vector2(x, y).distance_to(c) < 2.3:
						col = pal[2] if light > -3.0 else pal[3]
			_put(img, cell, Vector2i(FALL_HEAD) + Vector2i(x, y), col)


# ------------------------------------------------------------------ estallido
func _make_burst() -> void:
	var img := Image.create(BURST_CELL.x * BURST_FRAMES, BURST_CELL.y * BURSTS.size(), false, Image.FORMAT_RGBA8)
	for kind in BURSTS.size():
		_rng.seed = 300 + kind
		var puffs: Array[Vector3] = []
		for i in 6:
			var a := TAU * i / 6.0 + _rng.randf_range(-0.3, 0.3)
			puffs.append(Vector3(cos(a) * 13.0, sin(a) * 7.5, _rng.randf_range(6.0, 8.5)))
		puffs.append(Vector3(0, -2, 9.0))
		puffs.sort_custom(func(a, b): return a.y < b.y)
		var bits: Array[Dictionary] = []
		for i in 34:
			bits.append({"a": _rng.randf_range(0, TAU), "r": _rng.randf_range(14.0, 40.0),
				"up": _rng.randf_range(4.0, 26.0), "size": 1 + _rng.randi() % 3, "end": _rng.randf_range(0.6, 1.05),
				"chunk": i % 4 == 0})
		for f in BURST_FRAMES:
			var cell := Rect2i(Vector2i(f * BURST_CELL.x, kind * BURST_CELL.y), BURST_CELL)
			_draw_burst(img, cell, f, BURSTS[kind], puffs, bits)
	img.save_png("res://assets/environment/strike_burst.png")


func _draw_burst(img: Image, cell: Rect2i, f: int, pal: Array, puffs: Array[Vector3], bits: Array[Dictionary]) -> void:
	var t := f / float(BURST_FRAMES - 1)
	# Anillo de luz que se abre a ras de suelo hasta el borde de la diana.
	if f >= 1 and f <= 5:
		var r: float = [0.0, 17.0, 23.0, 27.0, 30.0, 32.0][f]
		var thick: float = [0.0, 7.0, 5.5, 4.0, 2.6, 1.4][f]
		for y in BURST_CELL.y:
			for x in BURST_CELL.x:
				var d := Vector2(x + 0.5, y + 0.5) - BURST_GROUND
				d.y /= SQUASH
				var off := absf(d.length() - r)
				if off < thick * 0.5:
					_put(img, cell, Vector2i(x, y), pal[0])
				elif off < thick:
					_put(img, cell, Vector2i(x, y), pal[1])
				elif d.length() < r and f <= 3:
					_put(img, cell, Vector2i(x, y), Color(pal[1], 0.30 - 0.07 * f))
	# Nubes: blancas en el golpe, luego humo que encoge.
	if f <= 6:
		var grow: float = [0.85, 1.1, 1.0, 0.92, 0.72, 0.5, 0.28][f]
		for puff in puffs:
			var spread := 0.6 + 0.12 * f
			var c := BURST_GROUND + Vector2(puff.x * spread, puff.y * spread - 3.0 - 1.2 * f)
			var r := puff.z * grow
			for y in range(floori(c.y - r) - 1, ceili(c.y + r) + 1):
				for x in range(floori(c.x - r) - 1, ceili(c.x + r) + 1):
					var d := Vector2(x + 0.5, y + 0.5) - c
					var len := d.length()
					if len > r:
						continue
					var col: Color = pal[0]
					if f >= 2:
						col = pal[3]
						if len > r - 1.1:
							col = OUTLINE
						elif d.dot(Vector2(-0.5, -0.86)) > r * 0.25:
							col = pal[2]
					elif f == 1 and len > r - 1.5:
						col = pal[1]
					_put(img, cell, Vector2i(x, y), col)
	# Esquirlas que saltan y caen.
	if f >= 1:
		for bit in bits:
			if t > bit["end"]:
				continue
			var out: float = bit["r"] * (1.0 - pow(1.0 - t, 2.0))
			var up: float = bit["up"] * sin(PI * minf(t * 1.25, 1.0))
			var p := BURST_GROUND + Vector2(cos(bit["a"]) * out, sin(bit["a"]) * out * SQUASH - up)
			var size: int = bit["size"] if t < 0.6 else 1
			var col: Color = pal[2] if bit["chunk"] else (pal[0] if t < 0.7 else pal[1])
			for oy in size:
				for ox in size:
					_put(img, cell, Vector2i(p) + Vector2i(ox, oy), col)
