extends "res://tools/make_world_map.gd"

# Pergaminos de las zonas nuevas para el mapa (tecla M), con el mismo marco,
# caminos y trazo que el del Campo:
#  - assets/map/scroll_bosque.png, scroll_forjas.png, scroll_cumbres.png
# Cada sala lleva en su sitio, en pequeño, lo que se ve al entrar en ella: los
# dibujos se sacan de su escenario y de su jefe.
# Ejecutar: godot --headless --path . --script res://tools/make_zone_maps.gd
# (con "-- bosque" al final solo se rehace ese)

const ART := "res://assets/world/zonas/"
const BOSSES := {"madre_seda": Rect2i(0, 0, 352, 288), "maestro_yunque": Rect2i(0, 0, 368, 304), "dama_nieve": Rect2i(0, 0, 288, 280)}
const FRAMES := {"bamboo": 4, "webbed_bamboo": 4, "cocoon": 2, "moss_lantern": 6, "loom": 4, "furnace": 6, "crucible": 6, "bellows": 4,
	"ice_crystal": 6, "snow_lantern": 6, "frozen_soldier": 2, "throne": 4}
const LANDS := {
	"bosque": {
		"land": [Color8(18, 36, 40), Color8(26, 50, 50), Color8(36, 66, 60), Color8(52, 86, 72), Color8(74, 108, 84)],
		"clear": [Color8(52, 72, 66), Color8(70, 92, 80), Color8(92, 114, 94), Color8(116, 138, 110), Color8(144, 164, 130)],
		"road": [Color8(118, 112, 104), Color8(146, 138, 122), Color8(174, 164, 142)],
		"sky": [Color8(12, 26, 38), Color8(18, 42, 52), Color8(28, 62, 66), Color8(48, 90, 84), Color8(86, 128, 106)],
		"moon": [Color8(200, 236, 206), Color8(150, 204, 180)],
	},
	"forjas": {
		"land": [Color8(28, 20, 26), Color8(42, 30, 34), Color8(58, 41, 42), Color8(78, 56, 52), Color8(100, 74, 64)],
		"clear": [Color8(62, 52, 54), Color8(82, 70, 70), Color8(104, 90, 86), Color8(128, 112, 102), Color8(152, 134, 118)],
		"road": [Color8(134, 116, 104), Color8(160, 140, 122), Color8(186, 164, 140)],
		"sky": [Color8(34, 14, 24), Color8(70, 22, 28), Color8(122, 38, 32), Color8(184, 70, 38), Color8(240, 128, 58)],
		"moon": [Color8(255, 214, 112), Color8(250, 150, 60)],
	},
	"cumbres": {
		"land": [Color8(96, 112, 150), Color8(124, 142, 176), Color8(156, 174, 202), Color8(190, 206, 226), Color8(222, 232, 244)],
		"clear": [Color8(150, 168, 198), Color8(178, 194, 218), Color8(204, 218, 234), Color8(226, 236, 246), Color8(246, 250, 255)],
		"road": [Color8(116, 108, 124), Color8(142, 134, 146), Color8(170, 162, 170)],
		"sky": [Color8(24, 32, 70), Color8(40, 56, 104), Color8(66, 90, 144), Color8(108, 138, 184), Color8(160, 188, 218)],
		"moon": [Color8(255, 255, 255), Color8(214, 228, 246)],
	},
}
const LAKE: Array[Color] = [Color8(38, 78, 140), Color8(56, 112, 180), Color8(86, 152, 210), Color8(140, 196, 234)]
const MAGMA: Array[Color] = [Color8(120, 26, 28), Color8(196, 54, 30), Color8(246, 120, 40), Color8(255, 194, 84)]

var _zone := ""


