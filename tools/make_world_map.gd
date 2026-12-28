extends "res://tools/boss_painter.gd"

# Mapa del mundo (tecla M): un pergamino con el paisaje pintado y, en el sitio
# de cada sala de rooms.gd, un dibujo del lugar. Se dibuja a 640x360 y se ve a 2x.
#  - assets/map/scroll.png   pergamino con el terreno, los caminos y los lugares
#    (los de las demas zonas salen de tools/make_zone_maps.gd, que parte de este)
#  - assets/map/secret.png   camino secreto, que solo se pinta al descubrirlo
#  - assets/map/flag.png, fire.png, spirit.png, crow.png, smoke.png, marker.png, purse.png   lo que se mueve
#  - assets/map/puff.png     bolas de nube que tapan lo que no se ha pisado
# Ejecutar: godot --headless --path . --script res://tools/make_world_map.gd

const Rooms := preload("res://mundo/datos/rooms.gd")
# Los mismos que en map_screen.gd, a la mitad.
const CELL := 6.0
const ORIGIN := Vector2(92, 73)
const DIR := "res://assets/map/"
const SIZE := Vector2i(640, 360)
const PAPER := Rect2i(60, 35, 520, 290)

const INK := Color8(38, 22, 30)
const PAPER_TONES: Array[Color] = [Color8(176, 140, 98), Color8(200, 166, 118), Color8(218, 188, 140), Color8(230, 204, 158)]
const EARTH: Array[Color] = [Color8(78, 46, 46), Color8(98, 60, 52), Color8(120, 76, 60), Color8(142, 94, 70), Color8(164, 114, 82)]
const TRODDEN: Array[Color] = [Color8(140, 98, 72), Color8(162, 118, 82), Color8(182, 138, 94), Color8(200, 158, 108), Color8(214, 176, 124)]
const MEADOW: Array[Color] = [Color8(66, 72, 52), Color8(86, 92, 58), Color8(108, 112, 66), Color8(132, 132, 76), Color8(156, 152, 90)]
const ASH: Array[Color] = [Color8(66, 56, 74), Color8(84, 72, 88), Color8(104, 92, 104), Color8(126, 114, 120), Color8(150, 138, 138)]
const MOSS: Array[Color] = [Color8(34, 58, 54), Color8(46, 74, 62), Color8(62, 92, 70), Color8(82, 110, 80), Color8(104, 130, 92)]
const ROCK: Array[Color] = [Color8(44, 40, 62), Color8(62, 58, 84), Color8(86, 82, 110), Color8(116, 112, 138), Color8(152, 148, 168)]
const SNOW := Color8(226, 224, 230)
const ROAD: Array[Color] = [Color8(186, 142, 96), Color8(214, 174, 120), Color8(232, 200, 146)]
const PINE: Array[Color] = [Color8(22, 38, 42), Color8(32, 56, 52), Color8(48, 78, 62), Color8(74, 104, 72)]
const WOOD: Array[Color] = [Color8(54, 34, 36), Color8(86, 56, 48), Color8(124, 84, 62), Color8(164, 120, 84)]
const CHAR: Array[Color] = [Color8(26, 18, 26), Color8(44, 31, 38), Color8(68, 50, 54), Color8(98, 76, 74)]
const STONE: Array[Color] = [Color8(62, 58, 74), Color8(94, 90, 104), Color8(132, 126, 136), Color8(172, 166, 168), Color8(206, 200, 196)]
const ROOF: Array[Color] = [Color8(30, 34, 54), Color8(44, 52, 78), Color8(64, 76, 106), Color8(94, 108, 138)]
const THATCH: Array[Color] = [Color8(84, 56, 40), Color8(120, 84, 52), Color8(156, 116, 68), Color8(190, 150, 90)]
const SHRINE: Array[Color] = [Color8(26, 52, 104), Color8(36, 78, 146), Color8(56, 112, 184), Color8(106, 164, 216)]
const PLASTER := Color8(222, 198, 160)
const PLASTER_DARK := Color8(178, 148, 118)
const WINDOW := Color8(255, 206, 108)
const WINDOW_HOT := Color8(255, 240, 184)
const GOLD: Array[Color] = [Color8(118, 72, 30), Color8(180, 122, 44), Color8(232, 178, 74), Color8(255, 226, 138)]
const RED: Array[Color] = [Color8(98, 20, 32), Color8(144, 32, 38), Color8(188, 46, 46), Color8(222, 84, 64)]
const BONE: Array[Color] = [Color8(136, 118, 110), Color8(182, 166, 148), Color8(216, 204, 182), Color8(240, 232, 212)]
const BLUE: Array[Color] = [Color8(28, 36, 78), Color8(42, 58, 112), Color8(62, 86, 152), Color8(98, 124, 184)]
const TOWER: Array[Color] = [Color8(30, 20, 46), Color8(48, 32, 68), Color8(72, 48, 96), Color8(108, 76, 130)]
const STEEL := Color8(206, 214, 224)
const STEEL_DARK := Color8(128, 136, 156)
const VOID: Array[Color] = [Color8(14, 9, 20), Color8(26, 17, 32), Color8(44, 28, 42), Color8(70, 44, 52)]
const FLAME: Array[Color] = [Color8(168, 44, 36), Color8(232, 98, 42), Color8(252, 168, 66), Color8(255, 232, 144)]
const SPIRIT: Array[Color] = [Color8(38, 104, 206), Color8(70, 168, 244), Color8(150, 224, 255), Color8(240, 252, 255)]

var _map: Image
var _things: Array = []  # [y de los pies, dibujar]
var _rooms := {}  # id -> Rect2 en pixeles del dibujo
var _roads: Array = []  # curvas que ya se han trazado
var _ok := true


func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DIR))
	outline = INK
	line = INK
	for id in Rooms.SALAS["campo"]:
		var r: Rect2 = Rooms.ROOMS[id]["map"]
		_rooms[id] = Rect2(ORIGIN + r.position * CELL, r.size * CELL)
	_scroll()
	_secret()
	_strip("flag", Vector2i(44, 64), range(7), _draw_flag)
	_strip("fire", Vector2i(14, 18), range(6), func(f) -> void: _draw_fire(f / 6.0, FLAME))
	_strip("spirit", Vector2i(7, 9), range(6), func(f) -> void: _draw_fire(f / 6.0, SPIRIT, 0.45))
	_strip("crow", Vector2i(18, 11), range(4), _draw_crow)
	_strip("smoke", Vector2i(18, 40), range(8), func(f) -> void: _draw_smoke(f / 8.0))
	_strip("marker", Vector2i(26, 32), range(2), _draw_marker)
	_strip("purse", Vector2i(18, 18), [0], func(_f) -> void: _draw_purse())
	_strip("puff", Vector2i(44, 44), range(3), _draw_puff)
	quit(0 if _ok else 1)


func _strip(file: String, size: Vector2i, frames: Array, draw: Callable) -> void:
	cell = size
	_ok = _write_sheet(DIR + file + ".png", frames, frames.size(), draw) and _ok


func _save(img: Image, file: String) -> void:
	var err := img.save_png(DIR + file)
	_ok = err == OK and _ok
	print("%s: %s" % [file, error_string(err)])


# ------------------------------------------------------------------- atajos
func _dot(x: int, y: int, c: Color) -> void:
	if _inside(Vector2i(x, y)):
		_put(Vector2i(x, y), c)


func _rect(x: int, y: int, w: int, h: int, c: Color) -> void:
	for j in h:
		for i in w:
			_dot(x + i, y + j, c)


func _seg(a: Vector2, b: Vector2, c: Color, width := 1) -> void:
	var n := maxi(1, ceili(maxf(absf(b.x - a.x), absf(b.y - a.y))))
	for i in n + 1:
		var q := Vector2i(a.lerp(b, float(i) / n).round())
		for k in width:
			_dot(q.x + k, q.y, c)


func _shape(pts: Array, ramp: Array[Color], bevel := 3.0, grain := 0.0) -> void:
	_paint(_poly(PackedVector2Array(pts)), ramp, bevel, grain)


func _limb(a: Vector2, b: Vector2, ra: float, rb: float, ramp: Array[Color], grain := 0.0) -> void:
	_paint(_cones([[a, b, ra, rb]], 0.0, 0.0), ramp, maxf(ra, rb), grain)


