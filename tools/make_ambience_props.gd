extends SceneTree

# Plantas del ambiente de cada suelo (mundo/ambiente/estilos.gd): matas de flores,
# plumeros, los arbustos que enmarcan la sala y las siluetas de delante.
# Un pixel del dibujo son dos del juego; se guardan ya ampliados.
# Ejecutar: godot --headless --path . --script res://tools/make_ambience_props.gd

const Estilos := preload("res://mundo/ambiente/estilos.gd")
const FRAMES := 4

var RED: Array
var LEAF: Array
var STEM: Array
var PLUME: Array
var SHADE: Color
var _style := ""
var _flower_kind := ""
var _rng := RandomNumberGenerator.new()


func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(Estilos.DIR))
	for style in Estilos.LOOKS:
		var look: Dictionary = Estilos.LOOKS[style]
		_style = style
		_flower_kind = look["flower"]
		RED = look["petals"]
		LEAF = look["leaves"]
		STEM = look["stems"]
		PLUME = look["plumes"]
		SHADE = look["shade"]
		_lilies()
		_plumes()
		_bushes()
		_shadows()
	quit()


func _save(img: Image, file: String) -> void:
	img.resize(img.get_width() * 2, img.get_height() * 2, Image.INTERPOLATE_NEAREST)
	img.save_png("%s%s_%s.png" % [Estilos.DIR, _style, file])
	print(_style, " ", file, " ", img.get_size())


func _dot(img: Image, x: int, y: int, c: Color) -> void:
	if x >= 0 and y >= 0 and x < img.get_width() and y < img.get_height():
		img.set_pixel(x, y, c)


# Flores vistas de lado; cada numero es un tono de la rampa de petalos.
#   spider: petalos que se rizan y estambres largos    blossom: ramillete redondo
#   mushroom: seta de luz                              thorn: zarza con la punta al rojo
const FLOWERS := {
	"spider": [[
		"5.......5.......5",
		".5...4..5..4...5.",
		"..5.434.5.434.5..",
		"...5.3435343.5...",
		".44..23444432..44.",
		"3..432344443234..3",
		"...3.22333322.3...",
		"..3...223322...3..",
		".......1221.......",
	], [
		"5....5....5",
		".5.4.5.4.5.",
		"..4345434..",
		"43.23432.34",
		"..3223223..",
		".3..121..3.",
	]],
	"blossom": [[
		"....45.54....",
		"..5434.4345..",
		".454.3543.454.",
		".34354.45343.",
		"4532345443254",
		".32.23432.23.",
		"..1232.2321..",
		"....11211....",
	], [
		"..45.54..",
		".4346434.",
		"345.3.543",
		".2343432.",
		"..12321..",
	]],
	"mushroom": [[
		"....44554....",
		"..4455654433.",
		".445655544333.",
		"4456554443332",
		"3344333332222",
		"..1.556.1....",
		"....455......",
		"....455......",
		"....344......",
	], [
		"..4554..",
		".456543.",
		"45544332",
		".2.55.2.",
		"...45...",
	]],
	"thorn": [[
		"......6......",
		"..5...5...5..",
		"..4...4..4...",
		"...3..3.3..5.",
		"5...32323.4..",
		".43..212.3...",
		"...21.1.2....",
		".....111.....",
	], [
		"...6...",
		".5.4.5.",
		".3.3.4.",
		"..2.2..",
		"...1...",
	]],
}


func _flower(img: Image, cx: int, cy: int, big: bool, tone: int) -> void:
	var rows: Array = FLOWERS[_flower_kind][0 if big else 1]
	var h := rows.size()
	for y in h:
		var row: String = rows[y]
		for x in row.length():
			if row[x] != ".":
				_dot(img, cx - row.length() / 2 + x, cy - h + 1 + y, RED[clampi(int(row[x]) + tone, 0, 6)])


