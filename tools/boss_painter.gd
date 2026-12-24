extends SceneTree

# Piezas comunes para dibujar jefes por poses: volumenes con luz, contornos,
# orbes de energia y disolucion. Lo usan make_angel_boss.gd y
# make_specter_boss.gd (extienden este script).

const LIGHT := Vector3(-0.46, -0.72, 0.52)

var cell := Vector2i(240, 240)
var outline := Color8(14, 9, 16)  # borde exterior
var line := Color8(14, 9, 16)  # trazo entre piezas

var _img: Image
var _solid := PackedByteArray()  # 1 donde hay cuerpo (no brillo)


func _clear() -> void:
	_img = Image.create_empty(cell.x, cell.y, false, Image.FORMAT_RGBA8)
	_solid.resize(cell.x * cell.y)
	_solid.fill(0)


# Pinta y guarda una hoja, y termina el script.
func _save_sheet(path: String, poses: Array, cols: int, draw: Callable) -> void:
	quit(0 if _write_sheet(path, poses, cols, draw) else 1)


# Pinta cada pose en su celda y guarda la hoja; false si no se pudo guardar.
func _write_sheet(path: String, poses: Array, cols: int, draw: Callable) -> bool:
	var rows := ceili(float(poses.size()) / cols)
	var sheet := Image.create_empty(cell.x * cols, cell.y * rows, false, Image.FORMAT_RGBA8)
	for i in poses.size():
		_clear()
		draw.call(poses[i])
		sheet.blit_rect(_img, Rect2i(Vector2i.ZERO, cell), Vector2i((i % cols) * cell.x, (i / cols) * cell.y))
	var err := sheet.save_png(path)
	if err != OK:
		push_error("No se pudo guardar %s: %s" % [path, error_string(err)])
		return false
	print("%s: %d fotogramas, %s" % [path.get_file(), poses.size(), sheet.get_size()])
	return true


# Dos huesos: devuelve la articulacion entre a y b.
func _joint(a: Vector2, b: Vector2, l1: float, l2: float, side: float) -> Vector2:
	var d := clampf(a.distance_to(b), absf(l1 - l2) + 0.5, l1 + l2 - 0.1)
	var x := (l1 * l1 - l2 * l2 + d * d) / (2.0 * d)
	var dir := (b - a).normalized()
	return a + dir * x + dir.orthogonal() * side * sqrt(maxf(0.0, l1 * l1 - x * x))


# ---------------------------------------------------------------- formas (SDF)
# Conos redondeados [a, b, ra, rb] fundidos; tuft = mechones en el borde.
func _cones(list: Array, blend: float, tuft: float) -> Dictionary:
	var box := Rect2(list[0][0], Vector2.ZERO)
	for c in list:
		box = box.merge(Rect2(c[0], Vector2.ZERO).grow(c[2])).merge(Rect2(c[1], Vector2.ZERO).grow(c[3]))
	var r := Rect2i(box.grow(4.0))
	var sd := PackedFloat32Array()
	sd.resize(r.size.x * r.size.y)
	for y in r.size.y:
		for x in r.size.x:
			var q := Vector2(r.position + Vector2i(x, y))
			var d := 1e6
			for c in list:
				var ab: Vector2 = c[1] - c[0]
				var t := clampf((q - c[0]).dot(ab) / maxf(ab.length_squared(), 0.001), 0.0, 1.0)
				var e: float = q.distance_to(c[0] + ab * t) - lerpf(c[2], c[3], t)
				if blend > 0.0:
					var h := maxf(blend - absf(d - e), 0.0) / blend
					d = minf(d, e) - h * h * blend * 0.25
				else:
					d = minf(d, e)
			if tuft > 0.0:
				d += tuft * (_noise(q.x * 0.3, q.y * 0.12) - 0.45) * 2.0
			sd[y * r.size.x + x] = d
	return {"rect": r, "sd": sd}


func _poly(pts: PackedVector2Array) -> Dictionary:
	var box := Rect2(pts[0], Vector2.ZERO)
	for q in pts:
		box = box.expand(q)
	var r := Rect2i(box.grow(3.0))
	var sd := PackedFloat32Array()
	sd.resize(r.size.x * r.size.y)
	for y in r.size.y:
		for x in r.size.x:
			var q := Vector2(r.position + Vector2i(x, y))
			var d := 1e6
			for i in pts.size():
				d = minf(d, q.distance_to(Geometry2D.get_closest_point_to_segment(q, pts[i], pts[(i + 1) % pts.size()])))
			sd[y * r.size.x + x] = -d if Geometry2D.is_point_in_polygon(q, pts) else d
	return {"rect": r, "sd": sd}


# Contorno curvo que pasa por los puntos.
func _smooth(t: Transform2D, pts: Array) -> PackedVector2Array:
	var out := PackedVector2Array()
	var n := pts.size()
	for i in n:
		for k in 3:
			var a: Vector2 = pts[i]
			out.append(t * a.cubic_interpolate(pts[(i + 1) % n], pts[(i - 1 + n) % n], pts[(i + 2) % n], k / 3.0))
	return out