func _initialize() -> void:
	outline = INK
	line = INK
	var only := OS.get_cmdline_user_args()
	for zone in LANDS:
		if not only.is_empty() and not zone in only:
			continue
		_zone = zone
		_rooms.clear()
		_roads.clear()
		_things.clear()
		for id in Rooms.ZoneRooms.ROOMS:
			if Rooms.ZoneRooms.ROOMS[id]["zone"] == zone:
				var r: Rect2 = Rooms.ROOMS[id]["map"]
				_rooms[id] = Rect2(ORIGIN + r.position * CELL, r.size * CELL)
		_scroll()
	quit(0 if _ok else 1)


func _save(img: Image, file: String) -> void:
	super(img, "scroll_%s.png" % _zone if file == "scroll.png" else file)


func _trace_ways_out() -> void:
	match _zone:
		"bosque":
			_way_out("linde", "w", 40.0)
			_way_out("hilandera", "n", 30.0)
		"forjas":
			_way_out("escoria", "w", 50.0)
		"cumbres":
			_way_out("paso", "s", 40.0)


func _chasm(_q: Vector2) -> float:
	return 1e6


func _height(x: float, y: float) -> float:
	var steep := 24.0 if _zone == "cumbres" else 15.0
	return _fbm(x * 0.035 + 11.0 * _zone.length(), y * 0.05 + 7.0) * steep


func _ramp(name: String) -> Array[Color]:
	var tones: Array[Color] = []
	tones.assign(LANDS[_zone][name])
	return tones


func _sky(x: int, y: int) -> Color:
	var moon := Vector2(x - 430, (y - 56) * 1.05).length()
	if moon < 15.0:
		return LANDS[_zone]["moon"][0 if Vector2(x - 426, y - 52).length() < 13.0 else 1]
	return _tone(_ramp("sky"), (y - 40) / 40.0 + (_noise(x * 0.03, y * 0.4) - 0.5) * 0.5, x, y)


func _terrain() -> void:
	var land := _ramp("land")
	var clear := _ramp("clear")
	for y in range(PAPER.position.y, PAPER.end.y):
		for x in range(PAPER.position.x, PAPER.end.x):
			var q := Vector2(x, y)
			if y < 68:
				_map.set_pixel(x, y, _sky(x, y))
				continue
			var wob := (_fbm(x * 0.06, y * 0.06 + 40.0) - 0.5) * 22.0
			var near := 1e6
			for id in _rooms:
				near = minf(near, _clearing(id, q))
			var slope := _height(x - 1, y - 1) - _height(x + 1.5, y + 1.5)
			var v := 0.4 - slope * 0.15 + (_fbm(x * 0.09, y * 0.12 + 9.0) - 0.5) * 0.7
			var c := _tone(clear, v + 0.05, x, y) if near + wob * 0.35 < 0.0 else _tone(land, v - 0.04, x, y)
			c = _feature(q, near, c)
			var d := _road_distance(q, _roads)
			var wide := 2.6 + 1.0 * _noise(x * 0.16, y * 0.16 + 70.0)
			if d < wide:
				c = LANDS[_zone]["road"][clampi(int((_noise(x * 0.3, y * 0.5) * 0.7 + 0.45 - d * 0.1) * 3.0), 0, 2)]
			elif d < wide + 1.0:
				c = land[0]
			_map.set_pixel(x, y, c)
	# Matas, piedras o ascuas sueltas.
	for i in 700:
		var q := Vector2i(PAPER.position.x + 4 + int(_hash(i, 5) * 510.0), 80 + int(_hash(i, 6) * 238.0))
		if _road_distance(Vector2(q), _roads) < 5.0:
			continue
		var base := _map.get_pixelv(q)
		_map.set_pixelv(q, base.lightened(0.3))
		_map.set_pixelv(q + Vector2i(1, 0), base.lightened(0.16))
		_map.set_pixelv(q + Vector2i(0, 1), base.darkened(0.35))