func _fbm(x: float, y: float) -> float:
	return _noise(x, y) * 0.55 + _noise(x * 2.1 + 37.0, y * 2.1) * 0.29 + _noise(x * 4.3, y * 4.3 + 91.0) * 0.16


func _tone(ramp: Array[Color], v: float, x: int, y: int) -> Color:
	var level := clampf(v, 0.0, 0.999) * ramp.size()
	var part := level - floorf(level)
	var bump := 1 if part > (0.72 if (x + y) % 2 == 0 else 0.97) else 0
	return ramp[mini(floori(level) + bump, ramp.size() - 1)]


# Coloca un dibujo con los pies en `foot`; se pintan de atras a delante.
func _thing(foot: Vector2, size: Vector2i, draw: Callable, shadow := 0.0, flip := false, order := -1.0) -> void:
	_things.append([foot.y if order < 0.0 else order, func() -> void:
		cell = size
		_clear()
		draw.call()
		_outline()
		if flip:
			_img.flip_x()
		var at := Vector2i(foot.round()) - Vector2i(size.x / 2, size.y - 2)
		if shadow > 0.0:
			_shadow(foot, shadow)
		# Nada se sale del papel.
		var seen := Rect2i(at, size).intersection(PAPER)
		if seen.has_area():
			_map.blend_rect(_img, Rect2i(seen.position - at, seen.size), seen.position)])


func _shadow(foot: Vector2, half: float) -> void:
	for y in range(-ceili(half * 0.35), ceili(half * 0.35) + 1):
		for x in range(-ceili(half), ceili(half * 1.5) + 1):
			var v := Vector2((x - half * 0.2) / (half * 1.2), y / (half * 0.35 + 0.5))
			var q := Vector2i(foot.round()) + Vector2i(x, y)
			if v.length() < 1.0 and PAPER.has_point(q):
				_map.set_pixelv(q, _map.get_pixelv(q).lerp(INK, 0.42))


# Punto dentro de una sala, de 0 a 1.
func _in(id: String, x: float, y: float) -> Vector2:
	var r: Rect2 = _rooms[id]
	return r.position + r.size * Vector2(x, y)


# ----------------------------------------------------------------- pergamino
func _scroll() -> void:
	_map = Image.create_empty(SIZE.x, SIZE.y, false, Image.FORMAT_RGBA8)
	_silk()
	_trace_roads()
	_terrain()
	_places()
	_things.sort_custom(func(a, b) -> bool: return a[0] < b[0])
	for t in _things:
		t[1].call()
	_worn_edge()
	_rollers()
	_save(_map, "scroll.png")


# Tela de seda que enmarca el papel.
func _silk() -> void:
	for y in range(PAPER.position.y - 12, PAPER.end.y + 12):
		for x in range(50, 590):
			var c := BLUE[0]
			var u := posmod(x, 16) - 8
			var v := posmod(y + (8 if (x / 16) % 2 == 0 else 0), 16) - 8
			if absi(u) + absi(v) == 5:
				c = BLUE[1]
			elif absi(u) + absi(v) <= 1:
				c = GOLD[1]
			var out := maxi(PAPER.position.y - y, y - PAPER.end.y + 1)
			if out == 12:
				c = INK
			elif out == 11 or out == 2:
				c = GOLD[1] if out == 2 else GOLD[0]
			elif out == 1:
				c = INK
			_map.set_pixel(x, y, c)


func _rollers() -> void:
	for side in [46, 579]:
		for y in range(12, 348):
			for x in 15:
				var k: float = (x + 0.5) / 15.0
				var cap := y < 22 or y >= 338
				var ramp := GOLD if cap else WOOD
				var c: Color = ramp[clampi(int((1.0 - absf(k - 0.34) * 1.6) * 4.0), 0, 3)]
				if not cap and _noise(x * 0.9, y * 0.08) > 0.68:
					c = ramp[maxi(0, ramp.find(c) - 1)]
				if y in [12, 21, 22, 337, 338, 347] or x == 0 or x == 14:
					c = INK
				if (y in [12, 347]) and (x < 2 or x > 12):
					continue
				_map.set_pixel(side + x, y, c)
		# Sombra del rodillo sobre el papel.
		for y in range(PAPER.position.y, PAPER.end.y):
			for i in 5:
				var x: int = side + 15 + i if side < 320 else side - 1 - i
				_map.set_pixel(x, y, _map.get_pixel(x, y).lerp(INK, 0.4 - i * 0.075))


func _worn_edge() -> void:
	for y in range(PAPER.position.y, PAPER.end.y):
		for x in range(PAPER.position.x, PAPER.end.x):
			var d := minf(minf(x - PAPER.position.x, PAPER.end.x - 1 - x), minf(y - PAPER.position.y, PAPER.end.y - 1 - y))
			var bare := 5.0 + 9.0 * _fbm(x * 0.07 + 5.0, y * 0.07)
			if d < bare:
				_map.set_pixel(x, y, _tone(PAPER_TONES, 0.25 + d * 0.06 + 0.3 * _noise(x * 0.2, y * 0.2), x, y))
			elif d < bare + 1.3:
				_map.set_pixel(x, y, Color8(132, 92, 66))


# ------------------------------------------------------------------- caminos
func _road_points(id: String, exit: Dictionary) -> PackedVector2Array:
	var to: String = exit["to"]
	var back := Rooms.exit_of(to, id)
	var a := _door(id, exit)
	var b := _door(to, back)
	var da: Vector2 = -Rooms.inward(exit["side"])
	var db: Vector2 = -Rooms.inward(back["side"])
	var reach := maxf(8.0, a.distance_to(b) * 0.55)
	var pts := PackedVector2Array()
	# Del centro de una sala al de la otra, pasando por las dos puertas.
	var ca := _in(id, 0.5, 0.62)
	var cb := _in(to, 0.5, 0.62)
	for i in 21:
		pts.append(ca.bezier_interpolate(ca.lerp(a - da * 14.0, 0.5), a - da * 14.0, a, i / 20.0))
	for i in range(1, 25):
		pts.append(a.bezier_interpolate(a + da * reach, b + db * reach, b, i / 24.0))
	for i in range(1, 21):
		pts.append(b.bezier_interpolate(b - db * 14.0, cb.lerp(b - db * 14.0, 0.5), cb, i / 20.0))
	return pts


func _door(id: String, exit: Dictionary) -> Vector2:
	var r: Rect2 = _rooms[id]
	return r.position + r.size * Rooms.exit_point(id, exit) / Rooms.ROOMS[id]["size"]


func _trace_roads() -> void:
	_trace_inner_roads()
	_trace_ways_out()


func _trace_inner_roads() -> void:
	var done := []
	for id in _rooms:
		for exit in Rooms.ROOMS[id]["exits"]:
			var to: String = exit["to"]
			if not _rooms.has(to) or exit.get("secret", false) or Rooms.exit_of(to, id).get("secret", false) or [to, id] in done:
				continue
			done.append([id, to])
			_roads.append(_road_points(id, exit))


func _trace_ways_out() -> void:
	# Hacia el bosque y hacia las Forjas, donde acaba el Campo.
	_way_out("aldea", "e")
	_roads.append(PackedVector2Array([_in("barranco", 0.86, 0.55), _in("barranco", 1.0, 0.5), _in("barranco", 1.2, 0.62)]))


# Camino que se va del pergamino por ese lado de la sala.
func _way_out(id: String, side: String, far := 90.0) -> void:
	for exit in Rooms.ROOMS[id]["exits"]:
		if exit["side"] == side:
			var a := _door(id, exit)
			var out := -Rooms.inward(side)
			var bend := out.orthogonal() * far * 0.12
			_roads.append(PackedVector2Array([_in(id, 0.5, 0.62), a, a + out * far * 0.4 + bend, a + out * far]))


func _road_distance(q: Vector2, roads: Array) -> float:
	var d := 1e6
	for pts in roads:
		for i in pts.size() - 1:
			if absf(q.x - pts[i].x) < 14.0 and absf(q.y - pts[i].y) < 14.0 or pts.size() < 6:
				d = minf(d, q.distance_to(Geometry2D.get_closest_point_to_segment(q, pts[i], pts[i + 1])))
	return d


func _road_color(d: float, x: int, y: int) -> Color:
	var wide := 2.6 + 1.0 * _noise(x * 0.16, y * 0.16 + 70.0)
	if d > wide + 1.0:
		return Color(0, 0, 0, 0)
	if d > wide:
		return Color8(112, 72, 58)
	return ROAD[clampi(int((_noise(x * 0.3, y * 0.5) * 0.7 + 0.45 - d * 0.1) * 3.0), 0, 2)]


