extends SceneTree

# Hoja del samurai (el jugador) a partir de su dibujo de referencia a tamano nativo.
#  - assets/characters/samurai/samurai_base.png: el dibujo original, sin fondo (54x61).
#  - assets/characters/samurai/samurai.png: 17 columnas (4 reposo, 6 caminar, 4 tajo,
#    3 lanzar) x 3 filas (de lado, abajo, arriba), celdas de 160x160.
# El dibujo se separa en piezas (sombrero, adornos, cabeza, capa, espada y piernas) y cada
# fotograma las vuelve a montar movidas. El primer reposo hacia abajo es el original
# con un borde claro.
# Ejecutar: godot --headless --path . --script res://tools/make_samurai.gd

const Catalog := preload("res://interfaz/catalog.gd")
const BASE := "res://assets/characters/samurai/samurai_base.png"
const OUT := "res://assets/characters/samurai/samurai.png"
const CELL := 160
const ORIGIN := Vector2i(50, 49)  # donde cae la esquina del dibujo base dentro de la celda
const COLUMNS := 17
const VIEWS := ["side", "down", "up"]

const BLACK := Color8(0, 0, 0)
const LINING := Color8(30, 30, 30)
const CAPE_DARK := Color8(46, 46, 46)
const CAPE := Color8(56, 56, 56)
const RIM := Color8(120, 156, 142)  # borde claro: sin el, el negro se pierde en el suelo oscuro
const WHITE := Color8(255, 255, 255)
const STEEL := Color8(176, 190, 188)
const SLASH_MID := Color8(168, 214, 196)
const SLASH_DARK := Color8(62, 120, 100)

# Columnas de cada adorno que cuelga del sombrero.
const CHARMS := [Vector2i(13, 15), Vector2i(18, 20), Vector2i(25, 27), Vector2i(37, 39), Vector2i(40, 42), Vector2i(46, 48)]
const HAT_BOTTOM := 10
const CHARM_BOTTOM := 25
const HIP := 50
const FOOT := 60
const LEGS := [21, 37]
const SLASH_RADIUS := 56.0
const BLADE := 30.0
const PIVOT := Vector2(30, 38)  # centro del tajo, en coordenadas del dibujo base

var _base: Image
var _star: Image
# Piezas: posicion en el dibujo base -> color.
var _hat := {}
var _head := {}
var _smile := {}
var _sword := {}
var _capes := {}
var _charms: Array[Dictionary] = []


func _initialize() -> void:
	_base = _load_image(BASE)
	_star = _load_image(Catalog.ICON_SHEET.resource_path).get_region(Rect2i(Catalog.icon_rect("shuriken")))
	_split()

	var sheet := Image.create_empty(CELL * COLUMNS, CELL * VIEWS.size(), false, Image.FORMAT_RGBA8)
	for row in VIEWS.size():
		var frames: Array[Image] = []
		for i in 4:
			frames.append(_idle(VIEWS[row], i))
		for i in 6:
			frames.append(_walk(VIEWS[row], i))
		for i in 4:
			frames.append(_slash(VIEWS[row], i))
		for i in 3:
			frames.append(_throw(VIEWS[row], i))
		for col in frames.size():
			sheet.blit_rect(frames[col], Rect2i(0, 0, CELL, CELL), Vector2i(col, row) * CELL)
	print("SAMURAI OK: ", error_string(sheet.save_png(OUT)))
	quit()


func _load_image(path: String) -> Image:
	var img := Image.load_from_file(ProjectSettings.globalize_path(path))
	img.convert(Image.FORMAT_RGBA8)
	return img


# --- Separar el dibujo en piezas ---

