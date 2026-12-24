extends "res://tools/make_skeleton_boss.gd"

# Efectos del Esqueleto Espectral en pixel art animado:
#  - assets/projectiles/boss_scythe.png    guadaña lanzada, girando con estela
#  - assets/environment/scythe_slash.png   anillo de tajos del giro (2 px por punto)
#  - assets/environment/bone_spikes.png    grieta roja y huesos que brotan
# Los tamaños de celda se repiten en boss_scythe.gd y hazard.gd.
# Ejecutar: godot --headless --path . --script res://tools/make_skeleton_fx.gd

const SPIN_FRAMES := 8
const SLASH_LOOP := 8
const SLASH_FADE := 3
const BONES_AT := Vector2(48, 82)
# Cuanto asoman los huesos en cada fotograma, tras 4 de aviso.
const BONES_RISE := [0.0, 0.0, 0.0, 0.0, 0.7, 1.12, 1.0, 1.0, 0.8, 0.45, 0.12]


func _initialize() -> void:
	outline = Color8(14, 8, 18)
	line = Color8(44, 30, 42)
	var ok := _sheet("res://assets/projectiles/boss_scythe.png", Vector2i(156, 156), SPIN_FRAMES, _draw_thrown)
	ok = ok and _sheet("res://assets/environment/scythe_slash.png", Vector2i(164, 128), SLASH_LOOP + SLASH_FADE, _draw_slash_ring)
	ok = ok and _sheet("res://assets/environment/bone_spikes.png", Vector2i(96, 104), BONES_RISE.size(), _draw_bones)
	quit(0 if ok else 1)


func _sheet(path: String, size: Vector2i, frames: int, draw: Callable) -> bool:
	cell = size
	return _write_sheet(path, range(frames), frames, draw)


func _draw_thrown(i: int) -> void:
	var a := TAU * i / SPIN_FRAMES
	var mid := Vector2(cell) * 0.5
	# La hoja va delante y su estela la sigue por el borde.
	_draw_crescent(mid, 74.0, 24.0, a + 0.75, 2.5, 1.0, 0.0)
	_draw_scythe(Transform2D(Vector2.from_angle(a), Vector2.from_angle(a + PI * 0.5), mid - Vector2.from_angle(a) * 8.0))
	_outline()


func _draw_slash_ring(i: int) -> void:
	var mid := Vector2(cell) * 0.5
	var out := maxi(0, i - SLASH_LOOP + 1) / float(SLASH_FADE + 1)
	for k in 2:
		_draw_crescent(mid, 80.0, 24.0 * (1.0 - 0.6 * out), PI * (i / float(SLASH_LOOP) + k), 2.7 - out, 0.78, out)


# Media luna cuya punta ancha esta en "head" y se afila hacia atras.
func _draw_crescent(mid: Vector2, radius: float, width: float, head: float, span: float, squash: float, burnt: float) -> void:
	for y in cell.y:
		for x in cell.x:
			var v := (Vector2(x, y) - mid) / Vector2(1.0, squash)
			var t := 1.0 - fposmod(head - v.angle(), TAU) / span
			if t < 0.0:
				continue
			var w := width * t * minf(1.0, (1.0 - t) * 9.0) + 1.0
			var k := (radius - v.length()) / w
			if k < 0.0 or k > 1.0:
				continue
			var n := _noise(v.angle() * 7.0 + 30.0, v.length() * 0.15)
			if n < burnt * 0.9 or n < 0.45 - t:
				continue
			_img.set_pixel(x, y, RED[clampi(int((0.15 + 0.85 * t) * (1.15 - 0.75 * k + 0.25 * (n - 0.5)) * RED.size()), 0, 5)])


func _draw_bones(i: int) -> void:
	var warn := i < 4
	var open := (i + 1) / 4.0 if warn else 1.0
	var heat: float = 1.0 if i < 7 else [0.75, 0.5, 0.3, 0.15][i - 7]
	# Grieta: ramas quebradas desde el centro, con brasa dentro.
	for ring in 2:
		for k in 7:
			var a := TAU * k / 7.0 + 0.5 * _hash(k, 1)
			var from := BONES_AT
			for s in 3:
				var reach := 38.0 * open * (s + 1) / 3.0
				var to := BONES_AT + Vector2.from_angle(a + 0.5 * (_hash(k, s + 4) - 0.5)) * Vector2(reach, reach * 0.55)
				var w := (3 - s) * 1.0
				if ring == 0:
					_dark(_cones([[from, to, w + 1.4, w + 0.4]], 0.0, 0.0), Color8(24, 10, 20))
				else:
					_dark(_cones([[from, to, w * 0.7, w * 0.4]], 0.0, 0.0), RED[clampi(int(heat * open * 4.5) - s, 0, 5)])
				from = to
	var rise: float = BONES_RISE[i]
	if rise <= 0.0:
		return
	# Puas de hueso, de atras hacia delante.
	for k in 9:
		var row := k / 3
		var x: float = [-22, 4, 24, -30, -6, 17, -16, 10, 29][k]
		var foot := BONES_AT + Vector2(x, [-12, -2, 9][row])
		var tall: float = [40, 56, 36, 34, 66, 46, 38, 44, 26][k] * rise
		var tip := foot + Vector2(x * 0.42 * rise, -tall)
		var bend := foot.lerp(tip, 0.5) + Vector2(signf(x) * 4.0, 0)
		_paint(_cones([[foot, bend, 5.6, 4.0], [bend, tip, 4.0, 0.5]], 1.0, 0.0), BONE, 5.0, 0.08)
		_dark(_cones([[foot + Vector2(-3, 0), foot + Vector2(3, 0), 1.6, 1.6]], 0.0, 0.0), RED[2] if heat > 0.4 else RED[0])
	# Esquirlas que saltan al brotar.
	if i < 8:
		for k in 9:
			var v := Vector2.from_angle(-PI * (0.08 + 0.84 * _hash(k, 7))) * (26.0 + 11.0 * (i - 4)) * (0.6 + 0.6 * _hash(k, 9))
			_paint(_cones([[BONES_AT + v, BONES_AT + v + Vector2(2, 1), 1.5, 1.0]], 0.0, 0.0), BONE, 1.5, 0.0)
	_outline()