func _secret() -> void:
	_map = Image.create_empty(SIZE.x, SIZE.y, false, Image.FORMAT_RGBA8)
	for id in _rooms:
		for exit in Rooms.ROOMS[id]["exits"]:
			if not exit.get("secret", false):
				continue
			var pts := _road_points(id, exit)
			var box := Rect2(pts[0], Vector2.ZERO)
			for p in pts:
				box = box.expand(p)
			var r := Rect2i(box.grow(8.0))
			for y in range(r.position.y, r.end.y):
				for x in range(r.position.x, r.end.x):
					# Pisadas borradas: el camino va a trozos.
					var c := _road_color(_road_distance(Vector2(x, y), [pts]), x, y)
					if c.a > 0.0 and _noise(x * 0.22 + 3.0, y * 0.22) > 0.3:
						_map.set_pixel(x, y, c)
	_save(_map, "secret.png")


# ------------------------------------------------------------------- terreno
# Distancia al claro de una sala (negativa dentro).
func _clearing(id: String, q: Vector2) -> float:
	var r: Rect2 = _rooms[id]
	var v := (q - r.get_center()).abs() - r.size * 0.5 + Vector2(14, 14)
	return Vector2(maxf(v.x, 0.0), maxf(v.y, 0.0)).length() + minf(maxf(v.x, v.y), 0.0) - 14.0


func _height(x: float, y: float) -> float:
	var h := _fbm(x * 0.035 + 11.0, y * 0.05) * 13.0
	# La Colina es una colina de verdad.
	var c := _in("colina", 0.5, 0.6)
	h += 26.0 * maxf(0.0, 1.0 - Vector2((x - c.x) / 48.0, (y - c.y) / 26.0).length_squared())
	return h


func _terrain() -> void:
	var w := PAPER.size.x
	for y in range(PAPER.position.y, PAPER.end.y):
		for x in range(PAPER.position.x, PAPER.end.x):
			var q := Vector2(x, y)
			var wob := (_fbm(x * 0.06, y * 0.06 + 40.0) - 0.5) * 22.0
			var near := 1e6
			var which := ""
			for id in _rooms:
				var d := _clearing(id, q)
				if d < near:
					near = d
					which = id
			var ramp := EARTH
			if x + wob * 1.6 > 446.0 and y < 232 + wob:
				ramp = MEADOW
			elif x + wob * 1.6 > 474.0:
				ramp = MOSS
			elif x + wob < 186.0 and y + wob * 0.6 < 176.0:
				ramp = ASH
			elif y + wob > 292.0:
				ramp = MOSS
			var slope := _height(x - 1, y - 1) - _height(x + 1.5, y + 1.5)
			var v := 0.36 - slope * 0.17 + (_fbm(x * 0.09, y * 0.12 + 9.0) - 0.5) * 0.7
			var edge := near + wob * 0.35
			var c: Color
			if edge < 0.0 and which != "colina":
				# Claro pisado, con su borde.
				var trod := TRODDEN if ramp == EARTH else ramp
				c = _tone(trod, v + (0.12 if ramp == EARTH else 0.24), x, y)
			else:
				c = _tone(ramp, v - 0.06, x, y)
			var chasm := _chasm(q)
			if y < 68:
				c = _sky(x, y)
			elif chasm < 1.5:
				c = _chasm_color(q, chasm)
			else:
				var road := _road_color(_road_distance(q, _roads), x, y)
				if road.a > 0.0:
					c = road
			_map.set_pixel(x, y, c)
	# Matas, piedras y flechas perdidas.
	for i in 900:
		var q := Vector2i(PAPER.position.x + int(_hash(i, 5) * w), PAPER.position.y + int(_hash(i, 6) * PAPER.size.y))
		if q.y < 80 or q.x > PAPER.end.x - 5 or _road_distance(q, _roads) < 5.0 or _chasm(q) < 5.0:
			continue
		var base := _map.get_pixelv(q)
		if i % 5 == 0:
			_map.set_pixelv(q, base.lightened(0.35))
			_map.set_pixelv(q + Vector2i(1, 0), base.lightened(0.2))
			_map.set_pixelv(q + Vector2i(0, 1), base.darkened(0.45))
			_map.set_pixelv(q + Vector2i(1, 1), base.darkened(0.45))
		else:
			for k in 3:
				for j in 2 + (k % 2):
					_map.set_pixelv(q + Vector2i(k * 2 - 2, -j), base.darkened(0.32) if j == 0 else base.lerp(Color8(170, 160, 92), 0.45))


# Atardecer rojo detras de la cordillera, como en la portada.
func _sky(x: int, y: int) -> Color:
	if Vector2(x - 262, (y - 70) * 1.05).length() < 27.0:
		return RED[3] if y < 58 else Color8(236, 112, 72)
	var streak := _noise(x * 0.03, y * 0.4)
	var tones: Array[Color] = [Color8(66, 34, 66), Color8(98, 44, 68), Color8(142, 58, 66), Color8(190, 86, 68), Color8(224, 132, 86)]
	return _tone(tones, (y - 40) / 40.0 + (streak - 0.5) * 0.5, x, y)


# Las dos grietas del Barranco: cruzan la tierra hasta el borde del papel.
func _chasm(q: Vector2) -> float:
	var r: Rect2 = _rooms["barranco"]
	var d := 1e6
	for pit in Rooms.ROOMS["barranco"]["pits"]:
		var cx: float = r.position.x + r.size.x * (pit.get_center().x / 1700.0)
		var half: float = r.size.x * pit.size.x / 1700.0 * 0.5
		var t := clampf((q.y - r.position.y + 14.0) / 16.0, 0.0, 1.0)
		var bend := sin(q.y * 0.09 + cx) * 3.0 + (_noise(q.y * 0.3, cx) - 0.5) * 4.0
		if t > 0.0:
			d = minf(d, absf(q.x - cx - bend) - half * sqrt(t))
	return d


func _chasm_color(q: Vector2, d: float) -> Color:
	if d > 0.0:
		return Color8(196, 150, 108) if int(q.x + q.y) % 5 != 0 else Color8(150, 104, 78)
	var depth := clampf(-d / 5.0, 0.0, 1.0)
	var strata := _noise(q.x * 0.7, q.y * 0.16)
	var wall: Array[Color] = [Color8(14, 9, 20), Color8(34, 21, 36), Color8(66, 40, 48), Color8(104, 66, 60)]
	return wall[clampi(3 - int(depth * 2.7 + strata * 1.2), 0, 3)]


# -------------------------------------------------------------------- lugares
func _places() -> void:
	_backdrop()
	_aldea()
	_puerta()
	_trincheras()
	_colina()
	_carros()
	_barranco()
	_santuario()
	_tumba()
	_pozo()
	_estandarte()


func _free(q: Vector2, gap: float) -> bool:
	for id in _rooms:
		if _clearing(id, q) < gap:
			return false
	return _road_distance(q, _roads) > 7.0 and _chasm(q) > 7.0


func _backdrop() -> void:
	# Cordillera al norte.
	for i in 17:
		var x := 70.0 + i * 31.0 + _hash(i, 60) * 12.0
		var h := 26 + int(_hash(i, 61) * 26.0)
		var y := 74.0 + _hash(i, 62) * 20.0
		if x > 466.0:
			y -= 6.0
		_mountain(Vector2(x, y), h, i)
	# Sierras pequenas entre los lugares.
	for m in [[226, 128, 22], [246, 140, 15], [204, 146, 14], [372, 128, 22], [392, 142, 15], [358, 146, 11], [420, 150, 14],
			[84, 176, 16], [102, 188, 12], [130, 196, 11], [100, 208, 11], [268, 230, 9], [86, 306, 14], [246, 305, 15], [268, 312, 11], [376, 314, 14]]:
		_mountain(Vector2(m[0], m[1]), m[2], m[0])
	# Pinares.
	for i in 420:
		var q := Vector2(PAPER.position.x + 10 + _hash(i, 70) * 500.0, 84.0 + _hash(i, 71) * 232.0)
		var grove := _fbm(q.x * 0.03 + 2.0, q.y * 0.04 + 8.0)
		var want := 0.52
		if q.y > 288.0:
			want = 0.3
		if q.x > 476.0 and q.y > 226.0:
			continue
		if grove > want and _free(q, 6.0):
			_pine(q, 11 + int(_hash(i, 72) * 7.0))
	# Bosque de Seda: bambu alto, en filas para que se distingan las canas.
	for row in 9:
		for col in 11:
			var i := row * 11 + col
			var q := Vector2(474.0 + col * 10.0 + (row % 2) * 5.0 + _hash(i, 80) * 4.0, 264.0 + row * 8.0 + _hash(i, 81) * 4.0)
			if _road_distance(q, _roads) > 5.0 and _chasm(q) > 5.0 and _clearing("barranco", q) > 3.0 and q.x < 582.0:
				_bamboo(q, 27 + int(_hash(i, 82) * 10.0), i)
	for web in [[512, 262, 13.0], [552, 278, 16.0], [505, 304, 14.0], [560, 316, 11.0]]:
		_web(Vector2(web[0], web[1]), web[2])


