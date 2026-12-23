extends Node2D

# Proyectil generico: shuriken del jugador (friendly) u orbe enemigo.

const Catalog := preload("res://catalog.gd")
const SHURIKEN_SPIN := 22.0  # radianes por segundo
const ORB := preload("res://assets/projectiles/orb.png")
const ORB_VIOLET := preload("res://assets/projectiles/orb_violet.png")
const ORB_GREEN := preload("res://assets/projectiles/orb_green.png")
const ORB_BLUE := preload("res://assets/projectiles/orb_blue.png")
const ORB_FIRE := preload("res://assets/projectiles/orb_fire.png")
const GLOW := preload("res://assets/environment/glow.png")
const CRATE_LAYER := 8  # capa fisica 4: solo las cajas, que paran los disparos

var friendly := true
var damage := 10
var velocity := Vector2.ZERO
var lifetime := 2.5
var spin := 0.0
var style := ""
var orb_scale := 1.6
var wobble := 0.0

var _age := 0.0
var _blocked := false
var _base_dir := Vector2.RIGHT
var _base_speed := 0.0
var _wobble_phase := 0.0

@onready var sprite: Sprite2D = $Sprite


func _ready() -> void:
	add_to_group("projectiles")
	_base_dir = velocity.normalized() if velocity.length() > 0.01 else Vector2.RIGHT
	_base_speed = velocity.length()
	_wobble_phase = randf() * TAU
	if friendly:
		# El mismo dibujo, y al mismo tamaño, que el boton de arma.
		sprite.texture = Catalog.ICON_SHEET
		sprite.region_enabled = true
		sprite.region_rect = Catalog.icon_rect("shuriken")
		sprite.scale = Vector2(2.0, 2.0)
	else:
		sprite.texture = ORB
		sprite.scale = Vector2(orb_scale, orb_scale)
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
	if _blocked:
		return
	_age += delta
	if not friendly and wobble > 0.0:
		# Trayectoria ondulante/errática para las bolas de fuego.
		var ang := deg_to_rad(wobble) * sin(_age * 5.2 + _wobble_phase)
		velocity = _base_dir.rotated(ang) * _base_speed
	var from := position
	position += velocity * delta
	lifetime -= delta
	if friendly:
		spin += SHURIKEN_SPIN * delta
		rotation = spin

	# Fuera de la arena
	if position.x < 40.0 or position.x > 1240.0 or position.y < 40.0 or position.y > 688.0:
		queue_free()
		return

	if _hit_crate(from):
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


# Mira todo el tramo recorrido, para que ni los disparos rapidos se cuelen.
func _hit_crate(from: Vector2) -> bool:
	var parent: Node2D = get_parent()
	var query := PhysicsRayQueryParameters2D.create(
		parent.to_global(from), global_position, CRATE_LAYER)
	query.hit_from_inside = true
	var hit := get_world_2d().direct_space_state.intersect_ray(query)
	if hit.is_empty():
		return false
	_blocked = true
	global_position = hit["position"]
	Audio.play_sfx("hit", 1.7)
	# Destello corto contra la madera antes de desaparecer.
	var tween := create_tween().set_parallel()
	tween.tween_property(self, "scale", scale * 1.6, 0.12)
	tween.tween_property(self, "modulate:a", 0.0, 0.12)
	tween.finished.connect(queue_free)
	return true
