extends "res://tools/make_samurai.gd"

# Portada: campo de batalla japones al atardecer, en pixel art (432x240, se dibuja a 3x).
#  - assets/cover/battlefield.png  cielo, sol rojo, torre en ruinas y restos en el suelo
#  - assets/cover/banners.png      estandartes rotos y fuegos, 8 fotogramas (4x2)
#  - assets/cover/samurai.png      el samurai con la capa al viento, 8 fotogramas (4x2)
# El samurai sale de las mismas piezas que make_samurai.gd, suavizado al doble de
# resolucion para que sus pixeles midan lo mismo que los del fondo.
# Ejecutar: godot --headless --path . --script res://tools/make_cover.gd

const DIR := "res://assets/cover/"
const SIZE := Vector2i(432, 240)
const FRAMES := 8
const SHEET_COLUMNS := 4
const HORIZON := 160
const SUN := Vector2(99, 104)
const SUN_RADIUS := 66.0
const CLEAR := Color(0, 0, 0, 0)
# Recorte de la celda de make_samurai.gd que contiene la figura con margen.
const FIGURE_RECT := Rect2i(42, 44, 72, 70)

const SKY: Array[Color] = [
	Color8(15, 11, 25), Color8(25, 15, 36), Color8(42, 20, 47), Color8(66, 27, 54),
	Color8(98, 37, 57), Color8(138, 52, 58), Color8(182, 80, 62), Color8(222, 126, 80),
]
const SUN_RAMP: Array[Color] = [Color8(188, 42, 46), Color8(218, 58, 46), Color8(238, 88, 56), Color8(250, 128, 76)]
const GROUND: Array[Color] = [
	Color8(12, 8, 16), Color8(20, 12, 23), Color8(31, 18, 31), Color8(46, 25, 37), Color8(68, 34, 42), Color8(98, 46, 46),
]
const EMBER := Color8(255, 190, 92)
const FLAME := Color8(240, 112, 48)
const FLAME_DARK := Color8(166, 44, 38)
const WOOD_DARK := Color8(30, 17, 24)
const WOOD := Color8(58, 34, 34)
const WOOD_LIGHT := Color8(104, 62, 48)
const IRON := Color8(38, 32, 46)
const IRON_LIGHT := Color8(128, 116, 124)
const LACQUER := Color8(92, 26, 34)
const GOLD := Color8(206, 148, 72)
const RIM_SUN := Color8(226, 104, 66)

const RED_CLOTH: Array[Color] = [Color8(74, 16, 28), Color8(120, 26, 34), Color8(162, 38, 40), Color8(200, 62, 50)]
const BONE_CLOTH: Array[Color] = [Color8(92, 70, 74), Color8(142, 114, 104), Color8(190, 162, 136), Color8(226, 202, 168)]
const INDIGO_CLOTH: Array[Color] = [Color8(22, 20, 44), Color8(34, 34, 66), Color8(50, 54, 92), Color8(78, 84, 120)]


func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DIR))
	_save(_battlefield(), "battlefield.png")
	_save(_banners(), "banners.png")
	_save(_samurai(), "samurai.png")
	quit()


func _save(img: Image, file: String) -> void:
	print("PORTADA ", file, ": ", error_string(img.save_png(DIR + file)))


func _layer() -> Image:
	return Image.create_empty(SIZE.x, SIZE.y, false, Image.FORMAT_RGBA8)


func _stack(into: Image, layer: Image) -> void:
	into.blend_rect(layer, Rect2i(Vector2i.ZERO, layer.get_size()), Vector2i.ZERO)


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


# Color de la rampa para un valor 0..1, con tramado solo cerca del cambio de tono.
func _ramp(colors: Array[Color], value: float, x: int, y: int) -> Color:
	var level := clampf(value, 0.0, 1.0) * (colors.size() - 1)
	var part := level - floorf(level)
	var threshold := 0.5 + (0.2 if (x + y) % 2 == 0 else -0.2)
	return colors[mini(floori(level) + (1 if part > threshold else 0), colors.size() - 1)]