func _stem(img: Image, x: int, y0: int, y1: int, lean: int) -> void:
	for y in range(y0, y1 + 1):
		var k := float(y1 - y) / maxf(1.0, y1 - y0)
		_dot(img, x + roundi(lean * k * k), y, STEM[2 if k > 0.5 else 1])


# Tres matas por filas, cuatro fotogramas de viento.
func _lilies() -> void:
	const W := 48
	const H := 40
	var img := Image.create_empty(W * FRAMES, H * 3, false, Image.FORMAT_RGBA8)
	for kind in 3:
		_rng.seed = 40 + kind
		var stalks: Array = []
		for i in [9, 6, 4][kind]:
			stalks.append([_rng.randi_range(11, W - 12), _rng.randi_range(27, H - 3), _rng.randi_range(12, 18), i % 3 != 2, _rng.randi_range(-2, 2)])
		stalks.sort_custom(func(a: Array, b: Array) -> bool: return a[1] < b[1])
		for f in FRAMES:
			var cell := Image.create_empty(W, H, false, Image.FORMAT_RGBA8)
			for s in stalks:
				var sway: int = [0, 1, 1, 0][(f + int(s[0]) / 9) % 4]
				for b in 5:  # hojas al pie
					for j in 5:
						_dot(cell, s[0] - 4 + b * 2 + (j / 3) * signi(b - 2), s[1] - j, STEM[0 if j < 2 else 1])
				_stem(cell, s[0], s[1] - s[2], s[1], s[4] + sway)
				_flower(cell, s[0] + s[4] + sway, s[1] - s[2], s[3], 0 if s[1] > 31 else -1)
			img.blit_rect(cell, Rect2i(0, 0, W, H), Vector2i(f * W, kind * H))
	_save(img, "flores")


# Plumeros de susuki, palidos a la luna: tallos finos que se abren y se doblan.
func _plumes() -> void:
	const W := 60
	const H := 56
	var img := Image.create_empty(W * FRAMES, H * 3, false, Image.FORMAT_RGBA8)
	for kind in 3:
		_rng.seed = 9 + kind
		var stalks: Array = []
		var count: int = [7, 5, 3][kind]
		for i in count:
			var fan := (i + 0.5) / count * 2.0 - 1.0
			stalks.append([W / 2 + roundi(fan * 7.0) + _rng.randi_range(-1, 1), _rng.randi_range(28, 47) - roundi(absf(fan) * 8.0), roundi(fan * 15.0) + _rng.randi_range(-3, 3)])
		for f in FRAMES:
			var cell := Image.create_empty(W, H, false, Image.FORMAT_RGBA8)
			for leaf in 9:
				for j in 11:
					_dot(cell, W / 2 - 12 + leaf * 3 + roundi((leaf - 4) * j * j * 0.022), H - 2 - j, STEM[0 if j < 5 else 1])
			for s in stalks:
				var lean: int = s[2] + [0, 1, 2, 1][f]
				for i in s[1]:
					var k: float = float(i) / s[1]
					var x: int = s[0] + roundi(lean * k * k)
					var y: int = H - 2 - i + roundi(absf(lean) * 0.25 * k * k * k)
					if k < 0.6:
						_dot(cell, x, y, STEM[2 if i % 4 else 1])
						continue
					# Penacho: ancho en medio, con hebras que caen hacia el lado del viento.
					var wide := roundi(2.6 * sin((k - 0.6) / 0.4 * PI * 0.9 + 0.25))
					for o in range(-wide, wide + 1):
						if absi(o) == wide and i % 2 == 0:
							continue
						_dot(cell, x + o, y + absi(o), PLUME[clampi(3 - absi(o) - (1 if o * signi(lean) > 0 else 0), 0, 3)])
			img.blit_rect(cell, Rect2i(0, 0, W, H), Vector2i(f * W, kind * H))
	_save(img, "plumeros")


