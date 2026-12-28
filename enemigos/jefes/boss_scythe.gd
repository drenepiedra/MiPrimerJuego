extends Node2D

# Guadaña lanzada por el Esqueleto Espectral: sale girando hacia el jugador, se
# pasa de largo y vuelve a su dueño. Rechaza los shuriken que toca; las cajas
# la paran. Hoja creada con tools/make_skeleton_fx.gd.

const TEX := preload("res://assets/projectiles/boss_scythe.png")
const GLOW := preload("res://assets/environment/glow.png")
const FRAMES := 8
const FPS := 24.0
const HIT_RADIUS := 50.0
const OUT_SPEED := 620.0
const BACK_SPEED := 760.0
const OVERSHOOT := 170.0  # cuanto se pasa del jugador
const TURN_TIME := 0.22
const MAX_LIFE := 5.0
const CRATE_LAYER := 8  # capa fisica 4: las cajas

var friendly := false  # como los demas proyectiles: main.gd borra los enemigos al morir el jefe
var _owner: Node2D
var _dir := Vector2.RIGHT
var _damage := 18
var _left := 0.0
var _returning := false
var _speed := OUT_SPEED
var _age := 0.0
var _done := false
var _sprite: Sprite2D


func setup(thrower: Node2D, dir: Vector2, dmg: int) -> void:
	_owner = thrower
	_dir = dir if dir != Vector2.ZERO else Vector2.RIGHT
	_damage = dmg
	position = thrower.position + _dir * 30.0
	var player = thrower.get_tree().get_first_node_in_group("player")
	_left = OVERSHOOT + (thrower.global_position.distance_to(player.global_position) if player else 250.0)


func _ready() -> void:
	add_to_group("projectiles")
	z_index = 4
	var glow := Sprite2D.new()
	glow.texture = GLOW
	glow.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	glow.scale = Vector2(3.2, 3.2)
	glow.modulate = Color(1.0, 0.2, 0.18, 0.55)
	var mat := CanvasItemMaterial.new()
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	glow.material = mat
	add_child(glow)
	_sprite = Sprite2D.new()
	_sprite.texture = TEX
	_sprite.hframes = FRAMES
	_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(_sprite)


func _physics_process(delta: float) -> void:
	if _done:
		return
	_age += delta
	_sprite.frame = int(_age * FPS) % FRAMES
	if not is_instance_valid(_owner) or not _owner.alive or _age > MAX_LIFE:
		_finish()
		return
	if _returning:
		var to_owner := _owner.position - position
		_speed = minf(BACK_SPEED, _speed + BACK_SPEED / TURN_TIME * delta)
		if to_owner.length() < 34.0 + _speed * delta:
			queue_free()
			return
		_dir = to_owner.normalized()
	else:
		# Frena al final del recorrido, antes de dar la vuelta.
		_speed = OUT_SPEED * clampf(_left / 90.0, 0.25, 1.0)
	var from := position
	position += _dir * _speed * delta
	_left -= _speed * delta
	if _hit_crate(from):
		return
	var outside := position.x < 75.0 or position.x > 1205.0 or position.y < 75.0 or position.y > 650.0
	if not _returning and (_left <= 0.0 or outside):
		_turn_back()
	_touch()


func _turn_back() -> void:
	_returning = true
	_speed = 0.0
	Audio.play_sfx("attack", 0.75)


func _touch() -> void:
	for p in get_tree().get_nodes_in_group("projectiles"):
		if p != self and p.has_method("deflect") and p.friendly and position.distance_to(p.position) < HIT_RADIUS:
			p.deflect(position)
	var player = get_tree().get_first_node_in_group("player")
	if is_instance_valid(player) and not player.dead and position.distance_to(player.position) < HIT_RADIUS:
		player.take_damage(_damage, position)


# Al ir, choca y vuelve; si al volver hay una caja en medio, se desvanece y
# reaparece en manos del jefe.
func _hit_crate(from: Vector2) -> bool:
	var parent: Node2D = get_parent()
	var query := PhysicsRayQueryParameters2D.create(parent.to_global(from), global_position, CRATE_LAYER)
	query.hit_from_inside = true
	if get_world_2d().direct_space_state.intersect_ray(query).is_empty():
		return false
	Audio.play_sfx("hit", 0.7)
	position = from
	if _returning:
		_finish()
	else:
		_turn_back()
	return true


func _finish() -> void:
	_done = true
	var tween := create_tween()
	tween.tween_property(self, "modulate:a", 0.0, 0.18)
	tween.finished.connect(queue_free)
