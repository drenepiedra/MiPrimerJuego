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

# Jefes que van rotando cada 5 pisos. El arte base se reutiliza a gran escala
# con tinte y comportamiento propios.
const BOSS_DEFS := {
	"golem": {
		"name": "GOLLUX", "frames": "boss",
		"scale": 1.4, "shape": Vector2(90, 100), "sprite_y": -40.0,
		"hp": 170, "speed": 62.0, "damage": 20, "reward": 30,
		"tint": Color(1, 1, 1), "hit_radius": 58.0, "flying": false,
	},
	"boar": {
		"name": "REY JABALÍ", "frames": "boar",
		"scale": 2.5, "shape": Vector2(104, 52), "sprite_y": -14.0,
		"hp": 230, "speed": 95.0, "damage": 22, "reward": 35,
		"tint": Color(1.0, 0.62, 0.52), "hit_radius": 66.0, "flying": false,
	},
	"snail": {
		"name": "CARACOL ANCESTRAL", "frames": "snail",
		"scale": 3.0, "shape": Vector2(96, 48), "sprite_y": -24.0,
		"hp": 310, "speed": 48.0, "damage": 24, "reward": 40,
		"tint": Color(0.78, 0.6, 1.0), "hit_radius": 64.0, "flying": false,
	},
	"bee": {
		"name": "REINA ABEJA", "frames": "bee",
		"scale": 2.2, "shape": Vector2(64, 48), "sprite_y": -8.0,
		"hp": 190, "speed": 135.0, "damage": 18, "reward": 38,
		"tint": Color(1.0, 0.86, 0.4), "hit_radius": 54.0, "flying": true,
	},
}

var kind := "boar"
var boss_kind := ""
var display_name := ""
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
var _base_tint := Color.WHITE
var _facing := -1.0

# Estado de los jefes con ataque especial (jabali y abeja)
var _bstate := "chase"
var _btimer := 0.0
var _dash_dir := -1.0
var _dash_target := Vector2.ZERO
var _did_hit := false

@onready var sprite: AnimatedSprite2D = $Sprite
@onready var collision: CollisionShape2D = $CollisionShape2D
@onready var hp_bg: ColorRect = $HealthBG
@onready var hp_fill: ColorRect = $HealthBG/HealthFill


func _ready() -> void:
	add_to_group("enemies")
	_player = get_tree().get_first_node_in_group("player")
	health = max_health
	_update_hp_bar()


func setup(p_kind: String, floor_num: int, boss_variant := "golem", tier := 0) -> void:
	kind = p_kind
	alive = true
	is_boss = false
	flying = false
	boss_kind = ""
	display_name = ""
	_base_tint = Color.WHITE
	sprite.modulate = Color.WHITE
	_bstate = "chase"
	_btimer = 0.0
	_did_hit = false
	_anim_lock = 0.0
	_knockback = Vector2.ZERO

	if kind == "boss":
		is_boss = true
		boss_kind = boss_variant
		var def: Dictionary = BOSS_DEFS.get(boss_kind, BOSS_DEFS["golem"])
		display_name = def["name"] + _tier_suffix(tier)
		sprite.sprite_frames = FRAMES[def["frames"]]
		sprite.scale = Vector2(def["scale"], def["scale"])
		sprite.position = Vector2(0, def["sprite_y"])
		_base_tint = def["tint"]
		sprite.modulate = _base_tint
		flying = def["flying"]
		_set_shape(def["shape"])
		max_health = int(def["hp"]) + floor_num * 10 + tier * 90
		speed = float(def["speed"]) + floor_num * 0.4
		damage = int(def["damage"]) + tier * 4
		reward = int(def["reward"]) + floor_num * 2
		hit_radius = def["hit_radius"]
		_damage_y = -110.0 if boss_kind == "golem" else -90.0
		hp_bg.position = Vector2(-20, -56)
		match boss_kind:
			"golem":
				sprite.play("idle")
			"boar":
				sprite.play("idle")
			"snail":
				sprite.play("walk")
			"bee":
				sprite.play("fly")
				_bstate = "hover"
	else:
		sprite.sprite_frames = FRAMES[kind]
		match kind:
			"boar":
				max_health = 45
				speed = 95.0 + floor_num * 2.0
				damage = 10
				reward = 1
				hit_radius = 28.0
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
				flying = true
				_set_shape(Vector2(30, 22))
				sprite.scale = Vector2(1.0, 1.0)
				sprite.position = Vector2(0, -4)
				_damage_y = -56.0
				hp_bg.position = Vector2(-20, -46)
				sprite.play("fly")
	health = max_health
	_update_hp_bar()


