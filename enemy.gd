extends CharacterBody2D

signal died(reward: int, pos: Vector2, was_boss: bool)
signal health_changed(current: int, maximum: int)

const GRAVITY := 1600.0
const FLY_HEIGHT := 500.0
const FRAMES := {
	"boar": preload("res://assets/generated/boar_frames.tres"),
	"snail": preload("res://assets/generated/snail_frames.tres"),
	"bee": preload("res://assets/generated/bee_frames.tres"),
	"boss": preload("res://assets/generated/boss_frames.tres"),
}

var kind := "boar"
var max_health := 45
var health := 45
var speed := 90.0
var damage := 10
var reward := 1
var is_boss := false
var flying := false
var hit_radius := 28.0
var alive := true

var _player = null
var _attack_cd := 0.0
var _anim_lock := 0.0
var _knockback := Vector2.ZERO
var _time := 0.0
var _damage_y := -64.0

@onready var sprite: AnimatedSprite2D = $Sprite
@onready var collision: CollisionShape2D = $CollisionShape2D
@onready var hp_bg: ColorRect = $HealthBG
@onready var hp_fill: ColorRect = $HealthBG/HealthFill


func _ready() -> void:
	add_to_group("enemies")
	_player = get_tree().get_first_node_in_group("player")
	health = max_health
	_update_hp_bar()


func setup(p_kind: String, floor_num: int) -> void:
	kind = p_kind
	sprite.sprite_frames = FRAMES[kind]
	match kind:
		"boar":
			max_health = 45
			speed = 95.0 + floor_num * 2.0
			damage = 10
			reward = 1
			hit_radius = 28.0
			is_boss = false
			flying = false
			_set_shape(Vector2(44, 28))
			sprite.scale = Vector2(1.4, 1.4)
			sprite.position = Vector2(0, -8)
			_damage_y = -64.0
			hp_bg.position = Vector2(-20, -52)
			sprite.play("idle")
		"snail":
			max_health = 90
			speed = 45.0 + floor_num * 1.5
			damage = 14
			reward = 2
			hit_radius = 30.0
			is_boss = false
			flying = false
			_set_shape(Vector2(40, 24))
			sprite.scale = Vector2(1.8, 1.8)
			sprite.position = Vector2(0, -17)
			_damage_y = -70.0
			hp_bg.position = Vector2(-20, -56)
			sprite.play("walk")
		"bee":
			max_health = 35
			speed = 120.0 + floor_num * 2.0
			damage = 12
			reward = 2
			hit_radius = 28.0
			is_boss = false
			flying = true
			_set_shape(Vector2(30, 22))
			sprite.scale = Vector2(1.0, 1.0)
			sprite.position = Vector2(0, -4)
			_damage_y = -56.0
			hp_bg.position = Vector2(-20, -46)
			sprite.play("fly")
		"boss":
			max_health = 160 + floor_num * 18
			speed = 62.0
			damage = 20
			reward = 30 + floor_num * 2
			hit_radius = 58.0
			is_boss = true
			flying = false
			_set_shape(Vector2(90, 100))
			sprite.scale = Vector2(1.4, 1.4)
			sprite.position = Vector2(0, -40)
			sprite.play("idle")
	health = max_health
	_update_hp_bar()


func _set_shape(size: Vector2) -> void:
	var shape := RectangleShape2D.new()
	shape.size = size
	collision.shape = shape