func _mountain(foot: Vector2, h: int, seed_: int) -> void:
	var half := h * 0.85
	var size := Vector2i(int(half * 2.0) + 6, h + 6)
	_thing(foot, size, func() -> void:
		var cx := size.x / 2.0
		for y in range(1, size.y - 2):
			var t := float(y - 1) / (size.y - 4)
			var l := half * pow(t, 1.15) + (_noise(y * 0.35, seed_ * 7.0) - 0.5) * 5.0 * t
			var r := half * pow(t, 0.95) + (_noise(y * 0.35, seed_ * 7.0 + 30.0) - 0.5) * 5.0 * t
			# Arista que serpentea y separa la cara con luz de la de sombra.
			var ridge := cx + (_noise(y * 0.18, seed_ * 3.0) - 0.5) * 9.0 * t
			for x in range(int(cx - l), int(cx + r) + 1):
				if y > size.y - 3 - h * 0.16 * pow(absf(x - cx) / half, 2.0) - 2.0 * _noise(x * 0.4, seed_):
					continue
				var fold := _noise((x - cx) * 0.42 / (0.4 + t) + seed_, y * 0.1)
				var v := (0.72 if x < ridge else 0.24) + (fold - 0.5) * 0.7 - t * 0.12
				var c := ROCK[clampi(int(v * 5.0), 0, 4)]
				if h > 20 and t < 0.34 + (fold - 0.5) * 0.5:
					c = SNOW if x < ridge else Color8(164, 166, 192)
				# La falda se funde con el bosque.
				if t > 0.82 and (x + y) % 2 == 0:
					c = PINE[2]
				_dot(x, y, c))


func _pine(foot: Vector2, h: int) -> void:
	var size := Vector2i(h + 3 | 1, h + 4)
	_thing(foot, size, func() -> void:
		var cx := size.x / 2
		_rect(cx, h - 1, 1, 3, WOOD[1])
		for y in range(1, h):
			var t := float(y) / h
			var wide := int(t * h * 0.36 * (0.62 + 0.38 * fmod(t * 3.0, 1.0)) + 0.6)
			for x in range(-wide, wide + 1):
				var k := 2 if x < 0 else 1
				if x < -wide / 2 and int(t * 3.0) != int((t + 0.12) * 3.0):
					k = 3
				if x > wide / 2:
					k = 0
				_dot(cx + x, y, PINE[k]), h * 0.32)


func _bamboo(foot: Vector2, h: int, i: int) -> void:
	_thing(foot, Vector2i(21, h + 4), func() -> void:
		var lean := (_hash(i, 90) - 0.5) * 5.0
		var cane: Array[Color] = [Color8(58, 92, 66), Color8(112, 148, 88), Color8(164, 188, 112)]
		for y in range(9, h + 2):
			var x := roundi(10 + lean * (1.0 - float(y) / h))
			_dot(x, y, cane[2] if y % 7 else cane[0])
			_dot(x + 1, y, cane[1] if y % 7 else cane[0])
		# Copa: hojas en racimo, claras arriba a la izquierda.
		for y in range(1, 15):
			for x in range(1, 20):
				var v := Vector2((x - 10 - lean) / 7.5, (y - 7.5) / 6.5)
				var leaf := _noise(x * 0.55 + i * 3.0, y * 0.4 + x * 0.2)
				if v.length() + (leaf - 0.5) * 0.9 < 0.85:
					_dot(x, y, MOSS[clampi(int((leaf * 0.9 - (v.x + v.y) * 0.35 + 0.15) * 5.0), 0, 4)]), 5.0)


# Telarana en el hueco entre las canas.
func _web(at: Vector2, radius: float) -> void:
	var half := int(radius) + 3
	_thing(at + Vector2(0, radius), Vector2i(half * 2, half * 2), func() -> void:
		var c := Vector2(half, half)
		for y in half * 2:
			for x in half * 2:
				if Vector2(x - half, y - half).length() < radius * 0.86:
					_dot(x, y, Color8(30, 40, 50))
		for ring: float in [0.36, 0.64, 0.9]:
			for a in 8:
				var p := c + Vector2.from_angle(a * TAU / 8.0 + 0.2) * radius * ring
				var n := c + Vector2.from_angle((a + 1) * TAU / 8.0 + 0.2) * radius * ring
				var mid := p.lerp(n, 0.5).lerp(c, 0.14)
				_seg(p, mid, BONE[2])
				_seg(mid, n, BONE[2])
		for a in 8:
			_seg(c, c + Vector2.from_angle(a * TAU / 8.0 + 0.2) * radius, BONE[3])
		_rect(half - 1, half - 1, 3, 4, RED[1])
		_dot(half, half, RED[3]), 0.0, false, at.y + radius + 14.0)


func _lantern(foot: Vector2, blue := false) -> void:
	_thing(foot, Vector2i(11, 17), func() -> void:
		_rect(3, 13, 5, 2, STONE[1])
		_rect(5, 9, 1, 4, STONE[2])
		_rect(3, 5, 5, 4, SPIRIT[1] if blue else FLAME[2])
		_rect(4, 6, 3, 2, SPIRIT[3] if blue else WINDOW_HOT)
		_rect(2, 4, 7, 1, STONE[1])
		_rect(3, 3, 5, 1, STONE[3])
		_dot(5, 2, STONE[3]), 4.0)


func _banner(foot: Vector2, ramp: Array[Color], h := 24, flip := false) -> void:
	_thing(foot, Vector2i(18, h + 4), func() -> void:
		_seg(Vector2(4, 2), Vector2(4, h + 1), WOOD[2])
		_seg(Vector2(3, 3), Vector2(14, 3), WOOD[2])
		for y in range(4, h - 5):
			for x in range(5, 14):
				var fray := h - 9 + int(_hash(x, h) * 5.0) - (x % 3)
				if y > fray:
					continue
				var k := 2 + (1 if x < 8 and y < 9 else 0) - (1 if x > 10 or (x + y) % 7 == 0 else 0)
				_dot(x + (1 if y > h / 2 else 0), y, ramp[k])
		var mark := RED[2] if ramp == BONE else BONE[3]
		_rect(8, 8, 3, 1, mark)
		_rect(7, 9, 1, 2, mark)
		_rect(11, 9, 1, 2, mark)
		_rect(8, 11, 3, 1, mark), 4.0, flip)


func _swords(foot: Vector2, seed_: int) -> void:
	_thing(foot, Vector2i(17, 15), func() -> void:
		for k in 1 + seed_ % 3:
			var x := 4 + k * 4
			var lean := (_hash(seed_, k) - 0.5) * 6.0
			_seg(Vector2(x, 12), Vector2(x + lean * 0.7, 5), STEEL if k % 2 == 0 else STEEL_DARK)
			_seg(Vector2(x + lean * 0.7 - 1, 5), Vector2(x + lean * 0.7 + 1, 5), GOLD[2])
			_seg(Vector2(x + lean * 0.7, 4), Vector2(x + lean, 2), RED[1]), 3.0)