func _tier_suffix(tier: int) -> String:
	if tier <= 0:
		return ""
	var romans := ["", "II", "III", "IV", "V"]
	if tier < romans.size():
		return " " + romans[tier]
	return " " + str(tier + 1)


func _set_shape(size: Vector2) -> void:
	var shape := RectangleShape2D.new()
	shape.size = size
	collision.shape = shape


func _physics_process(delta: float) -> void:
	if not alive:
		return
	if not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group("player")
	_time += delta
	_attack_cd = maxf(0.0, _attack_cd - delta)
	_anim_lock = maxf(0.0, _anim_lock - delta)
	_btimer = maxf(0.0, _btimer - delta)

	if flying:
		_fly_behavior(delta)
		return

	if not is_on_floor():
		velocity.y += GRAVITY * delta

	var dx := 0.0
	if is_instance_valid(_player):
		dx = _player.global_position.x - global_position.x
	var dist := absf(dx)

	if is_boss:
		_boss_ground(delta, dist, dx)
	else:
		_normal_ground(dist, dx)

	velocity.x += _knockback.x
	_knockback.x = move_toward(_knockback.x, 0.0, 1500.0 * delta)
	move_and_slide()
	global_position.x = clampf(global_position.x, 32.0, 1248.0)
	_update_anim()


func _normal_ground(dist: float, dx: float) -> void:
	var stop_range := 46.0
	if dist > stop_range:
		velocity.x = signf(dx) * speed
		_face_towards(signf(dx))
	else:
		velocity.x = 0.0
		_face_towards(signf(dx))
		if _attack_cd <= 0.0 and is_instance_valid(_player):
			if absf(_player.global_position.y - global_position.y) < 70.0:
				_attack_cd = 1.1
				_player.take_damage(damage, global_position)


func _boss_ground(delta: float, dist: float, dx: float) -> void:
	match boss_kind:
		"golem":
			_boss_melee(dist, dx, 72.0, "attack", 1.8, 0.8)
		"snail":
			_boss_melee(dist, dx, 78.0, "hide", 2.0, 0.4)
		"boar":
			_boar_boss(delta, dist, dx)


func _boss_melee(dist: float, dx: float, stop_range: float, anim: String, cooldown: float, lock: float) -> void:
	if dist > stop_range:
		velocity.x = signf(dx) * speed
		_face_towards(signf(dx))
		return
	velocity.x = 0.0
	_face_towards(signf(dx))
	if _attack_cd <= 0.0 and is_instance_valid(_player):
		if absf(_player.global_position.y - global_position.y) < 95.0:
			_attack_cd = cooldown
			_player.take_damage(damage, global_position)
			_play_locked(anim, lock)


func _boar_boss(delta: float, dist: float, dx: float) -> void:
	match _bstate:
		"chase":
			if dist > 260.0:
				velocity.x = signf(dx) * speed
				_face_towards(signf(dx))
			else:
				velocity.x = move_toward(velocity.x, 0.0, speed * 5.0 * delta)
				_face_towards(signf(dx))
			if dist <= 260.0 and _attack_cd <= 0.0:
				_bstate = "windup"
				_btimer = 0.5
				_dash_dir = signf(dx)
				_attack_cd = 3.0
				_play_locked("hit", 0.5)
		"windup":
			velocity.x = 0.0
			_face_towards(_dash_dir)
			if _btimer <= 0.0:
				_bstate = "dash"
				_btimer = 0.55
				_did_hit = false
		"dash":
			velocity.x = _dash_dir * speed * 4.0
			_face_towards(_dash_dir)
			if not _did_hit and is_instance_valid(_player):
				if absf(_player.global_position.x - global_position.x) < 85.0 \
						and absf(_player.global_position.y - global_position.y) < 90.0:
					_player.take_damage(damage, global_position)
					_did_hit = true
			if _btimer <= 0.0:
				_bstate = "rest"
				_btimer = 0.7
		"rest":
			velocity.x = move_toward(velocity.x, 0.0, speed * 4.0 * delta)
			if _btimer <= 0.0:
				_bstate = "chase"