func _dot(img: Image, x: int, y: int, color: Color) -> void:
	if x >= 0 and y >= 0 and x < img.get_width() and y < img.get_height():
		img.set_pixel(x, y, color)


func _stroke(img: Image, from: Vector2, to: Vector2, width: int, color: Color) -> void:
	var steps := maxi(1, ceili(maxf(absf(to.x - from.x), absf(to.y - from.y))))
	for i in steps + 1:
		var p := Vector2i(from.lerp(to, float(i) / steps).round())
		for dy in width:
			for dx in width:
				_dot(img, p.x + dx, p.y + dy, color)


func _polygon(img: Image, points: PackedVector2Array, color: Color) -> void:
	var box := Rect2(points[0], Vector2.ZERO)
	for p in points:
		box = box.expand(p)
	for y in range(floori(box.position.y), ceili(box.end.y) + 1):
		for x in range(floori(box.position.x), ceili(box.end.x) + 1):
			if Geometry2D.is_point_in_polygon(Vector2(x + 0.5, y + 0.5), points):
				_dot(img, x, y, color)


# Luz del sol: aclara el borde de cada objeto que mira hacia el.
func _light_edges(img: Image, strength := 0.75) -> void:
	var source: Image = img.duplicate()
	for y in SIZE.y:
		for x in SIZE.x:
			var color := source.get_pixel(x, y)
			if color.a == 0.0:
				continue
			var side := 1 if SUN.x > x else -1
			var open_side := x + side >= 0 and x + side < SIZE.x and source.get_pixel(x + side, y).a == 0.0
			var open_top := y > 0 and source.get_pixel(x, y - 1).a == 0.0
			if open_side or open_top:
				var fall := clampf(1.0 - absf(x - SUN.x) / 300.0, 0.25, 1.0)
				img.set_pixel(x, y, color.lerp(RIM_SUN, strength * fall * (1.0 if open_side else 0.6)))


# ------------------------------------------------------------------ fondo
func _battlefield() -> Image:
	var img := _layer()
	_paint_sky(img)
	_paint_hills(img)
	_paint_smoke(img)
	_paint_tower(img)
	_paint_far_army(img)
	_paint_ground(img)
	var props := _layer()
	_paint_props(props)
	_light_edges(props)
	_stack(img, props)
	_paint_grass(img)
	return img


func _paint_sky(img: Image) -> void:
	for y in SIZE.y:
		for x in SIZE.x:
			var to_sun := Vector2(x, y).distance_to(SUN)
			var value := 0.1 + 0.52 * pow(clampf(float(y) / HORIZON, 0.0, 1.0), 1.7)
			value += 0.26 * exp(-maxf(0.0, to_sun - SUN_RADIUS) / 55.0)
			value -= 0.34 * smoothstep(170.0, 400.0, x)
			var cloud := _fbm(x * 0.013 + 3.0, y * 0.075)
			value += (cloud - 0.5) * 0.36
			var color := _ramp(SKY, value, x, y)
			if to_sun < SUN_RADIUS:
				# Bandas de bruma que cortan el sol, mas anchas cuanto mas abajo.
				var depth := (y - SUN.y + SUN_RADIUS) / (SUN_RADIUS * 2.0)
				var haze := _fbm(x * 0.02 + 9.0, y * 0.16 + 4.0)
				if haze < 0.74 - depth * 0.17:
					color = _ramp(SUN_RAMP, 1.0 - depth * 1.15, x, y)
			img.set_pixel(x, y, color)


func _paint_hills(img: Image) -> void:
	var tones := [Color8(92, 38, 56), Color8(62, 27, 49), Color8(41, 20, 41)]
	for i in tones.size():
		for x in SIZE.x:
			var ridge := _fbm(x * (0.012 + i * 0.008) + i * 23.0, i * 7.0)
			var top := HORIZON - roundi((ridge - 0.22) * (62.0 - i * 16.0)) + i * 6
			var tone: Color = tones[i].lerp(SKY[0], 0.6 * smoothstep(190.0, 400.0, x))
			for y in range(maxi(top, 0), SIZE.y):
				img.set_pixel(x, y, tone)