# Lo propio de cada tierra: rios de lava y lagos helados.
func _feature(q: Vector2, _near: float, c: Color) -> Color:
	if _zone == "forjas":
		var d := 1e6
		var fund: Rect2 = _rooms["fundicion"]
		var x := fund.position.x + fund.size.x * 0.625 + sin(q.y * 0.05) * 7.0 + sin(q.y * 0.13) * 3.0
		d = absf(q.x - x) - 6.0
		var esc: Rect2 = _rooms["escoria"]
		for pool in [[0.38, 0.28, 13.0, 5.0], [0.44, 0.84, 12.0, 6.0], [0.86, 0.62, 7.0, 9.0]]:
			var v := (q - esc.position - esc.size * Vector2(pool[0], pool[1])) / Vector2(pool[2], pool[3])
			d = minf(d, (v.length() - 1.0) * 7.0)
		d += (_noise(q.x * 0.25, q.y * 0.25) - 0.5) * 3.0
		if d < 0.0:
			return MAGMA[clampi(int((_noise(q.x * 0.3 + 5.0, q.y * 0.3) * 1.2 - d * 0.12) * 3.4), 0, 3)]
		if d < 1.6:
			return Color8(20, 12, 18)
		# Grietas que brillan en la roca.
		if absf(_noise(q.x * 0.09, q.y * 0.09 + 30.0) - 0.5) < 0.012 and _noise(q.x * 0.05 + 9.0, q.y * 0.05) > 0.5:
			return MAGMA[1 if int(q.x + q.y) % 3 else 2]
	elif _zone == "cumbres":
		for id in ["lago", "nevada"]:
			var r: Rect2 = _rooms[id]
			var v := (q - r.position - r.size * Vector2(0.5, 0.56)) / (r.size * Vector2(0.36, 0.32))
			var d := v.length() + (_noise(q.x * 0.12, q.y * 0.12) - 0.5) * 0.3
			if d < 1.0:
				var streak := _noise((q.x - q.y) * 0.08, (q.x + q.y) * 0.4)
				return LAKE[3 if streak > 0.74 else clampi(int(1.0 + streak * 2.0), 0, 2)]
			if d < 1.08:
				return Color.WHITE
	return c


# ------------------------------------------------------------------- lugares
# Un dibujo del juego en pequeño, con los tonos justos y contorno de tinta.
func _mini(file: String, foot: Vector2, high: int, frame := 0, flip := false, shadow := 0.0) -> void:
	var img: Image
	if BOSSES.has(file):
		img = _load("res://assets/enemies/zonas/%s.png" % file).get_region(BOSSES[file])
	else:
		img = _load(ART + file + ".png")
		var w: int = img.get_width() / int(FRAMES.get(file, 1))
		img = img.get_region(Rect2i(w * frame, 0, w, img.get_height()))
	img = img.get_region(img.get_used_rect())
	var k := high / float(img.get_height())
	var small := Vector2i(maxi(2, roundi(img.get_width() * k)), high)
	img.resize(small.x, small.y, Image.INTERPOLATE_TRILINEAR)
	_thing(foot, small + Vector2i(6, 6), func() -> void:
		for y in small.y:
			for x in small.x:
				var c := img.get_pixel(x, y)
				if c.a > 0.42:
					# Al encoger se apaga: se le devuelve el contraste.
					c.a = 1.0
					c = Color.from_hsv(c.h, minf(1.0, c.s * 1.15), clampf((c.v - 0.32) * 1.35 + 0.44, 0.0, 1.0))
					_dot(x + 3, y + 2, c), shadow, flip)


func _load(path: String) -> Image:
	var img := Image.load_from_file(ProjectSettings.globalize_path(path))
	img.convert(Image.FORMAT_RGBA8)
	return img


func _places() -> void:
	match _zone:
		"bosque":
			_bosque()
		"forjas":
			_forjas()
		"cumbres":
			_cumbres()


# Reparte algo por donde no hay ni salas ni caminos.
func _scatter(count: int, salt: int, gap: float, put: Callable) -> void:
	for i in count:
		var q := Vector2(PAPER.position.x + 14 + _hash(i, salt) * 492.0, 82.0 + _hash(i, salt + 1) * 236.0)
		if _free(q, gap):
			put.call(q, i)