func _house(foot: Vector2, thatch: bool, flip := false) -> void:
	_thing(foot, Vector2i(42, 34), func() -> void:
		_rect(6, 19, 30, 11, PLASTER)
		_rect(26, 19, 10, 11, PLASTER_DARK)
		_rect(6, 19, 30, 2, Color8(120, 88, 74))
		_rect(5, 30, 32, 1, STONE[1])
		for x in [6, 15, 25, 35]:
			_rect(x, 19, 1, 11, WOOD[1])
		_rect(8, 23, 6, 4, WINDOW)
		_rect(10, 23, 1, 4, WOOD[1])
		_rect(27, 23, 7, 4, WINDOW)
		_rect(30, 23, 1, 4, WOOD[1])
		_rect(17, 22, 7, 8, FLAME[2])
		_rect(18, 24, 5, 6, WINDOW_HOT)
		_rect(17, 21, 7, 3, RED[2] if thatch else BLUE[2])
		var ramp := THATCH if thatch else ROOF
		for y in range(4, 20):
			var t := (y - 4) / 15.0
			var half := 9.0 + 10.0 * pow(t, 1.5) + (2.0 if y > 17 else 0.0)
			for x in range(int(21 - half), int(21 + half) + 1):
				var k := 2 - int(t * 1.4)
				if x > 21 + half * 0.55:
					k -= 1
				if posmod(x + int((x - 21) * t * 0.4), 3) == 0:
					k -= 1
				if y == 4 or y == 5:
					k = 3
				if y == 19:
					k = 0
				_dot(x, y, ramp[clampi(k, 0, 3)])
		_rect(10, 3, 23, 1, ramp[1])
		_dot(9, 2, ramp[2])
		_dot(33, 2, ramp[2]), 17.0, flip)


func _tower(foot: Vector2) -> void:
	# Penasco.
	_thing(foot, Vector2i(100, 40), func() -> void:
		_shape([Vector2(4, 37), Vector2(10, 24), Vector2(20, 20), Vector2(26, 11), Vector2(74, 11), Vector2(82, 21), Vector2(92, 26), Vector2(97, 37)], ROCK, 9.0, 0.35)
		for k in 9:
			_seg(Vector2(42 + k / 2, 37 - k * 3), Vector2(56 - k / 2, 37 - k * 3), STONE[3])
			_seg(Vector2(42 + k / 2, 38 - k * 3), Vector2(56 - k / 2, 38 - k * 3), STONE[0]))
	_thing(foot + Vector2(0, 0.5), Vector2i(76, 134), func() -> void:
		var y := 107
		var half := 25.0
		for floor_ in 6:
			var h := 9 - floor_ / 3
			var w := int(half - 7.0)
			for j in h:
				for x in range(-w, w + 1):
					var c := TOWER[2] if x < w * 0.35 else TOWER[1]
					if posmod(x, 7) == 0:
						c = TOWER[0]
					_dot(38 + x, y - j, c)
			for x in range(-w + 3, w - 1, 7):
				_rect(38 + x, y - h + 3, 3, 3, FLAME[2] if _hash(x, floor_) > 0.3 else TOWER[0])
			if floor_ == 0:
				_rect(34, y - 7, 9, 8, VOID[0])
				_rect(35, y - 6, 7, 7, RED[1])
				_rect(37, y - 4, 3, 5, FLAME[3])
			y -= h
			# Tejado con las puntas levantadas.
			for j in 6:
				var t := j / 5.0
				var reach := half * (0.52 + 0.48 * pow(t, 0.8))
				for x in range(-int(reach), int(reach) + 1):
					var lift := int(3.0 * pow(absf(x) / half, 5.0))
					var k := 3 if j == 0 else (2 if x < 0 else 1)
					if posmod(x, 4) == 0 and j > 0:
						k -= 1
					if j == 5:
						k = 0
					_dot(38 + x, y - 5 + j - lift, [TOWER[0], RED[0], RED[1], RED[3]][clampi(k, 0, 3)])
			y -= 6
			half -= 3.0
		_seg(Vector2(38, y + 1), Vector2(38, y - 10), GOLD[2])
		for k in 3:
			_rect(36, y - 2 - k * 3, 5, 1, GOLD[1 + k % 2]))


func _aldea() -> void:
	_tower(_in("aldea", 0.8, 0.1))
	for h in [[0.17, 0.32, true, false], [0.45, 0.28, false, false], [0.86, 1.0, false, true], [0.2, 0.98, true, true]]:
		_house(_in("aldea", h[0], h[1]), h[2], h[3])
	_thing(_in("aldea", 0.66, 0.44), Vector2i(17, 18), func() -> void:
		_rect(3, 10, 11, 5, STONE[2])
		_rect(3, 10, 11, 1, STONE[4])
		_rect(5, 11, 7, 1, VOID[0])
		_rect(3, 5, 1, 5, WOOD[2])
		_rect(13, 5, 1, 5, WOOD[2])
		_shape([Vector2(1, 6), Vector2(8, 1), Vector2(16, 6)], ROOF, 2.0), 7.0)
	_shrine(_in("aldea", 0.56, 0.86))
	for l in [[0.04, 0.55], [0.31, 0.5], [0.43, 0.98], [0.74, 0.56], [0.97, 0.5]]:
		_lantern(_in("aldea", l[0], l[1]))
	for p in [[1.05, 0.4], [1.1, 0.8]]:
		_pine(_in("aldea", p[0], p[1]), 15)


func _shrine(foot: Vector2, big := false) -> void:
	var s := Vector2i(36, 40) if big else Vector2i(24, 28)
	_thing(foot, s, func() -> void:
		var cx := s.x / 2
		var b := s.y - 4
		var w := 13 if big else 8
		_rect(cx - w, b, w * 2 + 1, 2, STONE[1])
		_rect(cx - w + 1, b - 2, w * 2 - 1, 2, STONE[3])
		_rect(cx - w + 2, b - (17 if big else 11), 1 + int(big), 15 if big else 9, WOOD[2])
		_rect(cx + w - 2 - int(big), b - (17 if big else 11), 1 + int(big), 15 if big else 9, WOOD[1])
		# Jizo con babero rojo.
		_limb(Vector2(cx, b - 5), Vector2(cx, b - 6), 3.4 if big else 2.4, 2.6 if big else 2.0, STONE)
		_limb(Vector2(cx, b - (11 if big else 8)), Vector2(cx, b - (11 if big else 8)), 2.8 if big else 1.8, 2.8 if big else 1.8, STONE)
		_rect(cx - 2, b - (8 if big else 6), 5, 2, RED[2])
		var top := b - (18 if big else 12)
		var rh := 10 if big else 7
		for y in rh:
			var t := float(y) / (rh - 1)
			var half := int((w + 3) * pow(t, 1.3) + 1.0)
			for x in range(-half, half + 1):
				var k := 3 if y < 2 else (2 if x < half * 0.2 else 1)
				if y == rh - 1:
					k = 0
				elif posmod(x, 3) == 0:
					k -= 1
				_dot(cx + x, top - rh + 2 + y, SHRINE[clampi(k, 0, 3)])
		_rect(cx, top - rh - 1, 1, 3, GOLD[2]), 13.0 if big else 8.0)


func _palisade(foot: Vector2, n := 5) -> void:
	_thing(foot, Vector2i(n * 4 + 5, 22), func() -> void:
		for i in n:
			var h := 13 + int(_hash(i, int(foot.x)) * 5.0)
			_rect(2 + i * 4, 20 - h, 4, h, WOOD[1])
			_rect(2 + i * 4, 20 - h, 2, h, WOOD[2])
			_dot(3 + i * 4, 19 - h, WOOD[3])
			_dot(4 + i * 4, 19 - h, WOOD[1])
		_rect(2, 12, n * 4, 1, WOOD[0])
		_rect(2, 17, n * 4, 1, WOOD[0]), n * 2.2)


func _puerta() -> void:
	# Portico vencido: un poste en pie, el dintel caido sobre el otro.
	_palisade(_in("puerta", 0.36, 0.2), 4)
	_palisade(_in("puerta", 0.7, 0.18), 6)
	_palisade(_in("puerta", 0.4, 0.98), 3)
	_thing(_in("puerta", 0.52, 0.52), Vector2i(58, 48), func() -> void:
		_limb(Vector2(14, 44), Vector2(14, 12), 2.8, 2.4, RED)
		_limb(Vector2(46, 44), Vector2(43, 28), 2.8, 2.2, RED)
		_rect(11, 41, 7, 4, STONE[2])
		_rect(43, 41, 7, 4, STONE[1])
		_seg(Vector2(41, 26), Vector2(45, 29), WOOD[3], 2)
		_shape([Vector2(4, 8), Vector2(7, 4), Vector2(53, 28), Vector2(51, 34)], ROOF, 3.0)
		_shape([Vector2(8, 13), Vector2(9, 10), Vector2(49, 34), Vector2(47, 37)], RED, 2.0)
		_shape([Vector2(22, 17), Vector2(32, 22), Vector2(29, 30), Vector2(19, 25)], WOOD, 2.0)
		_seg(Vector2(23, 21), Vector2(28, 24), GOLD[2])
		_seg(Vector2(22, 24), Vector2(27, 27), GOLD[2]), 20.0)
	_banner(_in("puerta", 0.13, 0.5), RED, 26)
	_swords(_in("puerta", 0.22, 0.84), 5)
	_swords(_in("puerta", 0.84, 0.86), 3)


