extends Node2D

# Proyectil generico: shuriken del jugador (friendly) u orbe enemigo.

const SHURIKEN := preload("res://assets/projectiles/shuriken.png")
const ORB := preload("res://assets/projectiles/orb.png")
const ORB_VIOLET := preload("res://assets/projectiles/orb_violet.png")
const ORB_GREEN := preload("res://assets/projectiles/orb_green.png")
const ORB_BLUE := preload("res://assets/projectiles/orb_blue.png")
const ORB_FIRE := preload("res://assets/projectiles/orb_fire.png")
const GLOW := preload("res://assets/environment/glow.png")

var friendly := true
var damage := 10
var velocity := Vector2.ZERO
var lifetime := 2.5
var spin := 0.0
var style := ""
var orb_scale := 1.6
var wobble := 0.0

var _age := 0.0
var _base_dir := Vector2.RIGHT
var _base_speed := 0.0
var _wobble_phase := 0.0

@onready var sprite: Sprite2D = $Sprite


func _ready() -> void:
	add_to_group("projectiles")
	_base_dir = velocity.normalized() if velocity.length() > 0.01 else Vector2.RIGHT
	_base_speed = velocity.length()
	_wobble_phase = randf() * TAU
	sprite.texture = SHURIKEN if friendly else ORB
	sprite.scale = Vector2(1.7, 1.7) if friendly else Vector2(orb_scale, orb_scale)
	z_index = 4
	var glow_color := Color(0.2, 1.0, 0.95, 0.95) if friendly else Color(1.0, 0.25, 0.9, 0.95)
	var glow_scale := 1.1 if friendly else 1.25
	if not friendly:
		match style:
			"violet":
				sprite.texture = ORB_VIOLET
				glow_color = Color(0.62, 0.36, 1.0, 0.95)
			"green":
				sprite.texture = ORB_GREEN
				glow_color = Color(0.35, 1.0, 0.42, 0.95)
			"blue":
				sprite.texture = ORB_BLUE
				glow_color = Color(0.4, 0.72, 1.0, 0.95)
			"fire":
				sprite.texture = ORB_FIRE
				glow_color = Color(1.0, 0.5, 0.16, 0.95)
		glow_scale = maxf(1.25, orb_scale * 0.95)

	var gl := Sprite2D.new()
	gl.texture = GLOW
	gl.z_index = -1
	gl.scale = Vector2(glow_scale, glow_scale)
	gl.modulate = glow_color
	gl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	var mat := CanvasItemMaterial.new()
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	gl.material = mat
	add_child(gl)
	move_child(gl, 0)


func _process(delta: float) -> void:
	_age += delta
	if not friendly and wobble > 0.0:
		# Trayectoria ondulante/errática para las bolas de fuego.
		var ang := deg_to_rad(wobble) * sin(_age * 5.2 + _wobble_phase)
		velocity = _base_dir.rotated(ang) * _base_speed
	position += velocity * delta
	lifetime -= delta
	if friendly:
		spin += 14.0 * delta
		rotation = spin

	# Fuera de la arena
	if position.x < 40.0 or position.x > 1240.0 or position.y < 40.0 or position.y > 688.0:
		queue_free()
		return

	if friendly:
		for e in get_tree().get_nodes_in_group("enemies"):
			if not e.alive:
				continue
			if position.distance_to(e.global_position) < 18.0 + float(e.hit_radius):
				e.take_damage(damage, velocity.normalized())
				queue_free()
				return
	else:
		var pl = get_tree().get_first_node_in_group("player")
		if is_instance_valid(pl) and not pl.dead:
			if position.distance_to(pl.global_position) < 22.0:
				pl.take_damage(damage, position)
				queue_free()
				return

	if lifetime <= 0.0:
		queue_free()