func _split() -> void:
	for i in CHARMS.size():
		_charms.append({})
	var cape := {}
	for y in _base.get_height():
		for x in _base.get_width():
			var color := _base.get_pixel(x, y)
			if color.a == 0.0:
				continue
			var p := Vector2i(x, y)
			if y <= HAT_BOTTOM:
				_hat[p] = color
				continue
			var charm := _charm_at(p) if color == WHITE else -1
			if charm >= 0:
				_charms[charm][p] = WHITE
				if x > 23 and x < 40 and y > 18:
					cape[p] = cape.get(p + Vector2i.LEFT, CAPE_DARK)
				elif x < 28 and x > 23:
					_head[p] = BLACK
			elif y < 19 and (color == BLACK or color == WHITE):
				_head[p] = BLACK
				if color == WHITE:
					_smile[p] = WHITE
			elif x < 17:
				_sword[p] = BLACK
			elif y > 52 and color == BLACK:
				pass  # piernas: se dibujan aparte para poder moverlas
			else:
				cape[p] = color
	_capes["down"] = cape
	_capes["side"] = _narrow(cape)
	_capes["up"] = _back(cape)


func _charm_at(p: Vector2i) -> int:
	if p.y > CHARM_BOTTOM:
		return -1
	for i in CHARMS.size():
		if p.x >= CHARMS[i].x and p.x <= CHARMS[i].y:
			return i
	return -1


# De lado la capa es mas estrecha: se quitan columnas de la espalda.
func _narrow(cape: Dictionary) -> Dictionary:
	var removed := [19, 22, 25, 28, 31]
	var out := {}
	for p: Vector2i in cape:
		if p.x in removed:
			continue
		var skipped := removed.filter(func(x): return x > p.x).size()
		out[p + Vector2i(skipped - 1, 0)] = cape[p]
	return out


# De espaldas la capa va cerrada: sin abertura ni broche, con pliegues y bajo rasgado.
func _back(cape: Dictionary) -> Dictionary:
	var hem := [54, 52, 53, 50, 52, 55, 53, 51, 54]
	var out := {}
	for y in range(17, 57):
		var xs := []
		for p: Vector2i in cape:
			if p.y == y:
				xs.append(p.x)
		if xs.is_empty():
			continue
		for x in range(xs.min(), xs.max() + 1):
			var p := Vector2i(x, y)
			if x > 21 and x < 38:
				if y > hem[(x / 2) % hem.size()]:
					continue
				var fold: bool = y > 27 and (x == 25 + (y - 27) / 12 or x == 34 - (y - 27) / 14)
				out[p] = CAPE_DARK if fold or y < 22 else CAPE
			elif cape.has(p):
				out[p] = cape[p]
	return out


# --- Montar un fotograma ---

# pose: bob (baja el cuerpo), lean (adelanta cabeza y sombrero), shear (hacia donde vuela la
# capa), flutter y phase (ondeo), charm (vaiven de los adornos),
# feet (desplazamiento de cada pie).
func _figure(view: String, pose: Dictionary) -> Image:
	var img := Image.create_empty(CELL, CELL, false, Image.FORMAT_RGBA8)
	var bob := Vector2i(0, pose.get("bob", 0))
	var lean := Vector2i(pose.get("lean", 0), 0) + bob
	var phase: float = pose.get("phase", 0.0)
	var feet: Array = pose.get("feet", [Vector2i.ZERO, Vector2i.ZERO])

	if view != "up":
		_draw_part(img, _hidden_grip(), bob + Vector2i(4 if view == "side" else 0, 0))
		_draw_part(img, _sword, bob + Vector2i(4 if view == "side" else 0, 0))
	for i in 2:
		_draw_leg(img, LEGS[i] + (2 - 4 * i if view == "side" else 0), feet[i], bob.y)
	var cape: Dictionary = _capes[view]
	for p: Vector2i in cape:
		var depth := maxf(0.0, (p.y - 24) / 32.0)
		var dx: float = pose.get("shear", 0.0) * depth + pose.get("flutter", 0.0) * depth * sin(phase - p.y * 0.2)
		_put(img, p + Vector2i(roundi(dx), 0) + bob, cape[p])
	if view == "up":
		_draw_part(img, _sword, bob + Vector2i(13, 0))
	_draw_part(img, _head, lean)
	if view != "up":
		_draw_part(img, _smile, lean)
	for i in _charms.size():
		for p: Vector2i in _charms[i]:
			var swing: float = pose.get("charm", 0.0) * sin(phase - i * 0.9) + pose.get("drag", 0.0)
			_put(img, p + Vector2i(roundi(swing * (p.y - HAT_BOTTOM) / 12.0), 0) + lean, WHITE)
	_draw_part(img, _hat, lean)
	_add_rim(img)
	return img