func _physics_process(delta: float) -> void:
	if not alive:
		return
	_time += delta
	_attack_cd = maxf(0.0, _attack_cd - delta)
	_anim_lock = maxf(0.0, _anim_lock - delta)

	if flying:
		_fly_behavior(delta)
		return

	if not is_on_floor():
		velocity.y += GRAVITY * delta

	var dx := 0.0
	if is_instance_valid(_player):
		dx = _player.global_position.x - global_position.x
	var dist := absf(dx)
	var stop_range := 46.0 if is_boss else 38.0

	if dist > stop_range:
		velocity.x = signf(dx) * speed
	else:
		velocity.x = 0.0
		if _attack_cd <= 0.0 and is_instance_valid(_player):
			if absf(_player.global_position.y - global_position.y) < 70.0:
				_attack_cd = 1.6 if is_boss else 1.1
				_player.take_damage(damage, global_position)
				if is_boss:
					_play_locked("attack", 1.0)

	velocity.x += _knockback.x
	_knockback.x = move_toward(_knockback.x, 0.0, 1500.0 * delta)
	move_and_slide()
	global_position.x = clampf(global_position.x, 32.0, 1248.0)
	_update_anim()


func _fly_behavior(delta: float) -> void:
	if is_instance_valid(_player):
		var dx: float = _player.global_position.x - global_position.x
		if absf(dx) > 60.0:
			global_position.x += signf(dx) * speed * delta
		global_position.y = FLY_HEIGHT + sin(_time * 2.2) * 14.0
		global_position.x = clampf(global_position.x, 32.0, 1248.0)
		if absf(dx) < 70.0 and absf(_player.global_position.y - global_position.y) < 90.0:
			if _attack_cd <= 0.0:
				_attack_cd = 1.2
				_player.take_damage(damage, global_position)
				_play_locked("attack", 0.45)
	_update_anim()


func _update_anim() -> void:
	if _anim_lock > 0.0:
		return
	if flying:
		_play_anim("fly")
		return
	var moving := absf(velocity.x) > 5.0
	match kind:
		"boar":
			_play_anim("run" if moving else "idle")
		"snail":
			_play_anim("walk")
		"boss":
			_play_anim("move" if moving else "idle")


func _play_anim(name: String) -> void:
	if sprite.animation != name or not sprite.is_playing():
		sprite.play(name)


func _play_locked(name: String, duration: float) -> void:
	_anim_lock = duration
	sprite.play(name)


func take_damage(amount: int, dir: Vector2) -> void:
	if not alive:
		return
	health = maxi(0, health - amount)
	_update_hp_bar()
	_flash()
	_show_damage(amount)
	_knockback = Vector2(dir.x * 260.0 * (0.35 if is_boss else 1.0), 0.0)
	match kind:
		"boar":
			_play_locked("hit", 0.2)
		"bee":
			_play_locked("hit", 0.2)
		"snail":
			_play_locked("hide", 0.35)
		"boss":
			_play_locked("hit", 0.25)
	if health <= 0:
		_die()


func _die() -> void:
	alive = false
	collision_layer = 0
	collision_mask = 0
	velocity = Vector2.ZERO
	died.emit(reward, global_position, is_boss)
	if kind == "snail":
		sprite.play("dead")
		await get_tree().create_timer(1.0).timeout
	queue_free()


func _update_hp_bar() -> void:
	var ratio := clampf(float(health) / float(max_health), 0.0, 1.0)
	hp_fill.size.x = 38.0 * ratio
	hp_fill.color = Color(0.9, 0.2, 0.2).lerp(Color(0.25, 0.9, 0.35), ratio)
	hp_bg.visible = health < max_health and not is_boss
	health_changed.emit(health, max_health)


func _flash() -> void:
	modulate = Color(2.0, 2.0, 2.0)
	var tween := create_tween()
	tween.tween_property(self, "modulate", Color.WHITE, 0.12)


func _show_damage(amount: int) -> void:
	var label := Label.new()
	label.text = str(amount)
	label.add_theme_font_size_override("font_size", 18)
	label.add_theme_color_override("font_color", Color(1.0, 0.95, 0.6))
	label.position = Vector2(-8.0, _damage_y)
	label.z_index = 25
	add_child(label)
	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(label, "position:y", _damage_y - 32.0, 0.45)
	tween.tween_property(label, "modulate:a", 0.0, 0.45)
	tween.finished.connect(label.queue_free)
