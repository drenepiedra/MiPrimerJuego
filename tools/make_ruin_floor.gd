extends SceneTree

# Genera el suelo de ruinas del juego en pixel art (640x360, se dibuja a 2x):
#  - assets/environment/ruin_floor.png  empedrado oscuro agrietado y un anillo
#                                       roto de losas de ladrillo con musgo
#  - assets/environment/ruin_moss.png   enredaderas, hojas y guijarros (capa aparte)
# Van en dos capas para que main.gd las voltee por separado y cada piso cambie.
# Ejecutar: godot --headless --path . --script res://tools/make_ruin_floor.gd

const SIZE := Vector2i(640, 360)
const CENTER := Vector2(320, 184)
const TILE := Vector2i(16, 12)
const GRID := Vector2i(40, 30)
# Anillo octogonal: medio ancho, medio alto y lo que recorta la diagonal.
const RING_OUTER := Vector2(246, 138)
const RING_INNER := Vector2(196, 100)
const RING_CUT := 0.70

const STONE_CENTER := Color8(50, 49, 45)
const STONE_SIDE := Color8(37, 26, 52)
const STONE_TOP := Color8(56, 32, 40)
const PEBBLE := Color8(74, 62, 66)
const BRICK_GREEN := Color8(67, 85, 48)
const BRICK_GREY := Color8(70, 68, 56)
const MOSS_DARK := Color8(29, 70, 55)
const MOSS := Color8(34, 88, 63)
const MOSS_LIGHT := Color8(44, 108, 71)
const OUTLINE := Color8(14, 16, 18)

var _rng := RandomNumberGenerator.new()


func _initialize() -> void:
	_make_floor()
	_make_moss()
	quit()


# ------------------------------------------------------------------ utilidades
func _hash(x: int, y: int) -> float:
	var h := (x * 374761393 + y * 668265263) & 0x7fffffff
	h = ((h ^ (h >> 13)) * 1274126177) & 0x7fffffff
	return float((h ^ (h >> 16)) & 0xffff) / 65535.0


func _noise(x: float, y: float) -> float:
	var xi := floori(x)
	var yi := floori(y)
	var fx := smoothstep(0.0, 1.0, x - xi)
	var fy := smoothstep(0.0, 1.0, y - yi)
	return lerpf(
		lerpf(_hash(xi, yi), _hash(xi + 1, yi), fx),
		lerpf(_hash(xi, yi + 1), _hash(xi + 1, yi + 1), fx), fy)


func _fbm(x: float, y: float) -> float:
	return _noise(x, y) * 0.55 + _noise(x * 2.1 + 37.0, y * 2.1) * 0.29 \
		+ _noise(x * 4.3, y * 4.3 + 91.0) * 0.16


func _scaled(c: Color, k: float) -> Color:
	return Color(c.r * k, c.g * k, c.b * k, 1.0)


# Distancias a las dos piedras mas cercanas de un empedrado irregular.
func _cobble(x: float, y: float, cell: float, salt: int) -> Vector3:
	var gx := floori(x / cell)
	var gy := floori(y / cell)
	var d1 := 1e9
	var d2 := 1e9
	var id := 0.0
	for oy in range(-1, 2):
		for ox in range(-1, 2):
			var cx := gx + ox
			var cy := gy + oy
			var p := Vector2(cx + 0.15 + 0.7 * _hash(cx + salt, cy), cy + 0.15 + 0.7 * _hash(cx, cy + salt)) * cell
			var d := Vector2(x, (y - p.y) * 1.2 + p.y).distance_to(p)
			if d < d1:
				d2 = d1
				d1 = d
				id = _hash(cx + salt * 3, cy)
			elif d < d2:
				d2 = d
	return Vector3(d1, d2, id)


# ------------------------------------------------------------------ suelo
func _make_floor() -> void:
	_rng.seed = 41
	var img := Image.create(SIZE.x, SIZE.y, false, Image.FORMAT_RGBA8)
	for y in SIZE.y:
		for x in SIZE.x:
			img.set_pixel(x, y, _stone_pixel(x, y))
	_draw_ring(img)
	for y in SIZE.y:
		for x in SIZE.x:
			img.set_pixel(x, y, _lit(img.get_pixel(x, y), x, y))
	img.save_png("res://assets/environment/ruin_floor.png")