# Columnas de humo de lo que todavia arde, inclinadas por el viento.
func _paint_smoke(img: Image) -> void:
	for plume in [Vector3(187, 112, 12), Vector3(268, 162, 12), Vector3(372, 164, 14)]:
		for y in range(0, int(plume.y)):
			var rise: float = plume.y - y
			var center: float = plume.x + rise * 0.32 + (_noise(rise * 0.045, plume.x) - 0.5) * 24.0
			var half: float = plume.z * 0.4 + rise * 0.2
			for x in range(maxi(0, int(center - half)), mini(SIZE.x, int(center + half) + 1)):
				var edge := 1.0 - absf(x - center) / half
				var body := _fbm(x * 0.09, y * 0.09 + plume.x) + edge * 0.62 - rise * 0.0026
				if body > 0.62:
					var smoke := Color8(33, 18, 36) if body > 0.78 else Color8(50, 25, 44)
					img.set_pixel(x, y, img.get_pixel(x, y).lerp(smoke, 0.72 * clampf(1.25 - rise / 130.0, 0.0, 1.0)))


# La torre a lo lejos: tejados curvos, la cima partida y luz de incendio dentro.
func _paint_tower(img: Image) -> void:
	var tower := _layer()
	var wall := Color8(38, 19, 38)
	var roof := Color8(22, 12, 27)
	var x := 187
	var y := HORIZON + 4
	_polygon(tower, PackedVector2Array([Vector2(x - 32, y), Vector2(x - 25, y - 13), Vector2(x + 25, y - 13), Vector2(x + 32, y)]), Color8(30, 16, 32))
	y -= 13
	for level in 5:
		var half := 20 - level * 3
		var height := 9 if level == 0 else 8
		tower.fill_rect(Rect2i(x - half, y - height, half * 2, height), wall)
		for window in range(-half + 3, half - 3, 6):
			var lit := _hash(window + 40, level) > 0.42
			tower.fill_rect(Rect2i(x + window, y - height + 4, 2, 3), FLAME if lit else roof)
		y -= height
		# Tejado con las puntas levantadas.
		for row in 5:
			var reach := half + 7 - row * 2
			for dx in range(-reach, reach + 1):
				var lift := 2 if absi(dx) > half + 4 else (1 if absi(dx) > half + 1 else 0)
				_dot(tower, x + dx, y + 1 - row - lift, roof)
		y -= 4
	# Cima rota: se arranca una esquina en diagonal y quedan vigas al aire.
	for py in range(0, y + 20):
		for px in range(x - 4, x + 34):
			if px - x > (py - y) * 0.9 + (_hash(px, 5) - 0.5) * 5.0 - 1.0:
				_dot(tower, px, py, CLEAR)
	_stroke(tower, Vector2(x + 1, y + 6), Vector2(x + 5, y - 5), 1, roof)
	_stroke(tower, Vector2(x + 7, y + 13), Vector2(x + 13, y + 3), 1, roof)
	_stroke(tower, Vector2(x - 5, y + 2), Vector2(x - 6, y - 8), 1, roof)
	_light_edges(tower, 0.55)
	_stack(img, tower)


# Lanzas y estandartes diminutos en el horizonte.
func _paint_far_army(img: Image) -> void:
	for i in 74:
		var x := int(_hash(i, 1) * SIZE.x)
		var base := HORIZON + 6 + int(_hash(i, 2) * 8.0)
		var height := 7 + int(_hash(i, 3) * 13.0)
		var lean := (_hash(i, 4) - 0.5) * 9.0
		var tone := Color8(27, 14, 30)
		var top := Vector2(x + lean, base - height)
		_stroke(img, Vector2(x, base), top, 1, tone)
		if i % 4 == 0:
			for row in 8:
				var width := 4 - (1 if _hash(i, row + 9) > 0.5 else 0) - (row / 6) * 2
				for dx in width:
					var cloth := Color8(82, 24, 36) if i % 8 == 0 else Color8(48, 26, 46)
					_dot(img, int(top.x - lean * row / height) + 1 + dx, int(top.y) + row, cloth.lerp(tone, 0.6 * smoothstep(180.0, 380.0, x)))