func _barricade(foot: Vector2) -> void:
	_thing(foot, Vector2i(30, 17), func() -> void:
		_limb(Vector2(3, 10), Vector2(27, 9), 1.2, 1.2, WOOD)
		for i in 4:
			_seg(Vector2(3 + i * 6, 14), Vector2(9 + i * 6, 2), WOOD[3], 2)
			_seg(Vector2(9 + i * 6, 14), Vector2(4 + i * 6, 3), WOOD[1], 2), 13.0)


func _pit(center: Vector2, half: Vector2, spikes: bool, seed_: int) -> void:
	# Se cava en el terreno, antes que nada: por eso va con y = 0.
	_things.append([-1.0, func() -> void:
		for y in range(int(center.y - half.y) - 3, int(center.y + half.y) + 4):
			for x in range(int(center.x - half.x) - 3, int(center.x + half.x) + 4):
				var v := (Vector2(x, y) - center) / half
				var d := pow(pow(absf(v.x), 3.0) + pow(absf(v.y), 3.0), 1.0 / 3.0) + (_noise(x * 0.3, y * 0.3 + seed_) - 0.5) * 0.3
				if d < 1.0:
					var wall := (y - (center.y - half.y)) / 7.0 + (_noise(x * 0.5, y * 0.2) - 0.5) * 0.7
					_map.set_pixel(x, y, VOID[clampi(3 - int(wall * 2.6), 0, 3)])
				elif d < 1.0 + 1.7 / half.y:
					_map.set_pixel(x, y, Color8(228, 192, 140) if v.y > 0.0 else Color8(110, 72, 58))])
	if not spikes:
		return
	for i in int(half.x / 3.0):
		var x := center.x - half.x + 5.0 + i * 6.0
		var y := center.y + half.y * (0.25 + 0.5 * _hash(i, seed_))
		if x < center.x + half.x - 3.0:
			_thing(Vector2(x, y), Vector2i(7, 15), func() -> void:
				_seg(Vector2(3, 12), Vector2(3, 5), WOOD[3])
				_seg(Vector2(3, 4), Vector2(3, 1), STEEL))


func _trincheras() -> void:
	var size: Vector2 = Rooms.ROOMS["trincheras"]["size"]
	var k: Vector2 = _rooms["trincheras"].size / size
	var i := 0
	for pit in Rooms.ROOMS["trincheras"]["pits"]:
		_pit(_rooms["trincheras"].position + pit.get_center() * k, pit.size * k * 0.5 + Vector2(1.5, 2.5), true, i)
		i += 1
	_banner(_in("trincheras", 0.42, 0.52), RED, 28)
	_banner(_in("trincheras", 0.8, 0.36), BLUE, 28)
	_banner(_in("trincheras", 0.1, 0.76), RED, 22, true)
	_barricade(_in("trincheras", 0.42, 0.18))
	_barricade(_in("trincheras", 0.7, 0.62))
	_swords(_in("trincheras", 0.58, 0.5), 2)
	_swords(_in("trincheras", 0.92, 0.4), 4)
	_swords(_in("trincheras", 0.2, 0.96), 5)


func _dead_tree(foot: Vector2, big := false) -> void:
	var k := 1.0 if big else 0.62
	_thing(foot, Vector2i(Vector2(56, 56) * k), func() -> void:
		var bark := CHAR
		var b := Vector2(27, 53) * k
		_limb(b, Vector2(29, 34) * k, 4.2 * k, 2.8 * k, bark)
		_limb(b, b + Vector2(-8, 1) * k, 2.2 * k, 0.8, bark)
		_limb(b, b + Vector2(8, 1) * k, 2.2 * k, 0.8, bark)
		for limb in [[29, 34, 18, 20, 2.4], [18, 20, 6, 15, 1.5], [18, 20, 17, 5, 1.4], [29, 34, 37, 18, 2.2], [37, 18, 50, 12, 1.4],
				[37, 18, 34, 4, 1.3], [12, 17, 5, 25, 0.9], [44, 15, 51, 21, 0.9], [18, 12, 24, 4, 0.9], [36, 11, 43, 4, 0.9]]:
			_limb(Vector2(limb[0], limb[1]) * k, Vector2(limb[2], limb[3]) * k, maxf(0.8, limb[4] * k), 0.7, bark), 11.0 * k)


func _grave(foot: Vector2, kind := 0) -> void:
	_thing(foot, Vector2i(13, 18), func() -> void:
		_rect(2, 14, 9, 2, STONE[1])
		_rect(4, 4, 5, 10, STONE[2])
		_rect(4, 4, 2, 10, STONE[3])
		_rect(5, 3, 3, 1, STONE[4])
		_rect(7, 7, 1, 4 - kind, STONE[0]), 5.0)


func _colina() -> void:
	# El cerro, con dos escalones de roca, detras de todo lo que lleva encima.
	_thing(_in("colina", 0.52, 1.08), Vector2i(108, 58), func() -> void:
		var c := Vector2(54, 55)
		for level in [[52.0, 50.0, 0.0], [38.0, 40.0, 10.0], [23.0, 27.0, 22.0]]:
			for y in range(1, 56):
				for x in range(1, 107):
					var side: float = (x - c.x) / level[0]
					# El borde de cada escalon se curva hacia quien mira.
					var brow: float = c.y - level[2] + 5.0 * (1.0 - side * side) - 5.0
					var v := Vector2(side, (y - brow) / (level[1] - level[2]))
					var rough := (_noise(x * 0.09 + level[0], y * 0.09) - 0.5) * 0.2
					if y > brow and level[2] > 0.0 and y < brow + 5.0 + 3.0 * _noise(x * 0.4, level[0]) and absf(side) < 0.96:
						# Corte de roca bajo el escalon.
						_dot(x, y, ROCK[clampi(int((0.62 - side * 0.45 + (_noise(x * 0.6, y * 0.25) - 0.5)) * 4.0), 0, 4)])
					elif v.y <= 0.0 and v.length() + rough < 1.0:
						var lit := 0.52 - v.x * 0.34 - v.y * 0.2 + (_fbm(x * 0.16, y * 0.2 + level[0]) - 0.5) * 0.8
						_dot(x, y, _tone(TRODDEN if level[2] > 20.0 else EARTH, lit, x, y)), 0.0, false, 99.0)
	_dead_tree(_in("colina", 0.46, 0.5), true)
	_dead_tree(_in("colina", 1.0, 0.75))
	for g in [[0.24, 0.6, 0], [0.32, 0.84, 1], [0.66, 0.74, 0], [0.79, 0.62, 1], [0.62, 0.44, 1]]:
		_grave(_in("colina", g[0], g[1]), g[2])
	_banner(_in("colina", 0.08, 0.62), BONE, 24)
	_swords(_in("colina", 0.48, 0.8), 4)


func _cart(foot: Vector2, flip: bool) -> void:
	_thing(foot, Vector2i(48, 32), func() -> void:
		_shape([Vector2(5, 10), Vector2(38, 14), Vector2(36, 24), Vector2(9, 22)], CHAR, 3.0, 0.5)
		for x in [12, 18, 24, 30]:
			_seg(Vector2(x, 12), Vector2(x, 21), CHAR[0])
		_seg(Vector2(6, 11), Vector2(37, 15), CHAR[3])
		_seg(Vector2(37, 17), Vector2(45, 26), WOOD[1], 2)
		_shape([Vector2(12, 11), Vector2(15, 4), Vector2(23, 3), Vector2(26, 13)], BONE, 3.0, 0.4)
		_seg(Vector2(20, 5), Vector2(23, 12), CHAR[1], 2)
		for c in [[14, 23], [31, 25]]:
			for a in 40:
				var v := Vector2.from_angle(a * TAU / 40.0)
				_dot(roundi(c[0] + v.x * 5.2), roundi(c[1] + v.y * 5.2), WOOD[2] if v.y < 0.0 else WOOD[0])
			for a in 4:
				var v := Vector2.from_angle(a * PI / 4.0) * 4.5
				_seg(Vector2(c[0], c[1]) - v, Vector2(c[0], c[1]) + v, WOOD[1])
			_dot(c[0], c[1], GOLD[2]), 19.0, flip)