func _stone_pixel(x: int, y: int) -> Color:
	var wear := _fbm(x * 0.021 + 5.0, y * 0.026)
	var col := _scaled(STONE_CENTER, 0.94 + 0.12 * _fbm(x * 0.05, y * 0.05 + 60.0))
	# Zonas de guijarros sueltos.
	if _fbm(x * 0.014 + 80.0, y * 0.02 + 13.0) > 0.61:
		var peb := _cobble(x, y, 8.0, 71)
		if peb.x < 2.1 + peb.z * 1.5:
			return _scaled(PEBBLE, 0.74 + 0.18 * peb.z)
		return _scaled(col, 0.86)
	var cob := _cobble(x + (_noise(x * 0.3, y * 0.3) - 0.5) * 2.0, y, 9.0, 17)
	col = _scaled(col, 0.95 + 0.1 * cob.z)
	# Las grietas se borran donde la piedra esta gastada.
	if cob.y - cob.x < 1.15 and wear < 0.60 and _hash(x + 9, y) > 0.08:
		return _scaled(col, 0.68 if wear < 0.5 else 0.82)
	if _hash(x, y + 5) > 0.985:
		return _scaled(col, 1.18)
	return col


# Tono segun la zona: gris oliva al centro, morado a los lados y rojizo arriba.
func _lit(c: Color, x: int, y: int) -> Color:
	var side := smoothstep(0.45, 1.05, absf(x - CENTER.x) / 320.0)
	var top := smoothstep(0.45, 1.05, (CENTER.y - y) / 184.0)
	var low := smoothstep(0.5, 1.1, (y - CENTER.y) / 176.0)
	var tint := Color.WHITE
	tint = tint.lerp(Color(STONE_SIDE.r / STONE_CENTER.r, STONE_SIDE.g / STONE_CENTER.g, STONE_SIDE.b / STONE_CENTER.b), side)
	tint = tint.lerp(Color(STONE_TOP.r / STONE_CENTER.r, STONE_TOP.g / STONE_CENTER.g, STONE_TOP.b / STONE_CENTER.b), top * 0.8)
	tint = tint.lerp(Color(0.86, 0.72, 0.92), low * 0.7)
	return Color(minf(c.r * tint.r, 1.0), minf(c.g * tint.g, 1.0), minf(c.b * tint.b, 1.0), 1.0)


# ------------------------------------------------------------------ anillo
func _in_octagon(p: Vector2, half: Vector2) -> bool:
	var q := (p - CENTER).abs() / half
	return q.x <= 1.0 and q.y <= 1.0 and q.x + q.y <= 1.0 + RING_CUT


func _in_ring(p: Vector2) -> bool:
	return _in_octagon(p, RING_OUTER) and not _in_octagon(p, RING_INNER)


# 0 vacio, 1 entero, 2..5 triangulo con el angulo recto en NO, NE, SO, SE.
func _tile_shape(tx: int, ty: int) -> int:
	var corner_in: Array[bool] = []
	var count := 0
	for c in [Vector2(3, 2), Vector2(13, 2), Vector2(3, 10), Vector2(13, 10)]:
		var inside := _in_ring(Vector2(tx * TILE.x, ty * TILE.y) + c)
		corner_in.append(inside)
		count += int(inside)
	if count == 4 or (count == 2 and _hash(tx, ty) > 0.4):
		return 1
	if count == 3:
		return 2 + (3 - corner_in.find(false))
	return 0