func _ground_top(x: int) -> int:
	return HORIZON + 9 + roundi((_fbm(x * 0.03, 50.0) - 0.5) * 9.0)


# Loma donde se planta el samurai.
func _mound_top(x: int) -> int:
	var hump := 21.0 * exp(-pow((x - 100.0) / 74.0, 2.0)) + 7.0 * exp(-pow((x - 330.0) / 90.0, 2.0))
	return 228 - roundi(hump + (_fbm(x * 0.07, 80.0) - 0.5) * 5.0)


func _paint_ground(img: Image) -> void:
	for x in SIZE.x:
		var top := _ground_top(x)
		var mound := _mound_top(x)
		for y in range(top, SIZE.y):
			var depth := float(y - top) / (SIZE.y - top)
			var near_sun := exp(-pow((x - SUN.x) / 120.0, 2.0))
			var value := 0.44 - depth * 0.36 + near_sun * 0.24 * (1.0 - depth)
			value += (_fbm(x * 0.05, y * 0.16) - 0.5) * 0.5
			# Charcos que devuelven el rojo del cielo.
			var puddle := _fbm(x * 0.028 + 60.0, y * 0.13)
			if y < mound and y > top + 6 and puddle > 0.64:
				var shine := _fbm(x * 0.05, y * 0.7)
				var glow := SKY[5] if shine > 0.55 else SKY[4]
				img.set_pixel(x, y, glow.lerp(GROUND[1], clampf(1.0 - near_sun * 1.1, 0.12, 0.85)))
				continue
			if y >= mound:
				value = 0.16 + near_sun * 0.1 + (_fbm(x * 0.12, y * 0.2 + 30.0) - 0.5) * 0.42
				if y == mound:
					value += 0.26 + near_sun * 0.4
				elif y == mound + 1:
					value += 0.12
			img.set_pixel(x, y, _ramp(GROUND, value, x, y))


# ------------------------------------------------------------------ restos de la batalla
func _paint_props(img: Image) -> void:
	# Plano medio
	_wheel(img, Vector2(206, 186), 13.0)
	_shield(img, Vector2(38, 195), -4.0)
	_shield(img, Vector2(262, 188), 5.0)
	_shield(img, Vector2(352, 192), -3.0)
	for spear in [
		[52, 192, 43, 140], [144, 196, 150, 146], [168, 190, 163, 144], [236, 198, 250, 150],
		[300, 194, 296, 148], [386, 196, 397, 146], [420, 198, 414, 158],
	]:
		_spear(img, Vector2(spear[0], spear[1]), Vector2(spear[2], spear[3]))
	for arrow in [[70, 188, -4], [76, 190, -6], [128, 189, 5], [186, 196, 5], [193, 193, 7], [282, 198, -5], [320, 196, 6], [372, 200, -6]]:
		_arrow(img, Vector2(arrow[0], arrow[1]), arrow[2])
	# Loma, a los lados del samurai
	_katana(img, Vector2(30, 219), Vector2(37, 187))
	_helmet(img, Vector2(164, 213), LACQUER)
	_katana(img, Vector2(186, 226), Vector2(178, 194))
	_armor(img, Vector2(8, 222))
	_helmet(img, Vector2(262, 223), IRON)
	_katana(img, Vector2(392, 225), Vector2(400, 197))
	_helmet(img, Vector2(422, 224), LACQUER)
	for arrow in [[52, 217, -5], [146, 217, 6], [152, 219, 8], [232, 228, -6], [296, 226, 5], [303, 227, 8], [360, 226, -7]]:
		_arrow(img, Vector2(arrow[0], arrow[1]), arrow[2])


