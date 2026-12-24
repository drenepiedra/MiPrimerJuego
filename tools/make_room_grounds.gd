extends SceneTree

# Pinta el suelo de cada sala del mundo a partir de rooms.gd y ground_plan.gd:
# caminos de losas o de tierra pisada, hierba, charcos, grietas, restos de la
# batalla, sombras bajo el escenario y luz calida cerca de los faroles.
# Tambien la roca de los bordes. Un pixel del dibujo son dos del juego.
#   assets/world/grounds/<sala>.png, assets/world/bank*.png y rim_village.png
# Ejecutar: godot --headless --path . --script res://tools/make_room_grounds.gd
# (con "-- aldea puerta" al final solo se rehacen esas salas)

const Rooms := preload("res://rooms.gd")
const Plan := preload("res://ground_plan.gd")
const DIR := "res://assets/world/"
const BELOW := 72.0  # tierra de mas por abajo, igual que en overworld.gd

const GRASS: Array[Color] = [Color8(27, 31, 35), Color8(34, 41, 40), Color8(42, 52, 44), Color8(54, 66, 48), Color8(72, 84, 54), Color8(98, 108, 66), Color8(132, 138, 84)]
const DIRT: Array[Color] = [Color8(35, 27, 33), Color8(47, 36, 39), Color8(60, 46, 45), Color8(75, 58, 53), Color8(92, 73, 63), Color8(114, 92, 76), Color8(138, 114, 92)]
const SLAB: Array[Color] = [Color8(33, 30, 41), Color8(48, 45, 57), Color8(66, 62, 73), Color8(86, 81, 88), Color8(108, 102, 105), Color8(134, 127, 124), Color8(162, 154, 144)]
const ASH: Array[Color] = [Color8(24, 17, 26), Color8(35, 24, 32), Color8(47, 32, 38), Color8(61, 42, 45), Color8(78, 55, 53), Color8(100, 72, 64), Color8(126, 94, 78)]
const DRY: Array[Color] = [Color8(35, 26, 32), Color8(46, 35, 37), Color8(60, 47, 42), Color8(77, 62, 49), Color8(97, 80, 58), Color8(122, 103, 72), Color8(150, 130, 92)]
const WATER: Array[Color] = [Color8(18, 18, 30), Color8(26, 28, 43), Color8(36, 40, 58), Color8(54, 62, 80), Color8(98, 108, 122)]
const LEAVES: Array[Color] = [Color8(122, 38, 36), Color8(170, 60, 40), Color8(206, 98, 46), Color8(226, 148, 66)]
const WARM := Color(1.28, 1.02, 0.78)
const COLD := Color(0.8, 1.0, 1.28)

# Medio ancho de la sombra de cada pieza del escenario.
const SHADOWS := {
	"house_a": 128.0, "house_b": 128.0, "house_c": 128.0, "well": 46.0, "lantern": 24.0, "campfire": 0.0, "palisade": 56.0,
	"barricade": 62.0, "cart": 66.0, "dead_tree": 34.0, "grave": 26.0, "maple": 88.0, "stall": 66.0, "fence": 52.0,
	"banner_red": 14.0, "banner_white": 14.0, "banner_blue": 14.0, "weapons": 16.0,
}
const LIGHTS := {"lantern": 105.0, "campfire": 125.0, "house_a": 120.0, "house_b": 130.0, "house_c": 120.0, "stall": 90.0}


func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DIR + "grounds"))
	var only := OS.get_cmdline_user_args()
	var ids: Array = Rooms.ROOMS.keys().filter(func(id: String) -> bool: return only.is_empty() or id in only)
	var task := WorkerThreadPool.add_group_task(func(i: int) -> void: _paint_room(ids[i]), ids.size())
	WorkerThreadPool.wait_for_group_task_completion(task)
	if only.is_empty():
		_bank("bank", false)
		_bank("bank_village", true)
		_rim("rim_village")
	quit()