func _draw_ring(img: Image) -> void:
	var shapes := {}
	for ty in GRID.y:
		for tx in GRID.x:
			var shape := _tile_shape(tx, ty)
			# Tramos perdidos: el anillo esta roto.
			if shape > 0 and _fbm(tx * 0.21 + 3.0, ty * 0.27 + 44.0) > 0.60:
				shape = 0
			if shape > 0:
				shapes[Vector2i(tx, ty)] = shape
	for ty in GRID.y:
		for tx in GRID.x:
			var key := Vector2i(tx, ty)
			if not shapes.has(key):
				continue
			var span := Vector2i(1, 1)
			if shapes[key] == 1:
				var right: bool = shapes.get(key + Vector2i(1, 0), 0) == 1
				var down: bool = shapes.get(key + Vector2i(0, 1), 0) == 1
				var diag: bool = shapes.get(key + Vector2i(1, 1), 0) == 1
				if right and down and diag and _rng.randf() < 0.55:
					span = Vector2i(2, 2)
				elif right and _rng.randf() < 0.65:
					span = Vector2i(2, 1)
			_draw_slab(img, key * TILE, span * TILE, shapes[key])
			for oy in span.y:
				for ox in span.x:
					shapes.erase(key + Vector2i(ox, oy))


func _draw_slab(img: Image, pos: Vector2i, size: Vector2i, shape: int) -> void:
	var bricks: Array[Rect2i] = []
	_split(Rect2i(Vector2i.ZERO, size - Vector2i.ONE), bricks, 0)
	var tone := _rng.randf_range(0.88, 1.08)
	for y in size.y:
		for x in size.x:
			if not _in_shape(x, y, size, shape):
				continue
			img.set_pixelv(pos + Vector2i(x, y), OUTLINE.lerp(BRICK_GREEN, 0.18))
	for brick in bricks:
		var k := tone * _rng.randf_range(0.86, 1.1)
		var chipped := _rng.randf() < 0.35
		for y in range(brick.position.y, brick.end.y - 1):
			for x in range(brick.position.x, brick.end.x - 1):
				if not _in_shape(x + 1, y + 1, size, shape) or not _in_shape(x, y, size, shape):
					continue
				var p := pos + Vector2i(x, y)
				var corner := x == brick.end.x - 2 and y == brick.end.y - 2
				if corner and chipped:
					continue
				var green := smoothstep(0.32, 0.62, _fbm(p.x * 0.02 + 20.0, p.y * 0.03))
				var col := BRICK_GREY.lerp(BRICK_GREEN, green)
				var shade := k * (0.95 + 0.1 * _noise(p.x * 0.4, p.y * 0.4))
				if y == brick.position.y or x == brick.position.x:
					shade *= 1.13
				elif y == brick.end.y - 2:
					shade *= 0.86
				img.set_pixelv(p, _scaled(col, shade))


func _in_shape(x: int, y: int, size: Vector2i, shape: int) -> bool:
	var u := (x + 0.5) / size.x
	var v := (y + 0.5) / size.y
	match shape:
		2: return u + v < 1.0
		3: return u > v
		4: return u < v
		5: return u + v > 1.0
	return true


# Parte la losa en ladrillos irregulares.
func _split(r: Rect2i, out: Array[Rect2i], depth: int) -> void:
	var can_x := r.size.x >= 11
	var can_y := r.size.y >= 9
	if (not can_x and not can_y) or (depth >= 2 and _rng.randf() < 0.22) or (depth == 0 and _rng.randf() < 0.05):
		out.append(r)
		return
	var by_x := can_x and (not can_y or r.size.x > r.size.y * 1.7 or _rng.randf() < 0.4)
	if by_x:
		var cut := _rng.randi_range(5, r.size.x - 5)
		_split(Rect2i(r.position, Vector2i(cut, r.size.y)), out, depth + 1)
		_split(Rect2i(r.position + Vector2i(cut, 0), Vector2i(r.size.x - cut, r.size.y)), out, depth + 1)
	else:
		var cut := _rng.randi_range(4, r.size.y - 4)
		_split(Rect2i(r.position, Vector2i(r.size.x, cut)), out, depth + 1)
		_split(Rect2i(r.position + Vector2i(0, cut), Vector2i(r.size.x, r.size.y - cut)), out, depth + 1)