# Contorno de un pixel por fuera de todo lo oscuro (los adornos blancos ya se ven solos).
func _add_rim(img: Image) -> void:
	var source: Image = img.duplicate()
	for y in range(1, CELL - 1):
		for x in range(1, CELL - 1):
			if source.get_pixel(x, y).a > 0.0:
				continue
			for side in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
				var near := source.get_pixelv(Vector2i(x, y) + side)
				if near.a > 0.0 and near.v < 0.5:
					img.set_pixel(x, y, RIM)
					break


func _put(img: Image, p: Vector2i, color: Color) -> void:
	var at := p + ORIGIN
	if at.x >= 0 and at.y >= 0 and at.x < CELL and at.y < CELL:
		img.set_pixelv(at, color)


func _draw_part(img: Image, part: Dictionary, offset: Vector2i) -> void:
	for p: Vector2i in part:
		_put(img, p + offset, part[p])


# La espada envainada es rigida: se mueve entera con el cuerpo, nunca ondea. Este tramo
# sigue por debajo de la capa para que no se separen cuando la capa se mueve.
func _hidden_grip() -> Dictionary:
	var grip := {}
	for p: Vector2i in _sword:
		if p.x == 16:
			for x in range(17, 24):
				grip[Vector2i(x, p.y)] = BLACK
	return grip


func _draw_leg(img: Image, x: int, foot: Vector2i, bob: int) -> void:
	var bottom := FOOT + foot.y
	for y in range(HIP + bob, bottom + 1):
		var t := float(y - HIP) / (FOOT - HIP)
		var left := x + roundi(foot.x * t)
		for i in (3 if t < 0.65 else 2):
			_put(img, Vector2i(left + i, y), BLACK)


# --- Animaciones ---

func _idle(view: String, i: int) -> Image:
	return _figure(view, {
		"bob": 1 if i == 2 else 0,
		"phase": i * TAU / 4.0,
		"charm": 1.0 if i > 0 else 0.0,
	})


func _walk(view: String, i: int) -> Image:
	var phase := i * TAU / 6.0
	var feet := []
	for leg in 2:
		var step := phase + leg * PI
		var lift := -roundi(maxf(0.0, sin(step)) * 4.0)
		feet.append(Vector2i(roundi(-cos(step) * 6.0) if view == "side" else 0, lift))
	var side := view == "side"
	return _figure(view, {
		"bob": 1 if i % 3 == 0 else 0,
		"lean": 2 if side else 0,
		"shear": -6.0 if side else 0.0,
		"flutter": 2.0,
		"phase": phase,
		"charm": 1.6,
		"drag": -2.0 if side else 0.0,
		"feet": feet,
	})


func _lunge(view: String, forward: int, i: int) -> Image:
	var side := view == "side"
	return _figure(view, {
		"bob": 1 if forward > 0 else 0,
		"lean": forward * 2 if side else 0,
		"shear": -5.0 * forward if side else 0.0,
		"flutter": 2.5,
		"phase": i * 1.7,
		"charm": 2.0,
		"drag": -3.0 * forward if side else 0.0,
		"feet": [Vector2i(-6, 0), Vector2i(6, 0)] if side else [Vector2i(-2, 0), Vector2i(2, 0)],
	})