func _carros() -> void:
	# Tierra quemada.
	_things.append([-1.0, func() -> void:
		for c in [_in("carros", 0.24, 0.32), _in("carros", 0.76, 0.76)]:
			for y in range(-15, 16):
				for x in range(-30, 31):
					var q := Vector2i(c) + Vector2i(x, y)
					var d := Vector2(x / 30.0, y / 15.0).length() + (_noise(q.x * 0.2, q.y * 0.3) - 0.5) * 0.8
					if d < 0.72 or d < 0.95 and (x + y) % 2 == 0:
						_map.set_pixelv(q, _map.get_pixelv(q).lerp(CHAR[1], 0.6))])
	_cart(_in("carros", 0.24, 0.42), false)
	_cart(_in("carros", 0.76, 0.86), true)
	_thing(_in("carros", 0.7, 0.3), Vector2i(28, 24), func() -> void:
		# Rueda suelta y tablones.
		for a in 60:
			var v := Vector2.from_angle(a * TAU / 60.0)
			_dot(roundi(12 + v.x * 8.0), roundi(12 + v.y * 8.0), WOOD[3] if v.y < 0.2 else WOOD[1])
			_dot(roundi(12 + v.x * 7.0), roundi(12 + v.y * 7.0), WOOD[1])
		for a in 4:
			var v := Vector2.from_angle(a * PI / 4.0 + 0.2) * 7.0
			_seg(Vector2(12, 12) - v, Vector2(12, 12) + v, WOOD[2])
		_rect(11, 11, 3, 3, GOLD[1])
		_seg(Vector2(6, 21), Vector2(25, 18), CHAR[2], 2), 11.0)
	_banner(_in("carros", 0.5, 0.36), RED, 24)
	_swords(_in("carros", 0.42, 0.84), 2)
	_swords(_in("carros", 0.94, 0.4), 5)
	_barricade(_in("carros", 0.14, 0.92))


func _barranco() -> void:
	var r: Rect2 = _rooms["barranco"]
	# Puente roto: tablas colgando a cada lado de las grietas.
	for h in Rooms.ROOMS["barranco"]["hooks"]:
		var foot: Vector2 = r.position + r.size * h / Rooms.ROOMS["barranco"]["size"]
		var right: bool = h.x in [430.0, 960.0]
		_thing(foot + Vector2(1, 2), Vector2i(25, 28), func() -> void:
			_limb(Vector2(12, 24), Vector2(12, 7), 1.8, 1.5, WOOD)
			for a in 16:
				var v := Vector2.from_angle(a * TAU / 16.0) * 2.4
				_dot(roundi(12 + v.x), roundi(5 + v.y), GOLD[3] if v.y < 0 else GOLD[2])
			_seg(Vector2(13, 13), Vector2(17, 18), BONE[2])
			_seg(Vector2(17, 18), Vector2(20, 26), BONE[1])
			for k in 3:
				_rect(15 + k, 18 + k * 3, 4, 1, WOOD[3]), 0.0, not right)
	_dead_tree(_in("barranco", 0.1, 0.96))
	_dead_tree(_in("barranco", 0.55, 0.32))
	_banner(_in("barranco", 0.13, 0.36), BLUE, 24)
	_swords(_in("barranco", 0.54, 0.92), 4)
	# Hilos blancos que cierran el paso al bosque.
	_web(_in("barranco", 1.07, 0.42), 14.0)


func _santuario() -> void:
	# Losas alrededor del templete.
	_things.append([-1.0, func() -> void:
		var c := _in("santuario", 0.5, 0.52)
		for y in range(-13, 14):
			for x in range(-25, 26):
				var q := Vector2i(c) + Vector2i(x, y)
				if Vector2(x / 25.0, y / 13.0).length() + (_noise(q.x * 0.3, q.y * 0.3) - 0.5) * 0.24 < 0.92:
					var joint := posmod(q.y, 5) == 0 or posmod(q.x + (4 if posmod(q.y, 10) < 5 else 0), 9) == 0
					_map.set_pixelv(q, STONE[1] if joint else STONE[2 + int(_hash(q.x / 9, q.y / 5) * 2.0)])])
	_shrine(_in("santuario", 0.5, 0.66), true)
	for l in [[0.2, 0.52], [0.8, 0.52], [0.26, 0.92], [0.74, 0.92]]:
		_lantern(_in("santuario", l[0], l[1]), true)
	_banner(_in("santuario", 0.06, 0.44), BONE, 26)
	_banner(_in("santuario", 0.95, 0.4), BONE, 26, true)


func _tumba() -> void:
	for w in [[0.16, 0.3], [0.16, 0.56], [0.16, 0.8], [0.84, 0.3], [0.84, 0.8]]:
		_thing(_in("tumba", w[0], w[1]), Vector2i(14, 18), func() -> void:
			_rect(2, 4, 10, 12, STONE[1])
			for j in 4:
				for i in 2:
					_rect(2 + i * 5 + (j % 2), 4 + j * 3, 4, 2, STONE[2 + (i + j) % 2]), 6.0)
	_thing(_in("tumba", 0.5, 0.62), Vector2i(40, 40), func() -> void:
		# Tumulo, lapida y el sombrero verde.
		_shape([Vector2(3, 37), Vector2(8, 30), Vector2(20, 27), Vector2(32, 30), Vector2(37, 37)], ASH, 5.0, 0.4)
		_shape([Vector2(13, 34), Vector2(13, 15), Vector2(27, 15), Vector2(27, 34)], STONE, 3.0, 0.2)
		_seg(Vector2(17, 22), Vector2(23, 22), STONE[0])
		_seg(Vector2(20, 20), Vector2(20, 29), STONE[0])
		var hat: Array[Color] = [Color8(20, 48, 42), Color8(30, 72, 58), Color8(48, 100, 76), Color8(84, 142, 104)]
		_shape([Vector2(5, 16), Vector2(20, 5), Vector2(35, 16), Vector2(20, 18)], hat, 4.0)
		_seg(Vector2(9, 17), Vector2(9, 23), BONE[3])
		_seg(Vector2(31, 17), Vector2(31, 21), BONE[3]), 16.0)
	_banner(_in("tumba", 0.3, 0.28), BLUE, 24)
	_banner(_in("tumba", 0.72, 0.28), BLUE, 24, true)
	for s in [[0.3, 0.72, 1], [0.7, 0.7, 4], [0.4, 0.94, 2], [0.64, 0.96, 3]]:
		_swords(_in("tumba", s[0], s[1]), s[2])


func _pozo() -> void:
	_pit(_in("pozo", 0.52, 0.5), Vector2(24, 13), false, 40)
	for i in 15:
		var a := i * 2.4
		var q := _in("pozo", 0.52, 0.56) + Vector2(cos(a) * 18.0 * sqrt((i + 1) / 15.0), sin(a) * 7.0 * sqrt((i + 1) / 15.0))
		_thing(q, Vector2i(9, 27), func() -> void:
			var lean := (_hash(i, 33) - 0.5) * 3.0
			_seg(Vector2(4, 24), Vector2(4 + lean, 7), WOOD[3])
			_seg(Vector2(4 + lean, 7), Vector2(4 + lean, 2), STEEL)
			_dot(roundi(3 + lean), 5, STEEL_DARK)
			_dot(roundi(5 + lean), 5, STEEL_DARK))
	for q in [[0.1, 0.42], [0.12, 0.92]]:
		_banner(_in("pozo", q[0], q[1]), RED, 24)
	_banner(_in("pozo", 0.84, 0.94), BLUE, 22)
	_dead_tree(_in("pozo", 0.9, 0.4))
	_swords(_in("pozo", 0.3, 0.98), 3)
	_barricade(_in("pozo", 0.5, 1.0))