func _spear(img: Image, base: Vector2, top: Vector2) -> void:
	_stroke(img, base, top, 1, WOOD)
	_stroke(img, base + Vector2.RIGHT, top + Vector2.RIGHT, 1, WOOD_DARK)
	var dir := (top - base).normalized()
	_stroke(img, top, top + dir * 8.0, 2, IRON_LIGHT)
	_stroke(img, top + dir * 8.0, top + dir * 10.0, 1, IRON_LIGHT)
	_stroke(img, top - dir * 2.0 - Vector2(1, 0), top - dir * 2.0 + Vector2(2, 0), 1, LACQUER)


func _arrow(img: Image, base: Vector2, lean: float) -> void:
	var top := base + Vector2(lean, -14)
	_stroke(img, base, top, 1, WOOD_LIGHT)
	for i in 4:
		var p := top.lerp(base, i * 0.08)
		_dot(img, roundi(p.x) - 1, roundi(p.y), BONE_CLOTH[2])
		_dot(img, roundi(p.x) + 1, roundi(p.y), BONE_CLOTH[1])


func _katana(img: Image, tip: Vector2, pommel: Vector2) -> void:
	var guard := tip.lerp(pommel, 0.68)
	var side := (pommel - tip).normalized().orthogonal()
	_stroke(img, tip, guard, 2, IRON_LIGHT)
	_stroke(img, tip, guard, 1, Color8(196, 180, 172))
	_stroke(img, guard, pommel, 2, IRON)
	for i in 3:
		var p := guard.lerp(pommel, 0.25 + i * 0.28)
		_dot(img, roundi(p.x), roundi(p.y), BONE_CLOTH[2])
	_stroke(img, guard - side * 3.0, guard + side * 3.0, 2, GOLD)


# Escudo de tablones clavado en tierra, con flechas.
func _shield(img: Image, base: Vector2, lean: float) -> void:
	for x in range(-9, 10):
		var chipped := int(_hash(x + int(base.x), 3) * 6.0) if x > 1 else int(_hash(x, 8) * 2.0)
		for y in range(0, 27 - chipped):
			var px := roundi(base.x + x + lean * y / 27.0)
			var plank := posmod(x + 9, 6)
			var tone := WOOD_DARK if plank == 0 else (WOOD if _hash(x, y / 5) > 0.3 else WOOD.lerp(WOOD_LIGHT, 0.4))
			if y == 6 or y == 19:
				tone = WOOD_DARK
			_dot(img, px, roundi(base.y) - y, tone)
	for hit in [Vector2(-4, -17), Vector2(3, -11)]:
		var at: Vector2 = base + hit
		_stroke(img, at, at + Vector2(-8, -7), 1, WOOD_LIGHT)
		_stroke(img, at + Vector2(-9, -7), at + Vector2(-7, -8), 1, BONE_CLOTH[2])


# Rueda de carro medio hundida y sin algunos radios.
func _wheel(img: Image, center: Vector2, radius: float) -> void:
	for i in 8:
		if i in [1, 6]:
			continue
		var dir := Vector2.from_angle(i * TAU / 8.0 + 0.2)
		_stroke(img, center, center + dir * radius, 2, WOOD)
	for y in range(-16, 17):
		for x in range(-16, 17):
			var p := Vector2(x, y)
			var gap := absf(angle_difference(p.angle(), -0.75)) < 0.28
			if p.length() < 3.4:
				_dot(img, int(center.x) + x, int(center.y) + y, WOOD_LIGHT)
			elif absf(p.length() - radius) < 1.7 and not gap:
				_dot(img, int(center.x) + x, int(center.y) + y, WOOD_DARK if p.length() > radius else WOOD)
	for y in range(8, 17):
		for x in range(-16, 17):
			_dot(img, int(center.x) + x, int(center.y) + y, CLEAR)