# --------------------------------------------------------------------- ruido
func _hash(x: int, y: int) -> float:
	var h := (x * 374761393 + y * 668265263) & 0x7fffffff
	h = ((h ^ (h >> 13)) * 1274126177) & 0x7fffffff
	return float((h ^ (h >> 16)) & 0xffff) / 65535.0


# Con size > 0 el ruido encaja consigo mismo cada `size` casillas.
func _noise(x: float, y: float, size := 0) -> float:
	var xi := floori(x)
	var yi := floori(y)
	var u := smoothstep(0.0, 1.0, x - xi)
	var v := smoothstep(0.0, 1.0, y - yi)
	var x2 := xi + 1
	var y2 := yi + 1
	if size > 0:
		xi = posmod(xi, size)
		yi = posmod(yi, size)
		x2 = posmod(x2, size)
		y2 = posmod(y2, size)
	return lerpf(lerpf(_hash(xi, yi), _hash(x2, yi), u), lerpf(_hash(xi, y2), _hash(x2, y2), u), v)


# Piedras irregulares: [distancia a la junta, id, hacia el centro].
func _stones(x: float, y: float, step: float, salt: int, wrap := 0) -> Array:
	var gx := floori(x / step)
	var gy := floori(y / step)
	var d1 := INF
	var d2 := INF
	var id := 0.0
	var to := Vector2.ZERO
	for cy in range(gy - 1, gy + 2):
		for cx in range(gx - 1, gx + 2):
			var hx := posmod(cx, wrap) if wrap > 0 else cx
			var hy := posmod(cy, wrap) if wrap > 0 else cy
			var p := Vector2(cx + 0.14 + 0.72 * _hash(hx + salt, hy), cy + 0.14 + 0.72 * _hash(hx, hy + salt)) * step
			var off := Vector2(p.x - x, (p.y - y) * 1.25)
			var d := off.length()
			if d < d1:
				d2 = d1
				d1 = d
				id = _hash(hx + salt * 3, hy + 7)
				to = off
			elif d < d2:
				d2 = d
	return [d2 - d1, id, to]


# --------------------------------------------------------------------- salas
func _paint_room(id: String) -> void:
	var room: Dictionary = Rooms.ROOMS[id]
	var size := Vector2i((room["size"] + Vector2(0, BELOW)) / 2.0)
	var img := Image.create_empty(size.x, size.y, false, Image.FORMAT_RGB8)
	var salt := absi(id.hash()) % 997
	var village := id == "aldea"
	var stone: bool = Plan.PLAN[id].get("stone", false)
	var soil: Array[Color] = GRASS if village else ASH
	var trodden: Array[Color] = DIRT if village else ASH
	var light := _light_map(room, size)
	var dist := PackedFloat32Array()
	dist.resize(size.x * size.y)
	# Distancia al camino en una malla de 4 y suavizada, que es lo mas lento.
	var gw := size.x / 4 + 2
	var coarse := PackedFloat32Array()
	for gy in size.y / 4 + 2:
		for gx in gw:
			coarse.append(minf(Plan.path_distance(id, Vector2(gx, gy) * 8.0), 400.0) * 0.5)

	for y in size.y:
		for x in size.x:
			var gx := x / 4
			var gy := y / 4
			var i := gy * gw + gx
			var fx := (x % 4) / 4.0
			var fy := (y % 4) / 4.0
			var d := lerpf(lerpf(coarse[i], coarse[i + 1], fx), lerpf(coarse[i + gw], coarse[i + gw + 1], fx), fy)
			var wob := _noise(x * 0.09 + salt, y * 0.09) - 0.5
			d += wob * 13.0 + (_noise(x * 0.35, y * 0.35 + salt) - 0.5) * 4.0
			dist[y * size.x + x] = d
			var big := _noise(x * 0.018 + salt, y * 0.024)
			var mid := _noise(x * 0.07, y * 0.1 + salt)
			var fine := _noise(x * 0.3 + salt, y * 0.42)
			var tone := 0.9 + 2.0 * big + 1.1 * mid + 0.7 * fine - 0.7
			var ramp := soil
			if d < 0.0:
				ramp = trodden
				tone = 1.7 + 0.9 * mid + 0.8 * fine + 0.6 * smoothstep(0.0, 22.0, -d)
				if d > -2.0:
					tone -= 0.9  # escalon del borde
				if stone:
					var s := _stones(x, y, 13.0, salt)
					# Cerca del borde faltan losas.
					if s[1] > 0.22 - 0.05 * d - 0.42 or d < -12.0:
						if s[0] < 1.5:
							ramp = GRASS if village and s[1] > 0.45 else SLAB
							tone = 0.6 + 0.7 * fine
						else:
							ramp = SLAB
							var to: Vector2 = s[2]
							tone = 2.0 + 1.1 * s[1] + 0.7 * mid + (0.045 * (to.x + to.y))
							if s[0] < 3.2:
								tone += 0.8 if to.x + to.y > 0.0 else -0.9
							if fine > 0.8:
								tone -= 0.7
			elif not village and _noise(x * 0.022 + 40.0, y * 0.03 + salt) > 0.56:
				# Tierra reseca y agrietada.
				var s := _stones(x + 3.0 * wob, y, 17.0, salt + 5)
				if s[0] < 1.1 and fine > 0.3:
					tone -= 1.5
				elif s[0] < 2.4 and s[2].x + s[2].y > 0.0:
					tone += 0.7
			img.set_pixel(x, y, _lit(ramp, tone, light[y * size.x + x]))

	var rng := RandomNumberGenerator.new()
	rng.seed = salt + 11
	if not stone:
		_ruts(img, id, rng, light)
	_puddles(img, rng, dist, light, 5 if village else 4 + size.x / 200, stone)
	_blades(img, rng, dist, light, village, salt)
	_pebbles(img, rng, dist, light, village)
	if village:
		for prop in room["props"]:
			if prop[0] == "maple":
				_fallen_leaves(img, rng, Vector2(prop[1], prop[2] - 10) * 0.5)
	else:
		_battle_scraps(img, rng, dist)
	var err := img.save_png(DIR + "grounds/%s.png" % id)
	if err != OK:
		push_error("No se pudo guardar el suelo de %s" % id)
	print("suelo %s: %s" % [id, size])


