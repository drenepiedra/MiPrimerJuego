extends "res://tools/figure_painter.gd"

# Lo comun a los dibujos de enemigos y jefes de las zonas nuevas: figuras con
# escala z, pasos, y el reparto de poses por animacion segun zone_sheets.gd.

const Sheets := preload("res://tools/zone_sheets.gd")

const BONE: Array[Color] = [Color8(104, 90, 88), Color8(152, 138, 124), Color8(204, 192, 168), Color8(242, 234, 212)]
const WOOD: Array[Color] = [Color8(48, 30, 32), Color8(80, 50, 42), Color8(118, 78, 56), Color8(160, 114, 78)]
const IRON: Array[Color] = [Color8(28, 25, 36), Color8(48, 44, 58), Color8(76, 72, 86), Color8(116, 112, 124), Color8(166, 162, 170)]
const STEEL: Array[Color] = [Color8(94, 104, 124), Color8(150, 160, 176), Color8(208, 216, 226), Color8(250, 252, 255)]
const GOLD: Array[Color] = [Color8(94, 54, 24), Color8(150, 94, 34), Color8(208, 148, 52), Color8(246, 204, 96)]
const SILK: Array[Color] = [Color8(100, 104, 124), Color8(146, 152, 166), Color8(194, 200, 206), Color8(232, 236, 232), Color8(255, 255, 250)]
const LAVA: Array[Color] = [Color8(120, 26, 28), Color8(200, 56, 30), Color8(248, 124, 40), Color8(255, 200, 88), Color8(255, 246, 190)]
const ICE: Array[Color] = [Color8(38, 74, 138), Color8(60, 120, 188), Color8(104, 172, 224), Color8(168, 218, 246), Color8(230, 250, 255)]
const DARK := Color8(16, 10, 20)

var z := 1.0
var ground := 24.0  # altura de los pies bajo `center`, ya escalada
var _only := OS.get_cmdline_user_args()


# poses: animacion -> lista de poses, con tantas como pide zone_sheets.gd.
func _make(id: String, at: Vector2, poses: Dictionary, draw: Callable) -> bool:
	if not _only.is_empty() and not id in _only:
		return true
	var sheet: Dictionary = Sheets.SHEETS[id]
	cell = sheet["cell"]
	center = at
	var list := []
	for anim in sheet["anims"]:
		var a: Array = sheet["anims"][anim]
		if poses[anim].size() != a[1] - a[0] + 1:
			push_error("%s: %s tiene %d poses" % [id, anim, poses[anim].size()])
			return false
		list.append_array(poses[anim])
	return _write_sheet(Sheets.DIR + id + ".png", list, Sheets.COLS, draw)


# n poses a partir de `base`: change(fase de 0 a 1, indice) dice que cambia.
func _loop(base: Dictionary, n: int, change: Callable) -> Array:
	return range(n).map(func(i: int) -> Dictionary: return _merge(base, change.call(i / float(n), i)))


# De una pose a otra; t llega a 1 en la ultima.
func _to(base: Dictionary, n: int, change: Callable) -> Array:
	return range(n).map(func(i: int) -> Dictionary: return _merge(base, change.call((i + 1) / float(n), i)))


func _z(offset := Vector2.ZERO, angle := 0.0) -> Transform2D:
	return Transform2D(angle, Vector2(z, z), 0.0, center + offset * z)


func _c(t: Transform2D, a: Vector2, b: Vector2, ra: float, rb: float, ramp: Array, grain := 0.0) -> void:
	_paint(_cones([[t * a, t * b, ra * z, rb * z]], 0.0, 0.0), _tones(ramp), maxf(ra, rb) * z, grain)


# Varios conos fundidos en un solo cuerpo.
func _body(t: Transform2D, list: Array, ramp: Array, bevel: float, grain := 0.0, blend := 4.0, tuft := 0.0) -> void:
	_paint(_cones(list.map(func(c: Array) -> Array: return [t * c[0], t * c[1], c[2] * z, c[3] * z]), blend * z, tuft), _tones(ramp), bevel * z, grain)


func _p(t: Transform2D, pts: Array, ramp: Array, bevel: float, grain := 0.0) -> void:
	_shape(t, pts, _tones(ramp), bevel * z, grain)


func _s(t: Transform2D, pts: Array, ramp: Array, bevel: float, grain := 0.0) -> void:
	_curve(t, pts, _tones(ramp), bevel * z, grain)


func _d(t: Transform2D, a: Vector2, b: Vector2, r: float, color: Color) -> void:
	_dab(t, a, b, r * z, color)


func _tones(ramp: Array) -> Array[Color]:
	var out: Array[Color] = []
	out.assign(ramp)
	return out


# Miembro de dos huesos; devuelve la articulacion.
func _limb(from: Vector2, to: Vector2, l1: float, l2: float, side: float, r: Array, ramp: Array, grain := 0.0) -> Vector2:
	var end := from + (to - from).limit_length((l1 + l2) * z - 0.2)
	var knee := _joint(from, end, l1 * z, l2 * z, side)
	_paint(_cones([[from, knee, r[0] * z, r[1] * z]], 0.0, 0.0), _tones(ramp), r[0] * z, grain)
	_paint(_cones([[knee, end, r[1] * z, r[2] * z]], 0.0, 0.0), _tones(ramp), r[1] * z, grain)
	return knee


# Pie durante la zancada, sin escalar: apoyado media vuelta y en el aire la otra.
func _step(u: float, reach: float, lift: float, floor_y: float) -> Vector2:
	u = fposmod(u, 1.0)
	if u < 0.5:
		return Vector2(lerpf(reach, -reach, u * 2.0), floor_y)
	var k := (u - 0.5) * 2.0
	return Vector2(lerpf(-reach, reach, smoothstep(0.0, 1.0, k)), floor_y - lift * sin(PI * k))


# Llama de varias lenguas que sube desde `at`.
func _fire(t: Transform2D, at: Vector2, half: float, high: float, u: float, count: int, ramp: Array) -> void:
	for layer in 3:
		for i in count:
			var k := (i + 0.5) / count * 2.0 - 1.0
			var h: float = high * (1.0 - 0.55 * absf(k)) * (0.8 + 0.3 * sin(TAU * u + i * 2.3)) * [1.0, 0.7, 0.4][layer]
			var foot := at + Vector2(k * half, 0)
			var tip := foot + Vector2(3.0 * sin(TAU * u + i * 1.7) - k * half * 0.3, -h)
			_dark(_cones([[t * foot, t * tip, half / count * [1.9, 1.35, 0.8][layer] * z, 0.5 * z]], 0.0, 0.0), ramp[1 + layer])
