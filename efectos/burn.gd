extends Node2D

# Fuego de la Hoja Ardiente: se agarra al enemigo que recibe un tajo y lo quema
# un momento. Otro tajo lo aviva, pero no se acumula.

const Fx := preload("res://efectos/fx.gd")
const TICKS := 3
const EVERY := 0.45
const DAMAGE := 6

var _left := TICKS
var _wait := EVERY


static func ignite(enemy: Node2D) -> void:
	var burn = enemy.get_node_or_null("Burn")
	if burn:
		burn._left = TICKS
		return
	burn = new()
	burn.name = "Burn"
	enemy.add_child(burn)


func _ready() -> void:
	var fire := CPUParticles2D.new()
	fire.amount = 16
	fire.lifetime = 0.55
	fire.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	fire.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	fire.emission_rect_extents = Vector2(get_parent().hurt_radius, 10)
	fire.direction = Vector2.UP
	fire.spread = 14.0
	fire.gravity = Vector2(0, -70)
	fire.initial_velocity_min = 20.0
	fire.initial_velocity_max = 60.0
	fire.scale_amount_min = 3.0
	fire.scale_amount_max = 6.0
	var ramp := Gradient.new()
	ramp.set_color(0, Color(1.0, 0.92, 0.55))
	ramp.set_color(1, Color(0.5, 0.08, 0.1, 0.0))
	ramp.add_point(0.35, Color(1.0, 0.58, 0.16))
	ramp.add_point(0.7, Color(0.86, 0.24, 0.12, 0.9))
	fire.color_ramp = ramp
	fire.z_index = 1
	add_child(fire)


func _process(delta: float) -> void:
	var enemy = get_parent()
	if not enemy.alive:
		queue_free()
		return
	_wait -= delta
	if _wait > 0.0:
		return
	_wait = EVERY
	_left -= 1
	enemy.take_damage(DAMAGE, Vector2.ZERO)
	if _left <= 0:
		queue_free()