# Por pixel: x = sombra o luz que se suma al tono, y = calor (o frio, negativo).
func _light_map(room: Dictionary, size: Vector2i) -> PackedVector2Array:
	var map := PackedVector2Array()
	map.resize(size.x * size.y)
	var things: Array = room.get("props", []).duplicate()
	if room.has("shrine"):
		things.append(["shrine", room["shrine"].x, room["shrine"].y])
	if room.has("tower"):
		things.append(["tower", room["tower"].x, room["tower"].y])
	for thing in things:
		var at := Vector2(thing[1], thing[2]) * 0.5
		var reach: float = {"shrine": 120.0, "tower": 130.0}.get(thing[0], LIGHTS.get(thing[0], 0.0)) * 0.5
		if reach > 0.0:
			var cold: bool = thing[0] in ["shrine", "tower"]
			_each(size, at, Vector2(reach * 1.25, reach), func(i: int, k: float) -> void:
				map[i] += Vector2(1.3 * k, -k if cold else k))
		var half: float = {"shrine": 62.0, "tower": 124.0}.get(thing[0], SHADOWS.get(thing[0], 0.0)) * 0.5
		if half > 0.0:
			_each(size, at + Vector2(half * 0.12, -half * 0.1), Vector2(half * 1.15, maxf(half * 0.42, 6.0)), func(i: int, k: float) -> void:
				map[i].x -= 2.4 * minf(1.0, k * 2.2))
		if thing[0] == "campfire":  # tierra quemada
			_each(size, at + Vector2(0, -4), Vector2(30, 17), func(i: int, k: float) -> void: map[i].x -= 2.8 * minf(1.0, k * 1.8))
	for pit: Rect2 in room.get("pits", []) + room.get("walls", []):
		var half := Rect2(pit.position * 0.5, pit.size * 0.5)
		var box := Rect2i(half.grow(16.0)).intersection(Rect2i(Vector2i.ZERO, size))
		for y in range(box.position.y, box.end.y):
			for x in range(box.position.x, box.end.x):
				var q := Vector2(x, y)
				map[y * size.x + x].x -= 1.5 * clampf(1.0 - q.distance_to(q.clamp(half.position, half.end)) / 16.0, 0.0, 1.0)
	return map