# Kabuto caido: cuenco, cuernos dorados y laminas del cuello.
func _helmet(img: Image, base: Vector2, color: Color) -> void:
	var x := int(base.x)
	var y := int(base.y)
	for row in 9:
		var half := roundi(sqrt(81.0 - pow(8.0 - row, 2.0)) * 0.85)
		for dx in range(-half, half + 1):
			_dot(img, x + dx, y - 13 + row, color.darkened(0.35) if posmod(dx, 4) == 0 else color)
	for row in 5:
		for dx in range(-9 - row, 10 + row):
			if absi(dx) > 3 or row < 1:
				_dot(img, x + dx, y - 4 + row, color.darkened(0.5) if row % 2 == 0 else color.darkened(0.15))
	for row in range(1, 5):
		for dx in range(-3, 4):
			_dot(img, x + dx, y - 4 + row, Color8(10, 6, 14))
	for side in [-1, 1]:
		_stroke(img, base + Vector2(side * 2, -6), base + Vector2(side * 7, -11), 2, GOLD)
		_stroke(img, base + Vector2(side * 7, -11), base + Vector2(side * 9, -19), 1, GOLD)


# Peto de laminas tirado en el suelo.
func _armor(img: Image, base: Vector2) -> void:
	for row in 17:
		var half := 9 + row / 6 - (3 if row < 3 else 0)
		for dx in range(-half, half + 1):
			var tone := LACQUER if row % 4 != 3 else Color8(38, 12, 22)
			if row % 4 == 1 and posmod(dx, 4) == 0:
				tone = GOLD.darkened(0.25)
			_dot(img, int(base.x) + dx + row / 5, int(base.y) - 16 + row, tone)


func _paint_grass(img: Image) -> void:
	for i in 210:
		var x := int(_hash(i, 21) * SIZE.x)
		var near := i % 3 != 0
		var base := _mound_top(x) + 1 if near else _ground_top(x) + 4 + int(_hash(i, 25) * 26.0)
		var height := 3 + int(_hash(i, 22) * (7.0 if near else 4.0))
		var tone := GROUND[1] if near else GROUND[2]
		_stroke(img, Vector2(x, base), Vector2(x + 1 + _hash(i, 23) * 4.0, base - height), 1, tone)


# ------------------------------------------------------------------ estandartes y fuego
func _banners() -> Image:
	var sheet := Image.create_empty(SIZE.x * SHEET_COLUMNS, SIZE.y * FRAMES / SHEET_COLUMNS, false, Image.FORMAT_RGBA8)
	for frame in FRAMES:
		var img := _layer()
		var phase := frame * TAU / FRAMES
		_fire(img, Vector2(181, 193), 8, frame)
		_fire(img, Vector2(4, 197), 7, frame + 3)
		_banner(img, Vector2(60, 200), Vector2(56, 96), 74.0, 15.0, INDIGO_CLOTH, 1, phase + 2.0)
		_banner(img, Vector2(145, 203), Vector2(153, 74), 84.0, 19.0, BONE_CLOTH, 2, phase)
		_banner(img, Vector2(22, 214), Vector2(12, 58), 98.0, 22.0, RED_CLOTH, 3, phase + 4.0)
		_broken_banner(img, phase)
		_light_edges(img, 0.5)
		sheet.blit_rect(img, Rect2i(Vector2i.ZERO, SIZE), Vector2i(frame % SHEET_COLUMNS, frame / SHEET_COLUMNS) * SIZE)
	return sheet


# Nobori: asta con travesano y pano largo, rasgado y agujereado, que ondea a la derecha.
func _banner(img: Image, base: Vector2, top: Vector2, length: float, width: float, cloth: Array[Color], kind: int, phase: float) -> void:
	var down := (base - top).normalized()
	_stroke(img, base, top, 2, WOOD_DARK)
	_stroke(img, base, top, 1, WOOD_LIGHT)
	_stroke(img, top + down * 4.0 - Vector2(2, 0), top + down * 4.0 + Vector2(width + 2.0, 0), 1, WOOD_LIGHT)
	_dot(img, int(top.x), int(top.y) - 1, GOLD)
	_cloth(img, top + down * 5.0 + Vector2(2, 0), down, length, width, cloth, kind, phase)