func _bosque() -> void:
	for i in 13:
		_mountain(Vector2(76.0 + i * 41.0 + _hash(i, 60) * 12.0, 76.0 + _hash(i, 62) * 10.0), 18 + int(_hash(i, 61) * 14.0), i)
	_scatter(1000, 110, 5.0, func(q: Vector2, i: int) -> void:
		# Que las copas no tapen el camino ni la sala que tengan detras.
		var top := q - Vector2(0, 24)
		if _road_distance(q - Vector2(0, 12), _roads) > 10.0 and _road_distance(top, _roads) > 9.0 \
				and _rooms.keys().all(func(id: String) -> bool: return _clearing(id, top) > -4.0):
			_bamboo(q, 24 + int(_hash(i, 112) * 12.0), i))
	for web in [[120, 262, 13.0], [226, 150, 15.0], [420, 128, 16.0], [540, 262, 14.0], [246, 296, 12.0], [386, 292, 15.0], [92, 140, 12.0], [530, 120, 11.0]]:
		_web(Vector2(web[0], web[1]), web[2])
	_mini("torii_silk", _in("linde", 0.24, 0.5), 32, 0, false, 14.0)
	_mini("stump", _in("linde", 0.44, 0.86), 11)
	for p in [[0.52, 0.42], [0.86, 0.82]]:
		_mini("cocoon", _in("linde", p[0], p[1]), 17, 0, false, 5.0)
	_mini("moss_lantern", _in("linde", 0.7, 0.44), 17, 0, false, 5.0)
	_mini("webbed_bamboo", _in("linde", 0.92, 0.36), 36)
	for p in [[0.12, 0.42, 0], [0.24, 0.3, 1], [0.36, 0.4, 0], [0.7, 0.34, 1], [0.82, 0.42, 0], [0.92, 0.32, 1], [0.16, 0.86, 1], [0.76, 0.84, 0], [0.88, 0.92, 1]]:
		_mini("cocoon", _in("capullos", p[0], p[1]), 18, p[2], false, 6.0)
	for x in [0.44, 0.56]:
		_mini("moss_lantern", _in("capullos", x, 0.3), 17, 0, false, 5.0)
	_pit(_in("capullos", 0.4, 0.82), Vector2(16, 6), false, 12)
	_shrine(_in("hilandera", 0.5, 0.72), true)
	for p in [[0.16, 0.5], [0.84, 0.5], [0.22, 0.98], [0.78, 0.98]]:
		_mini("moss_lantern", _in("hilandera", p[0], p[1]), 16, 0, false, 5.0)
	_mini("loom", _in("telar", 0.36, 0.38), 44, 0, false, 20.0)
	_mini("madre_seda", _in("telar", 0.62, 0.86), 42, 0, true, 22.0)
	_mini("cocoon", _in("telar", 0.08, 0.5), 17, 0, false, 5.0)
	_mini("cocoon", _in("telar", 0.94, 0.42), 17, 1, false, 5.0)