# Recorre una elipse; k va de 1 en el centro a 0 en el borde.
func _each(size: Vector2i, at: Vector2, half: Vector2, do: Callable) -> void:
	for y in range(maxi(0, int(at.y - half.y)), mini(size.y, int(at.y + half.y) + 1)):
		for x in range(maxi(0, int(at.x - half.x)), mini(size.x, int(at.x + half.x) + 1)):
			var k := 1.0 - ((Vector2(x, y) - at) / half).length() + 0.12 * (_noise(x * 0.25, y * 0.25) - 0.5)
			if k > 0.0:
				do.call(y * size.x + x, minf(k, 1.0))


func _lit(ramp: Array[Color], tone: float, light: Vector2) -> Color:
	var c := ramp[clampi(int(tone + light.x), 0, ramp.size() - 1)]
	if absf(light.y) < 0.08:
		return c
	var k := ceilf(minf(absf(light.y), 1.0) * 5.0) / 5.0  # en escalones, como el resto
	return (c * Color.WHITE.lerp(WARM if light.y > 0.0 else COLD, k)).clamp()


func _dot(img: Image, x: int, y: int, c: Color) -> void:
	if x >= 0 and y >= 0 and x < img.get_width() and y < img.get_height():
		img.set_pixel(x, y, c)


# ------------------------------------------------------------------- detalles
# Matas de hierba, de arriba abajo para que se tapen bien.
func _blades(img: Image, rng: RandomNumberGenerator, dist: PackedFloat32Array, light: PackedVector2Array, village: bool, salt: int) -> void:
	var w := img.get_width()
	var ramp: Array[Color] = GRASS if village else DRY
	var y := 3
	while y < img.get_height():
		var x := rng.randi_range(0, 6)
		while x < w:
			var i := y * w + x
			var d := dist[i]
			var thick := _noise(x * 0.028 + salt, y * 0.036 + 9.0)
			var edge := 0.3 * (rng.randf() - 0.5)
			var wanted := thick + edge > (0.34 if village else 0.57) if d > 0.0 else (d > -5.0 and rng.randf() < 0.3) if village else false
			if wanted and rng.randf() < 0.75:
				var base := 1.0 + 2.6 * thick + rng.randf_range(-0.4, 0.7)
				for k in rng.randi_range(2, 4):
					var h := rng.randi_range(2, 5 if village else 6)
					var lean := rng.randi_range(-1, 1)
					for j in h:
						_dot(img, x + k * 2 - 3 + (lean if j > h / 2 else 0), y - j, _lit(ramp, base - 0.8 + 2.2 * j / h, light[i]))
				if village and rng.randf() < 0.022 and thick > 0.5 and d > 4.0:
					var petal: Color = [Color8(214, 206, 196), Color8(196, 150, 186), Color8(222, 190, 104)][rng.randi() % 3]
					for o in [Vector2i(-1, 0), Vector2i(1, 0), Vector2i(0, -1), Vector2i(0, 1)]:
						_dot(img, x + o.x, y - 5 + o.y, petal)
					_dot(img, x, y - 5, Color8(196, 132, 58))
			x += rng.randi_range(4, 9)
		y += 3


func _pebbles(img: Image, rng: RandomNumberGenerator, dist: PackedFloat32Array, light: PackedVector2Array, village: bool) -> void:
	var w := img.get_width()
	var ramp: Array[Color] = SLAB if village else ASH
	for n in w * img.get_height() / 1500:
		var at := Vector2i(rng.randi_range(6, w - 7), rng.randi_range(6, img.get_height() - 7))
		if dist[at.y * w + at.x] < -9.0 and village:
			continue
		var half := Vector2(rng.randf_range(1.2, 4.2), 0)
		half.y = half.x * 0.7
		for oy in range(-3, 5):
			for ox in range(-5, 6):
				var q := at + Vector2i(ox, oy)
				if q.x < 0 or q.y < 0 or q.x >= w or q.y >= img.get_height():
					continue
				var e := Vector2(ox, oy) / half
				if e.length() <= 1.0:
					_dot(img, q.x, q.y, _lit(ramp, 3.6 - (e.x + e.y * 1.4) * 1.1, light[q.y * w + q.x]))
				elif (Vector2(ox - 1, oy - 1) / half).length() <= 1.0:
					_dot(img, q.x, q.y, ramp[0])