func _cloth(img: Image, origin: Vector2, down: Vector2, length: float, width: float, cloth: Array[Color], kind: int, phase: float) -> void:
	for row in int(length * 2.0):
		for col in int(width * 2.0):
			var u := col / (width * 2.0)
			var v := row / (length * 2.0)
			if _is_torn(u, v, width, length, kind):
				continue
			# El travesano sujeta arriba; abajo el viento la levanta mas.
			var loose := u * smoothstep(0.0, 0.5, v)
			var wave := phase - v * 7.0 - u * 2.4
			var p := origin + down * (v * length) + Vector2(u * width, 0.0)
			p += Vector2(sin(wave) * 3.0 * loose + v * v * u * 7.0, cos(wave) * 1.4 * loose)
			var light := 0.6 + 0.34 * cos(wave) * smoothstep(0.0, 0.3, v) - v * 0.16 + (_noise(u * 6.0, v * 22.0 + kind) - 0.5) * 0.3
			var tone := cloth[clampi(roundi(light * 3.0), 0, 3)]
			if _has_crest(u, v, width, length, kind):
				tone = RED_CLOTH[clampi(roundi(light * 2.4), 0, 3)] if kind == 2 else BONE_CLOTH[clampi(roundi(light * 2.6), 0, 3)]
			_dot(img, roundi(p.x), roundi(p.y), tone)


func _is_torn(u: float, v: float, width: float, length: float, kind: int) -> bool:
	# Bajo hecho jirones: tiras de distinto largo.
	var strip := floori(u * width / 3.0)
	var hem := 0.68 + _hash(strip, kind * 11) * 0.32 - absf(fposmod(u * width / 3.0, 1.0) - 0.5) * 0.09
	if v > hem:
		return true
	# Borde libre comido.
	if u > 1.0 - 0.34 * maxf(0.0, _noise(v * 17.0, kind * 5.0) - 0.4) * 1.6:
		return true
	# Tajos en diagonal y agujeros.
	var x := u * width
	var y := v * length
	var cut := y - length * (0.5 + _hash(kind, 2) * 0.1) + x * 0.8
	if u > 0.4 and cut > 0.0 and cut < 3.0 * (u - 0.3):
		return true
	for i in 4:
		var hole := Vector2(_hash(kind, 30 + i) * width, (0.34 + _hash(kind, 40 + i) * 0.42) * length)
		if Vector2(x - hole.x, (y - hole.y) * 0.6).length() < 0.8 + _hash(kind, 50 + i) * 1.6:
			return true
	return false


# Emblemas inventados: luna, tres franjas y monte.
func _has_crest(u: float, v: float, width: float, length: float, kind: int) -> bool:
	var p := Vector2((u - 0.5) * width, v * length - length * 0.2)
	var r := width * 0.32
	match kind:
		1:
			return p.length() < r and p.distance_to(Vector2(r * 0.55, -r * 0.3)) > r * 0.8
		2:
			return absf(p.x) < r + 1.0 and absf(p.y) < 7.5 and fposmod(p.y + 7.5, 5.5) < 3.2
		_:
			var ring := p.length() < r + 1.0 and p.length() > r - 0.8
			return ring or (p.y < r * 0.45 and p.y > absf(p.x) * 1.5 - r * 0.6)


# Asta partida: la punta cuelga y el pano se arrastra por el suelo.
func _broken_banner(img: Image, phase: float) -> void:
	var base := Vector2(198, 226)
	var snap := Vector2(201, 190)
	_stroke(img, base, snap, 2, WOOD)
	_stroke(img, snap, snap + Vector2(-1, -4), 1, WOOD_LIGHT)
	_stroke(img, snap + Vector2(2, 0), snap + Vector2(3, -3), 1, WOOD_LIGHT)
	var tip := Vector2(240, 222)
	_stroke(img, snap + Vector2(1, 1), tip, 2, WOOD)
	for i in 84:
		var t := i / 84.0
		var from := (snap + Vector2(3, 3)).lerp(tip, t)
		var drop := (13.0 + _hash(i / 6, 77) * 11.0) * (1.0 - t * 0.45)
		for step in int(drop):
			if _noise(i * 0.16, step * 0.22) > 0.82:
				continue
			var sway := sin(phase - step * 0.24 + t * 3.0) * step / drop * 1.6
			var light := 1.6 + cos(t * 17.0 + step * 0.12) * 1.1 - step * 0.05
			_dot(img, roundi(from.x + sway), mini(roundi(from.y) + step, 233), RED_CLOTH[clampi(roundi(light), 0, 3)])