func _forjas() -> void:
	for i in 13:
		_mountain(Vector2(74.0 + i * 41.0 + _hash(i, 60) * 12.0, 78.0 + _hash(i, 62) * 10.0), 26 + int(_hash(i, 61) * 20.0), i)
	_scatter(120, 130, 7.0, func(q: Vector2, i: int) -> void:
		if absf(_feature(q, 0.0, Color.BLACK).r) < 0.05:
			_mini("basalt" if i % 3 else "slag", q, 20 + int(_hash(i, 132) * 9.0) if i % 3 else 10, 0, i % 2 == 0, 7.0))
	_mini("furnace", _in("escoria", 0.64, 0.42), 38, 0, false, 16.0)
	_mini("crucible", _in("escoria", 0.5, 0.36), 20, 0, false, 8.0)
	_mini("basalt", _in("escoria", 0.14, 0.4), 24, 0, false, 8.0)
	_mini("anvil", _in("escoria", 0.58, 0.72), 13, 0, false, 7.0)
	for p in [[0.14, 0.34], [0.42, 0.32], [0.84, 0.34]]:
		_mini("furnace", _in("fundicion", p[0], p[1]), 36, 0, false, 15.0)
	_mini("bellows", _in("fundicion", 0.3, 0.52), 13, 0, false, 9.0)
	_mini("anvil", _in("fundicion", 0.36, 0.9), 13, 0, false, 7.0)
	_mini("slag", _in("fundicion", 0.92, 0.9), 11, 0, false, 7.0)
	_mini("crucible", _in("fundicion", 0.76, 0.8), 19, 0, false, 8.0)
	_shrine(_in("fuelles", 0.5, 0.74), true)
	for x in [0.14, 0.86]:
		_mini("crucible", _in("fuelles", x, 0.58), 20, 0, false, 8.0)
	_mini("bellows", _in("fuelles", 0.2, 0.96), 13, 0, false, 9.0)
	_mini("bellows", _in("fuelles", 0.8, 0.96), 13, 0, true, 9.0)
	for x in [0.2, 0.8]:
		_mini("furnace", _in("yunque", x, 0.4), 42, 0, false, 18.0)
	_mini("maestro_yunque", _in("yunque", 0.52, 0.92), 54, 0, true, 20.0)
	_mini("anvil", _in("yunque", 0.16, 0.86), 14, 0, false, 8.0)
	_mini("slag", _in("yunque", 0.88, 0.9), 12, 0, false, 8.0)


func _cumbres() -> void:
	for i in 17:
		_mountain(Vector2(70.0 + i * 31.0 + _hash(i, 60) * 12.0, 76.0 + _hash(i, 62) * 16.0), 30 + int(_hash(i, 61) * 26.0), i)
	_scatter(26, 150, 14.0, func(q: Vector2, i: int) -> void: _mountain(q, 14 + int(_hash(i, 152) * 14.0), i + 40))
	_scatter(420, 160, 6.0, func(q: Vector2, i: int) -> void:
		if _fbm(q.x * 0.03 + 5.0, q.y * 0.04) > 0.42:
			_mini("snow_pine", q, 16 + int(_hash(i, 162) * 9.0), 0, i % 2 == 0))
	_mini("torii_snow", _in("paso", 0.5, 0.72), 32, 0, false, 14.0)
	for p in [[0.36, 0.7], [0.64, 0.7]]:
		_mini("snow_lantern", _in("paso", p[0], p[1]), 16, 0, false, 5.0)
	_pit(_in("paso", 0.24, 0.5), Vector2(12, 5), false, 3)
	_pit(_in("paso", 0.78, 0.44), Vector2(11, 5), false, 8)
	_mini("frozen_soldier", _in("paso", 0.12, 0.92), 18, 0, false, 5.0)
	_mini("snow_rock", _in("paso", 0.88, 0.9), 11, 0, false, 7.0)
	for p in [[0.36, 0.5], [0.62, 0.68], [0.52, 0.4]]:
		_mini("ice_crystal", _in("lago", p[0], p[1]), 18)
	_mini("frozen_soldier", _in("lago", 0.46, 0.76), 18)
	_mini("frozen_soldier", _in("lago", 0.72, 0.52), 18, 1)
	for x in [0.06, 0.94]:
		_mini("snow_pine", _in("lago", x, 0.36), 28, 0, x > 0.5, 6.0)
	_mini("bell", _in("campana", 0.5, 0.5), 38, 0, false, 14.0)
	_shrine(_in("campana", 0.5, 0.98))
	for x in [0.14, 0.86]:
		_mini("snow_lantern", _in("campana", x, 0.72), 17, 0, false, 5.0)
	_mini("throne", _in("nevada", 0.6, 0.34), 42, 0, false, 18.0)
	_mini("dama_nieve", _in("nevada", 0.36, 0.86), 46, 0, false, 10.0)
	for p in [[0.86, 0.5, 0], [0.92, 0.9, 1]]:
		_mini("frozen_soldier", _in("nevada", p[0], p[1]), 19, p[2], false, 5.0)
	_mini("ice_crystal", _in("nevada", 0.1, 0.44), 20)