# Charcos con el cielo reflejado.
func _puddles(img: Image, rng: RandomNumberGenerator, dist: PackedFloat32Array, light: PackedVector2Array, count: int, stone: bool) -> void:
	var w := img.get_width()
	for attempt in 300:
		if count == 0:
			return
		var at := Vector2i(rng.randi_range(50, w - 50), rng.randi_range(50, img.get_height() - 90))
		var d := dist[at.y * w + at.x]
		if light[at.y * w + at.x].x < -0.1 or (d < 6.0 and stone) or d > 60.0:
			continue
		count -= 1
		var half := Vector2(rng.randf_range(13, 26), rng.randf_range(6, 10))
		for y in range(at.y - 14, at.y + 15):
			for x in range(at.x - 34, at.x + 35):
				if x < 0 or x >= w:
					continue
				var k := 1.0 - (Vector2(x - at.x, y - at.y) / half).length() + 0.7 * (_noise(x * 0.13, y * 0.2) - 0.5)
				if k <= 0.0:
					continue
				var c := WATER[1 if y < at.y - 2 else 2]
				if k < 0.1:
					c = img.get_pixel(x, y).darkened(0.35) if y < at.y else img.get_pixel(x, y).lightened(0.14)
				elif _noise(x * 0.09, y * 0.7 + at.x) > 0.74:
					c = WATER[3]
				elif k < 0.22 and y < at.y:
					c = WATER[0]
				elif _noise(x * 0.12, y * 0.9 + at.y) > 0.87:
					c = WATER[4]
				_dot(img, x, y, c)


# Roderas de carro y pisadas por los caminos de tierra.
func _ruts(img: Image, id: String, rng: RandomNumberGenerator, light: PackedVector2Array) -> void:
	var w := img.get_width()
	for line in Plan.PLAN[id]["paths"]:
		for i in line.size() - 1:
			var a: Vector2 = line[i] * 0.5
			var b: Vector2 = line[i + 1] * 0.5
			var side := (b - a).normalized().orthogonal()
			var steps := int(a.distance_to(b))
			for s in steps:
				var mid := a.lerp(b, s / float(steps))
				for k in [-1, 1]:
					var q: Vector2 = mid + side * (k * 9.0 + 4.0 * (_noise(mid.x * 0.05, mid.y * 0.05) - 0.5))
					if _noise(q.x * 0.06 + k * 9, q.y * 0.06) < 0.42:
						continue
					for t in 4:
						var p := Vector2i(q + side * (t - 1.5))
						if p.x >= 0 and p.y >= 0 and p.x < w and p.y < img.get_height():
							_dot(img, p.x, p.y, _lit(ASH, [3.9, 1.4, 0.9, 1.6][t], light[p.y * w + p.x]))
				if s % 11 == 0 and rng.randf() < 0.7:
					var q := Vector2i(mid + side * rng.randf_range(-3, 3) + side * (3 if s % 22 == 0 else -3))
					for oy in 2:
						for ox in 4:
							_dot(img, q.x + ox, q.y + oy, ASH[1])
						_dot(img, q.x + 5, q.y + oy, ASH[1])


func _fallen_leaves(img: Image, rng: RandomNumberGenerator, at: Vector2) -> void:
	for n in 190:
		var q := Vector2i(at + Vector2.from_angle(rng.randf() * TAU) * Vector2(74, 42) * pow(rng.randf(), 0.7))
		var c := LEAVES[rng.randi() % 4]
		_dot(img, q.x, q.y, c)
		_dot(img, q.x + 1, q.y, c)
		_dot(img, q.x + rng.randi_range(0, 1), q.y - 1, c.lightened(0.12))
		_dot(img, q.x + 1, q.y + 1, Color8(27, 31, 35))