func _fire(img: Image, base: Vector2, width: int, frame: int) -> void:
	for dx in range(-width, width + 1):
		var spread := 1.0 - pow(absf(dx) / float(width + 1), 1.6)
		# Dos vueltas de una onda por ciclo: el bucle cierra sin saltos.
		var flick := 0.62 + 0.24 * sin(frame * TAU / FRAMES + dx * 1.3) + 0.14 * sin(frame * TAU * 2.0 / FRAMES + dx * 2.9)
		var height := spread * flick * width * 2.2
		for dy in int(height):
			var heat := dy / height
			var tone := EMBER if heat < 0.3 and spread > 0.5 else (FLAME if heat < 0.66 else FLAME_DARK)
			_dot(img, int(base.x) + dx, int(base.y) - dy, tone)
	_stroke(img, base + Vector2(-width - 2, 1), base + Vector2(width + 1, -3), 2, WOOD_DARK)
	_stroke(img, base + Vector2(-width + 1, -3), base + Vector2(width + 2, 1), 2, WOOD_DARK)


# ------------------------------------------------------------------ samurai
func _samurai() -> Image:
	_base = _load_image(BASE)
	_split()
	# La espada sigue por debajo de la capa, para que no se separen cuando ondea.
	for p: Vector2i in _tail.keys():
		if p.x == 16:
			for x in range(17, 24):
				_tail[Vector2i(x, p.y)] = BLACK
	var cell := FIGURE_RECT.size * 2
	var sheet := Image.create_empty(cell.x * SHEET_COLUMNS, cell.y * FRAMES / SHEET_COLUMNS, false, Image.FORMAT_RGBA8)
	for frame in FRAMES:
		var figure := _figure("down", {
			"phase": frame * TAU / FRAMES,
			"shear": 3.0,
			"flutter": 2.4,
			"charm": 1.3,
			"drag": 1.6,
			"tail": 0.0,  # es la espada envainada: rigida, no ondea con la capa
		}).get_region(FIGURE_RECT)
		var big := _smooth_double(figure)
		_sun_rim(big)
		sheet.blit_rect(big, Rect2i(Vector2i.ZERO, cell), Vector2i(frame % SHEET_COLUMNS, frame / SHEET_COLUMNS) * cell)
	return sheet


# Scale2x: dobla la resolucion redondeando las diagonales, sin inventar colores.
func _smooth_double(img: Image) -> Image:
	var w := img.get_width()
	var h := img.get_height()
	var out := Image.create_empty(w * 2, h * 2, false, Image.FORMAT_RGBA8)
	for y in h:
		for x in w:
			var c := img.get_pixel(x, y)
			var up := img.get_pixel(x, maxi(y - 1, 0))
			var down := img.get_pixel(x, mini(y + 1, h - 1))
			var left := img.get_pixel(maxi(x - 1, 0), y)
			var right := img.get_pixel(mini(x + 1, w - 1), y)
			var smooth := up != down and left != right
			out.set_pixel(x * 2, y * 2, left if smooth and left == up else c)
			out.set_pixel(x * 2 + 1, y * 2, right if smooth and up == right else c)
			out.set_pixel(x * 2, y * 2 + 1, left if smooth and left == down else c)
			out.set_pixel(x * 2 + 1, y * 2 + 1, right if smooth and down == right else c)
	return out


# El borde claro del juego pasa a ser luz del atardecer, mas fuerte arriba.
func _sun_rim(img: Image) -> void:
	for y in img.get_height():
		for x in img.get_width():
			if img.get_pixel(x, y).is_equal_approx(RIM):
				var fade := float(y) / img.get_height()
				img.set_pixel(x, y, Color8(255, 176, 104).lerp(Color8(150, 58, 54), fade))
