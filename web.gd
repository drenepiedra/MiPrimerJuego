extends Node2D

# Tela de araña en el suelo: quien la pisa anda despacio. La espada la corta
# (grupo "breakables", como los muros agrietados). La Madre de Seda tambien las
# lanza en su pelea.

const TEX := preload("res://assets/world/zonas/web.png")
const REACH := Vector2(54, 28)
const FEET := Vector2(0, 24)

var alive := true
var hurt_radius := 34.0

var _sprite: Sprite2D


func _ready() -> void:
	add_to_group("breakables")
	add_to_group("webs")
	z_index = -4
	_sprite = Sprite2D.new()
	_sprite.texture = TEX
	_sprite.position = FEET
	_sprite.flip_h = int(position.x) % 2 == 0
	add_child(_sprite)
	_sprite.scale = Vector2(0.3, 0.3)
	create_tween().tween_property(_sprite, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _physics_process(_delta: float) -> void:
	var player = get_tree().get_first_node_in_group("player")
	if player and alive and ((player.global_position - global_position) / REACH).length() < 1.0:
		player.web_time = 0.12


func take_damage(_amount: int, dir: Vector2) -> void:
	alive = false
	Audio.play_sfx("attack", 1.7)
	var silk := CPUParticles2D.new()
	silk.one_shot = true
	silk.explosiveness = 1.0
	silk.amount = 20
	silk.lifetime = 0.6
	silk.position = FEET
	silk.z_index = 8
	silk.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	silk.emission_rect_extents = Vector2(44, 20)
	silk.direction = dir
	silk.spread = 60.0
	silk.gravity = Vector2(0, 60)
	silk.initial_velocity_min = 30.0
	silk.initial_velocity_max = 120.0
	silk.scale_amount_min = 2.0
	silk.scale_amount_max = 4.0
	silk.color = Color(0.92, 0.94, 1.0, 0.9)
	add_child(silk)
	silk.emitting = true
	silk.finished.connect(queue_free)
	_sprite.hide()