func _fly_behavior(delta: float) -> void:
	if not is_instance_valid(_player):
		return
	var dx: float = _player.global_position.x - global_position.x

	if is_boss and boss_kind == "bee":
		_bee_boss(delta, dx)
		_update_anim()
		return

	if absf(dx) > 60.0:
		global_position.x += signf(dx) * speed * delta
		_face_towards(signf(dx))
	global_position.y = FLY_HEIGHT + sin(_time * 2.2) * 14.0
	global_position.x = clampf(global_position.x, 32.0, 1248.0)
	if absf(dx) < 70.0 and absf(_player.global_position.y - global_position.y) < 90.0:
		if _attack_cd <= 0.0:
			_attack_cd = 1.2
			_player.take_damage(damage, global_position)
			_play_locked("attack", 0.45)
	_update_anim()


func _bee_boss(delta: float, dx: float) -> void:
	match _bstate:
		"hover":
			var target_y := FLY_HEIGHT - 40.0
			global_position.x = move_toward(global_position.x, _player.global_position.x, speed * delta)
			global_position.y = lerpf(global_position.y, target_y + sin(_time * 2.6) * 16.0, 0.12)
			global_position.x = clampf(global_position.x, 32.0, 1248.0)
			_face_towards(signf(dx))
			if absf(dx) < 420.0 and _attack_cd <= 0.0:
				_bstate = "dive"
				_btimer = 0.55
				_dash_target = _player.global_position + Vector2(0, -12)
				_did_hit = false
				_attack_cd = 2.8
				_play_locked("attack", 0.55)
		"dive":
			global_position = global_position.move_toward(_dash_target, speed * 5.0 * delta)
			_face_towards(signf(_dash_target.x - global_position.x))
			if not _did_hit and is_instance_valid(_player):
				if global_position.distance_to(_player.global_position) < 56.0:
					_player.take_damage(damage, global_position)
					_did_hit = true
			if _btimer <= 0.0:
				_bstate = "hover"


func _face_towards(dir: float) -> void:
	if absf(dir) < 0.01:
		return
	_facing = signf(dir)
	# El arte de los enemigos mira a la izquierda por defecto.
	sprite.flip_h = _facing > 0.0


func _update_anim() -> void:
	if _anim_lock > 0.0:
		return
	if is_boss:
		var moving := absf(velocity.x) > 5.0
		match boss_kind:
			"golem":
				_play_anim("move" if moving else "idle")
			"boar":
				_play_anim("run" if moving else "idle")
			"snail":
				_play_anim("walk")
			"bee":
				_play_anim("fly")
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
	Audio.play_sfx("hit", randf_range(0.92, 1.08))
	_knockback = Vector2(dir.x * 260.0 * (0.25 if is_boss else 1.0), 0.0)
	if is_boss:
		match boss_kind:
			"snail":
				_play_locked("hide", 0.3)
			_:
				_play_locked("hit", 0.22)
	else:
		match kind:
			"boar":
				_play_locked("hit", 0.2)
			"bee":
				_play_locked("hit", 0.2)
			"snail":
				_play_locked("hide", 0.35)
	if health <= 0:
		_die()


func _die() -> void:
	alive = false
	collision_layer = 0
	collision_mask = 0
	velocity = Vector2.ZERO
	died.emit(reward, global_position, is_boss)
	Audio.play_sfx("enemy_die", randf_range(0.85, 1.05))
	if kind == "snail" or (is_boss and boss_kind == "snail"):
		sprite.play("dead")
		await get_tree().create_timer(1.0).timeout
	else:
		var tween := create_tween()
		tween.set_parallel(true)
		tween.tween_property(self, "modulate:a", 0.0, 0.28)
		tween.tween_property(sprite, "scale", sprite.scale * 0.75, 0.28)
		await tween.finished
	queue_free()


func _update_hp_bar() -> void:
	var ratio := clampf(float(health) / float(max_health), 0.0, 1.0)
	hp_fill.size.x = 38.0 * ratio
	hp_fill.color = Color(0.9, 0.2, 0.2).lerp(Color(0.25, 0.9, 0.35), ratio)
	hp_bg.visible = health < max_health and not is_boss
	health_changed.emit(health, max_health)


func _flash() -> void:
	sprite.modulate = Color(2.0, 2.0, 2.0)
	var tween := create_tween()
	tween.tween_property(sprite, "modulate", _base_tint, 0.12)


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