# Flechas partidas, hojas de espada y jirones de bandera medio enterrados.
func _battle_scraps(img: Image, rng: RandomNumberGenerator, dist: PackedFloat32Array) -> void:
	var w := img.get_width()
	var steel := [Color8(72, 78, 98), Color8(120, 130, 148), Color8(172, 180, 192)]
	var cloth := [Color8(58, 20, 30), Color8(84, 28, 36), Color8(110, 40, 43)]
	for n in w * img.get_height() / 9000:
		var at := Vector2i(rng.randi_range(40, w - 40), rng.randi_range(40, img.get_height() - 70))
		if dist[at.y * w + at.x] < -4.0:
			continue
		var dir := Vector2.from_angle(rng.randf() * TAU) * Vector2(1, 0.7)
		match rng.randi() % 5:
			0, 1, 4:  # flecha
				for s in rng.randi_range(9, 15):
					var q := Vector2i(Vector2(at) + dir * s)
					_dot(img, q.x, q.y + 1, ASH[0])
					_dot(img, q.x, q.y, DRY[4] if s > 3 else DRY[6])
			2:  # hoja rota
				for s in 12:
					var q := Vector2i(Vector2(at) + dir * s)
					_dot(img, q.x, q.y + 2, ASH[0])
					_dot(img, q.x, q.y + 1, steel[0])
					_dot(img, q.x, q.y, steel[2] if s > 7 else steel[1])
			3:  # jiron de bandera
				for y in 9:
					for x in 15:
						if _noise(x * 0.4 + at.x, y * 0.5) > 0.36:
							_dot(img, at.x + x + y / 3, at.y + y, cloth[clampi(int(3.0 * _noise(x * 0.35 - y * 0.3, at.y)), 0, 2)])


# ------------------------------------------------------------- roca del borde
func _bank(file: String, mossy: bool) -> void:
	const N := 192
	var img := Image.create_empty(N, N, false, Image.FORMAT_RGB8)
	var rock := [Color8(13, 9, 17), Color8(21, 15, 25), Color8(32, 24, 35), Color8(45, 34, 45), Color8(60, 46, 55), Color8(79, 62, 66)]
	if mossy:
		rock = [Color8(12, 13, 20), Color8(19, 21, 29), Color8(29, 32, 40), Color8(41, 45, 50), Color8(56, 60, 62), Color8(76, 80, 76)]
	for y in N:
		for x in N:
			var s := _stones(x, y, 24.0, 31, 8)
			var to: Vector2 = s[2]
			var fine := _noise(x * 0.25, y * 0.25, 48)
			var tone: float = 1.5 + 0.11 * (to.x * 0.7 + to.y) + 1.0 * s[1] + 1.0 * (fine - 0.5)
			if s[0] < 2.0:
				tone = 0.0
			elif s[0] < 5.0 and to.x + to.y > 4.0:
				tone += 1.2
			var c: Color = rock[clampi(int(tone), 0, 5)]
			if s[0] > 2.0 and to.y > 1.0 and _noise(x / 16.0, y / 16.0, 12) + 0.35 * fine > (0.68 if mossy else 1.0):
				c = (GRASS if mossy else DRY)[clampi(int(tone * 0.8), 0, 4)]
			img.set_pixel(x, y, c)
	img.save_png(DIR + file + ".png")


# Hierba que cuelga del borde.
func _rim(file: String) -> void:
	var img := Image.create_empty(96, 14, false, Image.FORMAT_RGBA8)
	for x in 96:
		var depth := 4 + int(5.0 * _noise(x / 12.0, 3.0, 8) + 4.0 * _hash(x, 77))
		for y in depth:
			img.set_pixel(x, y, GRASS[0] if y < depth - 6 else GRASS[clampi(y - depth + 5 + int(2.0 * _hash(x, 5)), 0, 4)])
	img.save_png(DIR + file + ".png")