# Tajo: carga, arco completo, arco que se apaga y remate. Angulos en grados (0 = derecha,
# 90 = abajo).
func _slash(view: String, i: int) -> Image:
	var from: float = {"side": -105.0, "down": -5.0, "up": 185.0}[view]
	var to: float = {"side": 60.0, "down": 175.0, "up": 355.0}[view]
	var figure := _lunge(view, -1 if i == 0 else 1, i)
	var angle: float = [from - 25.0, to - 15.0, to, to + 5.0][i]
	var fx := Image.create_empty(CELL, CELL, false, Image.FORMAT_RGBA8)
	_draw_sword(fx, angle)
	_add_rim(fx)
	if i == 1:
		_draw_arc(fx, from, to, 21.0, false)
	elif i == 2:
		_draw_arc(fx, lerpf(from, to, 0.35), to, 11.0, true)
	var out := fx if view == "up" else figure
	out.blend_rect(figure if view == "up" else fx, Rect2i(0, 0, CELL, CELL), Vector2i.ZERO)
	return out


# Media luna: fina donde empieza el tajo y gruesa donde va la hoja.
func _draw_arc(img: Image, from: float, to: float, thickness: float, fading: bool) -> void:
	for y in CELL:
		for x in CELL:
			var v := Vector2(Vector2i(x, y) - ORIGIN) - PIVOT
			var t := fposmod(rad_to_deg(v.angle()) - from, 360.0) / (to - from)
			if t > 1.0:
				continue
			var width := thickness * pow(t, 0.8) * minf(1.0, (1.0 - t) * 7.0)
			var inside := (SLASH_RADIUS - v.length()) / maxf(width, 0.01)
			if inside < 0.0 or inside > 1.0:
				continue
			if fading and (x + y) % 2 == 0 and inside > 0.4:
				continue
			var color := WHITE if inside < 0.45 else (SLASH_MID if inside < 0.75 else SLASH_DARK)
			if fading:
				color = SLASH_MID if inside < 0.4 else SLASH_DARK
			img.set_pixel(x, y, color)


func _draw_sword(img: Image, degrees: float) -> void:
	var dir := Vector2.from_angle(deg_to_rad(degrees))
	var hand := PIVOT + dir * 22.0
	_line(img, PIVOT + Vector2(0, -4), hand, 3, BLACK)
	_line(img, hand + dir * 2.0, hand + dir * (BLADE + 2.0), 2, STEEL)
	_line(img, hand + dir * 2.0, hand + dir * (BLADE + 2.0), 1, WHITE)
	var guard := dir.orthogonal() * 2.0
	_line(img, hand + dir - guard, hand + dir + guard, 2, Color8(26, 47, 40))


func _line(img: Image, from: Vector2, to: Vector2, width: int, color: Color) -> void:
	var steps := ceili(from.distance_to(to))
	for i in steps + 1:
		var p := Vector2i(from.lerp(to, float(i) / steps).round())
		for dy in width:
			for dx in width:
				_put(img, p + Vector2i(dx, dy) - Vector2i.ONE * (width / 2), color)


# Lanzar: carga con el shuriken en la mano, suelta estirando el brazo y remate.
func _throw(view: String, i: int) -> Image:
	var figure := _lunge(view, -1 if i == 0 else 1, i)
	var aim: float = {"side": 0.0, "down": 90.0, "up": -62.0}[view]
	# De espaldas lanza con el brazo por fuera del sombrero, para que se vea.
	var shoulder := PIVOT + (Vector2(12, -8) if view == "up" else Vector2(0, -4))
	var degrees: float = [-150.0 if view != "up" else -30.0, aim, aim + 35.0][i]
	var dir := Vector2.from_angle(deg_to_rad(degrees))
	var hand: Vector2 = shoulder + dir * [22.0, 28.0, 24.0][i]
	var arm := Image.create_empty(CELL, CELL, false, Image.FORMAT_RGBA8)
	_line(arm, shoulder, hand, 3, BLACK)
	_add_rim(arm)
	if i == 0:
		arm.blend_rect(_star, Rect2i(0, 0, 16, 16), Vector2i(hand + dir * 5.0) + ORIGIN - Vector2i(8, 8))
	var out := arm if view == "up" else figure
	out.blend_rect(figure if view == "up" else arm, Rect2i(0, 0, CELL, CELL), Vector2i.ZERO)
	return out
