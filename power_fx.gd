extends Node2D

# Efectos visuales de los poderes: "nova" (fuego), "ice" (hielo) y "bolt" (rayo).

const LIFE := 0.45
const PIXEL := 4.0

var mode := "nova"
var radius := 160.0
var points := PackedVector2Array()  # recorrido del rayo, en coordenadas globales

var _age := 0.0
var _sparks: Array[Vector2] = []


func _ready() -> void:
	z_index = 6
	for i in 70:
		_sparks.append(Vector2.from_angle(randf() * TAU) * sqrt(randf()))


func _process(delta: float) -> void:
	_age += delta
	if _age >= LIFE:
		queue_free()
		return
	queue_redraw()


func _draw() -> void:
	var t := _age / LIFE
	if mode == "bolt":
		_draw_bolt(1.0 - t)
		return
	var fire := mode == "nova"
	var main_color := Color(1.0, 0.5, 0.14) if fire else Color(0.4, 0.9, 1.0)
	var bright := Color(1.0, 0.88, 0.4) if fire else Color(0.92, 1.0, 1.0)
	var reach := radius * (1.0 - pow(1.0 - t, 3))
	var fade := 1.0 - t
	draw_circle(Vector2.ZERO, reach, Color(main_color, 0.22 * fade))
	draw_arc(Vector2.ZERO, reach, 0, TAU, 40, Color(main_color, fade), 10.0 * fade + 2.0)
	draw_arc(Vector2.ZERO, maxf(reach - 6.0, 1.0), 0, TAU, 40, Color(bright, fade), 4.0)
	for i in _sparks.size():
		var pos := _sparks[i] * reach
		if fire:
			pos.y -= t * 26.0
		var side := PIXEL * (2.0 if i % 3 == 0 else 1.0)
		draw_rect(Rect2(pos.snapped(Vector2(PIXEL, PIXEL)), Vector2(side, side)),
			Color(bright if i % 2 == 0 else main_color, fade))


func _draw_bolt(fade: float) -> void:
	for i in points.size() - 1:
		var from := points[i] - position
		var to := points[i + 1] - position
		var normal := (to - from).orthogonal().normalized()
		var steps := maxi(3, int(from.distance_to(to) / 22.0))
		var path := PackedVector2Array([from])
		for s in range(1, steps):
			path.append(from.lerp(to, float(s) / steps) + normal * randf_range(-11.0, 11.0))
		path.append(to)
		draw_polyline(path, Color(1.0, 0.7, 0.15, 0.55 * fade), 10.0)
		draw_polyline(path, Color(1.0, 0.95, 0.6, fade), 4.0)
		draw_circle(to, 12.0 * fade, Color(1.0, 0.95, 0.6, 0.7 * fade))