func _hash(x: int, y: int) -> float:
	var h := (x * 374761393 + y * 668265263) & 0x7fffffff
	h = ((h ^ (h >> 13)) * 1274126177) & 0x7fffffff
	return float((h ^ (h >> 16)) & 0xffff) / 65535.0


# Arbustos que hacen de muro: tres formas y dos fotogramas de viento.
# Copas claras a la luna por arriba y sombra honda en la base.
func _bushes() -> void:
	const W := 64
	const H := 52
	var img := Image.create_empty(W * 2, H * 3, false, Image.FORMAT_RGBA8)
	for kind in 3:
		_rng.seed = 70 + kind
		var cell := Image.create_empty(W, H, false, Image.FORMAT_RGBA8)
		var puffs: Array = []
		for i in 11:
			var row := i / 4
			puffs.append([Vector2(12.0 + (i % 4) * 13.0 + _rng.randf_range(-3, 3), 17.0 + row * 10.0 + _rng.randf_range(-3, 3)), _rng.randf_range(9.0, 12.0) - (1.5 if row == 0 else 0.0), row])
		for p in puffs:
			_puff(cell, p[0], p[1], 0.55 * p[2])
		for i in {"spider": 7, "blossom": 9, "mushroom": 3, "thorn": 6}[_flower_kind]:
			_flower(cell, _rng.randi_range(12, W - 13), _rng.randi_range(12, 36), i % 2 == 0, 0 if i < 5 else -1)
		for f in 2:
			for y in H:
				var push := f if y < 26 else 0
				img.blit_rect(cell, Rect2i(0, y, W - 1, 1), Vector2i(f * W + push, kind * H + y))
	_save(img, "arbustos")


func _puff(img: Image, c: Vector2, r: float, dark: float) -> void:
	for y in range(int(c.y - r) - 1, int(c.y + r) + 2):
		for x in range(int(c.x - r) - 1, int(c.x + r) + 2):
			var off := Vector2(x - c.x, (y - c.y) * 1.12) / r
			# Borde de petalos, no de circulo.
			var edge := 0.88 + 0.13 * sin(atan2(off.y, off.x) * 8.0 + c.x)
			if off.length() > edge:
				continue
			var tone: float = 2.7 - 1.7 * off.y - 0.7 * off.x - dark
			if off.length() > edge - 0.13 and off.y > -0.2:
				tone = 0.0
			var bit := _hash((x + y) / 3 + int(c.x), (y - x) / 3)
			if bit > 0.84:
				tone += 0.9
			elif bit < 0.14:
				tone -= 0.9
			_dot(img, x, y, LEAF[clampi(int(tone), 0, 5)])


# Siluetas casi negras de hierba alta, para el primer plano.
func _shadows() -> void:
	const W := 256
	const H := 56
	var img := Image.create_empty(W, H, false, Image.FORMAT_RGBA8)
	_rng.seed = 5
	for i in 150:
		var x := _rng.randi_range(0, W - 1)
		var tall := _rng.randi_range(10, 24) + int(14.0 * maxf(0.0, sin(x * TAU / W * 3.0)))
		var lean := _rng.randf_range(-7, 7)
		for j in tall:
			var k: float = float(j) / tall
			for w in (3 if k < 0.4 else 2 if k < 0.8 else 1):
				img.set_pixel(posmod(x + w + roundi(lean * k * k), W), H - 1 - j, SHADE)
	for i in 9:  # lirios a contraluz
		var x := _rng.randi_range(12, W - 13)
		var y := _rng.randi_range(12, 24)
		for j in range(y, H):
			img.set_pixel(x, j, SHADE)
		_flower(img, x, y, true, -9)
	for y in range(H - 12, H):
		for x in W:
			img.set_pixel(x, y, SHADE)
	for y in H:
		for x in W:
			if img.get_pixel(x, y).a > 0.0:
				img.set_pixel(x, y, SHADE if img.get_pixel(x, y) != RED[0] else SHADE.lerp(RED[0], 0.6))
	_save(img, "siluetas")
