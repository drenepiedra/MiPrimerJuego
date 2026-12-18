extends Node2D

# Proyectil generico: shuriken del jugador (friendly) u orbe enemigo.

const SHURIKEN := preload("res://assets/projectiles/shuriken.png")
const ORB := preload("res://assets/projectiles/orb.png")
const GLOW := preload("res://assets/environment/glow.png")

var friendly := true
var damage := 10
var velocity := Vector2.ZERO
var lifetime := 2.5
var spin := 0.0

@onready var sprite: Sprite2D = $Sprite


func _ready() -> void:
	add_to_group("projectiles")
	sprite.texture = SHURIKEN if friendly else ORB
	sprite.scale = Vector2(1.7, 1.7) if friendly else Vector2(1.6, 1.6)
	z_index = 4

	var gl := Sprite2D.new()
	gl.texture = GLOW
	gl.z_index = -1
	gl.scale = Vector2(1.1, 1.1) if friendly else Vector2(1.25, 1.25)
	gl.modulate = Color(0.2, 1.0, 0.95, 0.95) if friendly else Color(1.0, 0.25, 0.9, 0.95)
	gl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	var mat := CanvasItemMaterial.new()
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	gl.material = mat
	add_child(gl)
	move_child(gl, 0)


func _process(delta: float) -> void:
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