# ------------------------------------------------------------------- pintado
# Volumen a partir de la distancia al borde, luz arriba a la izquierda.
func _paint(f: Dictionary, ramp: Array[Color], bevel: float, grain: float) -> void:
	var r: Rect2i = f["rect"]
	var w := r.size.x
	var sd: PackedFloat32Array = f["sd"]
	var hgt := PackedFloat32Array()
	hgt.resize(sd.size())
	for i in sd.size():
		var k := 1.0 - clampf(-sd[i] / bevel, 0.0, 1.0)
		hgt[i] = bevel * sqrt(1.0 - k * k)
	var light := LIGHT.normalized()
	for y in range(1, r.size.y - 1):
		for x in range(1, w - 1):
			var i := y * w + x
			var q := r.position + Vector2i(x, y)
			if sd[i] > 0.0 or not _inside(q):
				continue
			var nx := hgt[i - 1] - hgt[i + 1]
			var ny := hgt[i - w] - hgt[i + w]
			var s := Vector3(nx, ny, 2.0).normalized().dot(light) * 0.62 + 0.3
			if grain > 0.0:
				s += grain * 2.0 * (_noise(q.x * 0.35, q.y * 0.14) - 0.5)
			if f.has("rings") and posmod(q.y + int(q.x * 0.4), 5) == 0:
				s -= 0.2
			var c := ramp[clampi(int(s * ramp.size()), 0, ramp.size() - 1)]
			# Trazo oscuro entre piezas, solo por el lado en sombra.
			if sd[i] > -1.0 and nx + ny > -0.2 and bevel > 3.5:
				c = line
			_put(q, c)


func _dark(f: Dictionary, c: Color) -> void:
	var r: Rect2i = f["rect"]
	for y in r.size.y:
		for x in r.size.x:
			if f["sd"][y * r.size.x + x] <= 0.0 and _inside(r.position + Vector2i(x, y)):
				_put(r.position + Vector2i(x, y), c)


func _put(q: Vector2i, c: Color) -> void:
	_img.set_pixelv(q, c)
	_solid[q.y * cell.x + q.x] = 1


func _inside(q: Vector2i) -> bool:
	return q.x >= 0 and q.y >= 0 and q.x < cell.x and q.y < cell.y


func _outline() -> void:
	var src := _img.duplicate() as Image
	for y in cell.y:
		for x in cell.x:
			if src.get_pixel(x, y).a > 0.0:
				continue
			for o in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
				var q: Vector2i = Vector2i(x, y) + o
				if _inside(q) and _solid[q.y * cell.x + q.x] == 1:
					_img.set_pixel(x, y, outline)
					break


# Orbe de luz por anillos de color, con borde irregular.
func _orb(center: Vector2, radius: float, ramp: Array[Color], phase: float) -> void:
	var r := Rect2i(Rect2(center, Vector2.ZERO).grow(radius + 3.0))
	for y in r.size.y:
		for x in r.size.x:
			var q := r.position + Vector2i(x, y)
			var v := Vector2(q) - center
			var k := 1.0 - v.length() / radius + 0.16 * (_noise(v.angle() * 2.2 + 20.0, v.length() * 0.2 - phase * 6.0) - 0.5)
			if k > 0.0 and _inside(q):
				_img.set_pixelv(q, ramp[clampi(int(k * 1.25 * ramp.size()), 0, ramp.size() - 1)])
				_solid[q.y * cell.x + q.x] = 0


# Destello de cuatro puntas.
func _spark(at: Vector2, size: int, core: Color, edge: Color) -> void:
	for i in range(-size, size + 1):
		for o in [Vector2i(i, 0), Vector2i(0, i)]:
			var q: Vector2i = Vector2i(at) + o
			if _inside(q):
				_img.set_pixelv(q, core if absi(i) <= size / 2 else edge)


# Se deshace: huecos que crecen con borde encendido.
func _dissolve(amount: float, hot: Color, warm: Color) -> void:
	for y in cell.y:
		for x in cell.x:
			if _img.get_pixel(x, y).a == 0.0:
				continue
			var n := 0.65 * _noise(x * 0.13, y * 0.13) + 0.35 * _noise(x * 0.4 + 9.0, y * 0.4)
			if n < amount:
				_img.set_pixel(x, y, Color(0, 0, 0, 0))
			elif n < amount + 0.05:
				_img.set_pixel(x, y, hot)
			elif n < amount + 0.1:
				_img.set_pixel(x, y, warm)


# --------------------------------------------------------------------- ruido
func _hash(x: int, y: int) -> float:
	var h := (x * 374761393 + y * 668265263) & 0x7fffffff
	h = ((h ^ (h >> 13)) * 1274126177) & 0x7fffffff
	return float((h ^ (h >> 16)) & 0xffff) / 65535.0


func _noise(x: float, y: float) -> float:
	var xi := floori(x)
	var yi := floori(y)
	var fx := smoothstep(0.0, 1.0, x - xi)
	var fy := smoothstep(0.0, 1.0, y - yi)
	return lerpf(lerpf(_hash(xi, yi), _hash(xi + 1, yi), fx), lerpf(_hash(xi, yi + 1), _hash(xi + 1, yi + 1), fx), fy)
