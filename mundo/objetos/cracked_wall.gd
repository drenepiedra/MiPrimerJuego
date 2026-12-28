extends Node2D

# Muro agrietado que esconde un paso. Solo cede a la espada: player.gd busca los
# nodos del grupo "breakables" al dar el tajo, igual que a los enemigos.

signal broken

const TEX := preload("res://assets/world/cracked_wall.png")

var alive := true
var hurt_radius := 40.0
var _hits := 3
var _sprite: Sprite2D


func _ready() -> void:
	add_to_group("breakables")
	_sprite = Sprite2D.new()
	_sprite.texture = TEX
	_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(_sprite)


func take_damage(_amount: int, _dir: Vector2) -> void:
	_hits -= 1
	Audio.play_sfx("hit", 0.6)
	_sprite.position.x = 4.0
	create_tween().tween_property(_sprite, "position:x", 0.0, 0.15).set_trans(Tween.TRANS_BOUNCE)
	_throw_rocks(6)
	if _hits > 0:
		return
	alive = false
	Audio.play_sfx("door", 0.6)
	_throw_rocks(22)
	_sprite.visible = false
	broken.emit()


func _throw_rocks(count: int) -> void:
	var rocks := CPUParticles2D.new()
	rocks.one_shot = true
	rocks.explosiveness = 1.0
	rocks.amount = count
	rocks.lifetime = 0.7
	rocks.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	rocks.emission_rect_extents = Vector2(20, 55)
	rocks.direction = Vector2.RIGHT
	rocks.spread = 70.0
	rocks.gravity = Vector2(0, 420)
	rocks.initial_velocity_min = 60.0
	rocks.initial_velocity_max = 190.0
	rocks.scale_amount_min = 4.0
	rocks.scale_amount_max = 9.0
	rocks.color = Color(0.4, 0.29, 0.29)
	rocks.finished.connect(rocks.queue_free)
	add_child(rocks)
	rocks.emitting = true
