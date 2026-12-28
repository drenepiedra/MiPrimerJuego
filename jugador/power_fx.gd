extends Node2D

# Efectos visuales de los poderes: "nova" (fuego), "ice" (hielo) y "bolt" (rayo).
# Las hojas salen de tools/export_fx.mjs.

const Fx := preload("res://efectos/fx.gd")
const NOVA_RADIUS := 92.0  # radio de la hoja "nova" a tamaño natural
const SPIKE_GAP := 62.0  # hielo: distancia entre anillos y entre puntas
const SQUASH := 0.62  # el piso se ve en perspectiva
const SPREAD := 0.35  # segundos que tarda el hielo en llegar al borde
const FEET := Vector2(0, 20)
const BOLT_LIFE := 0.4
const PIXEL := 4.0

var mode := "nova"
var radius := 160.0
var points := PackedVector2Array()  # recorrido del rayo, en coordenadas globales

var _age := 0.0
var _step := -1
var _paths: Array[PackedVector2Array] = []
var _spikes: Array[Vector3] = []  # x, y y retraso de cada punta de hielo


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_to_group("fx")
	if mode == "bolt":
		z_index = 6
		for i in range(1, points.size()):
			var angle := points[i - 1].angle_to_point(points[i])
			Fx.spawn(get_parent(), "zap", points[i] + Vector2(0, -8), angle, 1.2, 6)
	else:
		# En el piso: las llamas y el hielo quedan detras de los personajes.
		z_index = 0
		if mode == "ice":
			_place_spikes()


func _process(delta: float) -> void:
	_age += delta
	if _age >= _life():
		queue_free()
		return
	queue_redraw()


func _draw() -> void:
	match mode:
		"bolt":
			_draw_bolt()
		"ice":
			for spike in _spikes:
				if _age >= spike.z:
					draw_set_transform(FEET + Vector2(spike.x, spike.y))
					Fx.draw_frame(self, "ice_spike", Fx.frame_at("ice_spike", _age - spike.z))
		"nova":
			var size := radius / NOVA_RADIUS
			draw_set_transform(FEET, 0.0, Vector2(size, size))
			Fx.draw_frame(self, "nova", Fx.frame_at("nova", _age))


func _life() -> float:
	match mode:
		"bolt":
			return BOLT_LIFE
		"ice":
			return SPREAD + Fx.length_of("ice_spike")
	return Fx.length_of("nova")


# Anillos de puntas que brotan desde el samurái hacia fuera; las de delante, encima.
func _place_spikes() -> void:
	var rings := maxi(1, int(radius / SPIKE_GAP))
	for ring in range(1, rings + 1):
		var reach := radius * ring / rings
		var count := int(TAU * reach / (SPIKE_GAP * 1.6))
		for i in count:
			var at := Vector2.from_angle(TAU * (i + randf_range(0.2, 0.8)) / count) * reach
			_spikes.append(Vector3(at.x, at.y * SQUASH, SPREAD * ring / rings))
	_spikes.sort_custom(func(a: Vector3, b: Vector3) -> bool: return a.y < b.y)


# Rayo de bloques: cambia de forma unas pocas veces mientras se apaga.
func _draw_bolt() -> void:
	var step := int(_age * 16.0)
	if step != _step:
		_step = step
		_paths.clear()
		for i in points.size() - 1:
			_paths.append(_jagged(points[i] - position, points[i + 1] - position + Vector2(0, -8), 13.0))
			var fork := points[i].lerp(points[i + 1], randf_range(0.3, 0.7)) - position
			_paths.append(_jagged(fork, fork + Vector2.from_angle(randf() * TAU) * 44.0, 9.0))
	var fade := 1.0 - _age / BOLT_LIFE
	for layer in [[4.0, Color(0.78, 0.4, 0.06, 0.5 * fade)], [2.0, Color(1.0, 0.76, 0.2, fade)], [0.0, Color(1.0, 0.98, 0.82, fade)]]:
		for path in _paths:
			for i in path.size() - 1:
				_draw_blocks(path[i], path[i + 1], layer[0], layer[1])


func _jagged(from: Vector2, to: Vector2, sway: float) -> PackedVector2Array:
	var normal := (to - from).orthogonal().normalized()
	var steps := maxi(3, int(from.distance_to(to) / 20.0))
	var path := PackedVector2Array([from])
	for s in range(1, steps):
		path.append(from.lerp(to, float(s) / steps) + normal * randf_range(-sway, sway))
	path.append(to)
	return path


func _draw_blocks(from: Vector2, to: Vector2, grow: float, tint: Color) -> void:
	var steps := maxi(1, ceili(maxf(absf(to.x - from.x), absf(to.y - from.y)) / PIXEL))
	for i in steps:
		var at := from.lerp(to, float(i) / steps).snapped(Vector2(PIXEL, PIXEL))
		draw_rect(Rect2(at, Vector2(PIXEL, PIXEL)).grow(grow), tint)