func _estandarte() -> void:
	# Pedestal: el estandarte gigante lo mueve map_screen.gd.
	_thing(_in("estandarte", 0.5, 0.66), Vector2i(46, 20), func() -> void:
		_shape([Vector2(3, 17), Vector2(8, 9), Vector2(38, 9), Vector2(43, 17)], STONE, 4.0, 0.4)
		_shape([Vector2(11, 11), Vector2(15, 4), Vector2(31, 4), Vector2(35, 11)], STONE, 4.0, 0.4), 22.0)
	for b in [[0.08, 0.3, 24], [0.28, 0.14, 22], [0.74, 0.12, 22], [0.94, 0.3, 24], [0.05, 0.78, 22], [0.96, 0.92, 22]]:
		_banner(_in("estandarte", b[0], b[1]), RED, b[2], b[0] > 0.5)
	_thing(_in("estandarte", 0.24, 0.94), Vector2i(26, 22), func() -> void:
		# Casco de cuernos dorados.
		_shape([Vector2(5, 18), Vector2(7, 10), Vector2(13, 7), Vector2(19, 10), Vector2(21, 18)], RED, 3.0)
		_rect(8, 14, 11, 4, VOID[0])
		_rect(6, 13, 15, 1, GOLD[2])
		_seg(Vector2(11, 9), Vector2(5, 2), GOLD[3], 2)
		_seg(Vector2(15, 9), Vector2(20, 2), GOLD[2], 2), 9.0)
	_swords(_in("estandarte", 0.7, 0.96), 5)


# ------------------------------------------------------------- lo que se mueve
# Fotogramas 0 a 5: ondea. 6: vencido el jefe, queda el mastil partido.
func _draw_flag(f: int) -> void:
	if f == 6:
		_limb(Vector2(12, 61), Vector2(13, 44), 1.8, 1.6, WOOD)
		_seg(Vector2(12, 44), Vector2(15, 40), WOOD[3])
		_shape([Vector2(14, 58), Vector2(20, 51), Vector2(30, 53), Vector2(40, 57), Vector2(41, 61), Vector2(16, 62)], RED, 4.0, 0.5)
		_seg(Vector2(17, 60), Vector2(42, 55), WOOD[2], 2)
		_outline()
		return
	_limb(Vector2(8, 61), Vector2(8, 3), 1.6, 1.4, WOOD)
	_seg(Vector2(5, 6), Vector2(37, 6), WOOD[3])
	_seg(Vector2(5, 7), Vector2(37, 7), WOOD[1])
	_rect(7, 1, 3, 2, GOLD[2])
	for y in range(8, 52):
		var t := (y - 8) / 43.0
		var sway := sin(TAU * f / 6.0 - t * 4.0) * 3.0 * t
		for x in range(11, 36):
			var fray := 50.0 - 9.0 * _hash(x / 3, 4) - 3.0 * absf(sin(x * 1.1))
			if y > fray or Vector2(x - 27, y - 36).length() < 2.4:
				continue
			var fold := sin(x * 0.34 + TAU * f / 6.0 - t * 3.0)
			var k := 2 + (1 if fold > 0.72 else 0) - (1 if fold < -0.35 else 0) - (1 if fold < -0.92 else 0)
			var mark := (Vector2(x, y) - Vector2(23, 21)).length()
			var peak := absf(x - 23.0) - (y - 17.0) * 0.62
			var c := RED[k]
			if absf(mark - 8.0) < 0.9 or mark < 7.0 and absf(peak) < 1.1 and y < 26:
				c = BONE[3] if k > 1 else BONE[2]
			_dot(roundi(x + sway), y, c)
	_outline()


func _draw_fire(phase: float, ramp: Array[Color], size := 1.0) -> void:
	for y in range(1, cell.y - 1):
		var v := y / size
		var t := (16.0 - v) / 15.0
		for x in range(1, cell.x - 1):
			var u := x / size
			# El ruido sube y se repite a los 6 fotogramas.
			var lick := lerpf(_noise(u * 0.5 + 10.0, v * 0.32 + phase * 4.0), _noise(u * 0.5 + 10.0, v * 0.32 + phase * 4.0 - 4.0), phase)
			var wide := 5.0 * (1.0 - t) + 0.8 + (lick - 0.5) * 4.0
			var k := 1.0 - absf(u - cell.x * 0.5 / size + sin(phase * TAU + t * 4.0) * 1.2 * t) / maxf(wide, 0.1)
			if k > 0.0:
				_dot(x, y, ramp[clampi(int(k * 3.2 + (1.0 - t) * 1.3), 0, 3)])


func _draw_crow(f: int) -> void:
	var lift: float = [4.0, 1.5, -2.5, 0.0][f]
	var body := Color8(24, 18, 32)
	_seg(Vector2(5, 6), Vector2(11, 6), body)
	_seg(Vector2(6, 7), Vector2(10, 7), Color8(70, 64, 92))
	_dot(12, 6, GOLD[2])
	for side in [-1.0, 1.0]:
		for k in 2:
			_seg(Vector2(8 + k, 6), Vector2(8 + k + side * 4.0, 6 - lift), body)
			_seg(Vector2(8 + k + side * 4.0, 6 - lift), Vector2(8 + k + side * 7.0, 6 - lift * 0.3), body)


func _draw_smoke(phase: float) -> void:
	for i in 8:
		var t := fmod(i / 8.0 + phase / 8.0, 1.0)
		var at := Vector2(6.0 + t * 6.0 + sin(t * 7.0) * 2.0, 36.0 - t * 32.0)
		var r := 1.6 + t * 3.2
		for y in range(-5, 6):
			for x in range(-5, 6):
				if Vector2(x, y).length() < r and _inside(Vector2i(at) + Vector2i(x, y)) and (t < 0.62 or (x + y) % 2 == 0):
					_img.set_pixelv(Vector2i(at) + Vector2i(x, y), Color8(196, 176, 164) if x + y < 0 else Color8(140, 118, 118))


# El samurai en pequeno: sombrero verde, capa negra y espada a la espalda.
func _draw_marker(f: int) -> void:
	var b := f
	var hat: Array[Color] = [Color8(20, 54, 46), Color8(32, 84, 66), Color8(52, 118, 88), Color8(96, 166, 120)]
	_seg(Vector2(11, 23 + b), Vector2(4, 26 + b), CHAR[1], 2)
	_rect(9, 27, 3, 3, VOID[0])
	_rect(14, 27, 3, 3, VOID[0])
	_shape([Vector2(9, 14 + b), Vector2(17, 14 + b), Vector2(20, 28), Vector2(6, 28)], [Color8(20, 18, 24), Color8(38, 36, 44), Color8(60, 58, 66), Color8(88, 86, 94)] as Array[Color], 3.0)
	_rect(10, 11 + b, 7, 4, VOID[0])
	_rect(11, 13 + b, 5, 1, BONE[3])
	_shape([Vector2(2, 11 + b), Vector2(13, 3 + b), Vector2(24, 11 + b), Vector2(13, 13 + b)], hat, 3.0)
	for x in [5, 9, 18, 21]:
		_rect(x, 12 + b, 1, 3 + x % 3, BONE[3])
	var keep := outline
	outline = Color8(255, 236, 180)
	_outline()
	outline = keep


# La bolsa perdida al caer.
func _draw_purse() -> void:
	_limb(Vector2(9, 12), Vector2(9, 10), 5.4, 4.0, GOLD)
	_rect(6, 5, 7, 2, RED[2])
	_shape([Vector2(5, 2), Vector2(9, 4), Vector2(13, 2), Vector2(12, 5), Vector2(6, 5)], GOLD, 2.0)
	_rect(8, 9, 3, 1, GOLD[0])
	_rect(8, 11, 3, 1, GOLD[0])
	_rect(9, 8, 1, 6, GOLD[0])
	_outline()


# 0: bola blanca, que map_screen.gd tine para el contorno, la luz y el relleno.
# 1 y 2: volutas que se dibujan encima.
func _draw_puff(f: int) -> void:
	var c := Vector2(21.5, 21.5)
	if f > 0:
		for i in 110:
			var t := i / 110.0
			var v := Vector2.from_angle(t * TAU * 1.5 + (0.4 if f == 1 else 2.2)) * (2.0 + t * 9.0) * Vector2(1.0 if f == 1 else -1.0, 0.8)
			_dot(roundi(c.x + v.x), roundi(c.y + v.y), Color8(168, 128, 92))
		return
	for y in cell.y:
		for x in cell.x:
			if (Vector2(x, y) - c).length() < 19.0:
				_dot(x, y, Color.WHITE)