# ------------------------------------------------------------------ musgo
func _make_moss() -> void:
	_rng.seed = 97
	var img := Image.create(SIZE.x, SIZE.y, false, Image.FORMAT_RGBA8)
	# Enredaderas: ramas que cruzan la arena, con matas a su alrededor.
	var vines := [
		[Vector2(210, 60), Vector2(262, 92), Vector2(330, 118), Vector2(400, 108), Vector2(470, 74), Vector2(540, 40)],
		[Vector2(330, 118), Vector2(390, 146), Vector2(450, 150), Vector2(520, 176), Vector2(590, 170)],
		[Vector2(262, 92), Vector2(214, 124), Vector2(150, 128), Vector2(96, 160)],
		[Vector2(60, 250), Vector2(112, 272), Vector2(170, 268)],
		[Vector2(430, 262), Vector2(486, 282), Vector2(548, 268)],
	]
	for y in SIZE.y:
		for x in SIZE.x:
			var p := Vector2(x, y)
			var near := 1e9
			for vine in vines:
				for i in vine.size() - 1:
					var q := Geometry2D.get_closest_point_to_segment(p, vine[i], vine[i + 1])
					near = minf(near, p.distance_to(q))
			var body := _fbm(x * 0.055, y * 0.075)
			var value := body + 0.26 * (1.0 - smoothstep(2.0, 30.0, near)) - 0.12 * smoothstep(30.0, 90.0, near)
			# Borde deshilachado.
			value += (_hash(x, y) - 0.5) * 0.09 + (_noise(x * 0.45, y * 0.45) - 0.5) * 0.12
			if value < 0.69:
				continue
			var col := MOSS_DARK
			if value > 0.725:
				col = MOSS
			if value > 0.82 and _noise(x * 0.35 + 8.0, y * 0.5) > 0.52:
				col = MOSS_LIGHT
			var side := smoothstep(0.4, 1.0, absf(x - CENTER.x) / 320.0)
			col = col.lerp(Color8(30, 62, 74), side * 0.75)
			img.set_pixel(x, y, Color(col, 0.82))
	for i in 130:
		var spot := Vector2(_rng.randf_range(30, 610), _rng.randf_range(32, 330))
		# Casi todas las hojas caen cerca de una rama.
		if i < 95:
			var vine: Array = vines[_rng.randi() % vines.size()]
			var k := _rng.randi() % (vine.size() - 1)
			spot = vine[k].lerp(vine[k + 1], _rng.randf()) + Vector2(_rng.randfn(0, 17), _rng.randfn(0, 13))
		_stamp(img, Vector2i(spot), LEAVES[_rng.randi() % LEAVES.size()], LEAF_COLORS)
	for i in 60:
		var spot := Vector2(_rng.randf_range(30, 610), _rng.randf_range(32, 330))
		_stamp(img, Vector2i(spot), PEBBLES[_rng.randi() % PEBBLES.size()], PEBBLE_COLORS)
	img.save_png("res://assets/environment/ruin_moss.png")


const LEAVES := [
	["..##..", ".#ab#.", "#abbb#", ".####."],
	["##....", "#a##..", "#abba#", ".####."],
	["....##", "..##a#", "#abbb#", ".####."],
]
const LEAF_COLORS := {"#": Color8(12, 28, 20), "a": Color8(96, 214, 98), "b": Color8(44, 146, 70)}
const PEBBLES := [
	[".###.", "#aab#", "#bbb#", ".###."],
	["..##.", ".#ab#", "#abb#", ".###."],
	[".##.", "#ab#", ".##."],
]
const PEBBLE_COLORS := {"#": Color8(20, 15, 18), "a": Color8(128, 104, 70), "b": Color8(84, 66, 50)}


func _stamp(img: Image, at: Vector2i, rows: Array, colors: Dictionary) -> void:
	var mirror := _rng.randf() < 0.5
	for y in rows.size():
		var row: String = rows[y]
		for x in row.length():
			var key := row[row.length() - 1 - x if mirror else x]
			var p := at + Vector2i(x, y)
			if colors.has(key) and Rect2i(Vector2i.ZERO, SIZE).has_point(p):
				img.set_pixelv(p, colors[key])
