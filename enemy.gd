extends CharacterBody2D

signal died(reward: int, pos: Vector2, was_boss: bool)
signal health_changed(current: int, maximum: int)

const PROJECTILE := preload("res://projectile.tscn")
const FRAMES := {
	"boar": preload("res://assets/generated/boar_frames.tres"),
	"slime": preload("res://assets/generated/slime_frames.tres"),
	"bee": preload("res://assets/generated/bee_frames.tres"),
	"mage": preload("res://assets/generated/mage_frames.tres"),
	"goblin": preload("res://assets/generated/goblin_frames.tres"),
	"beast": preload("res://assets/generated/beast_frames.tres"),
	"hero": preload("res://assets/generated/hero_frames.tres"),
}

const BOSS_DEFS := {
	"cranial": {
		"name": "CRANIAL BEAST", "frames": "beast", "scale": 1.55, "shape": Vector2(86, 72),
		"hp": 230, "speed": 85.0, "damage": 22, "reward": 42, "hit_radius": 50.0,
		"tint": Color(1, 1, 1), "flying": false, "art_left": true,
	},
	"goblin_king": {
		"name": "REY GOBLIN", "frames": "goblin", "scale": 2.6, "shape": Vector2(86, 66),
		"hp": 250, "speed": 100.0, "damage": 22, "reward": 35, "hit_radius": 44.0,
		"tint": Color(1.0, 1.0, 1.0), "flying": false, "art_left": true,
	},
	"knight": {
		"name": "CABALLERO OSCURO", "frames": "hero", "scale": 1.8, "shape": Vector2(46, 46),
		"hp": 300, "speed": 95.0, "damage": 26, "reward": 45, "hit_radius": 34.0,
		"tint": Color(0.62, 0.4, 0.85), "flying": false, "art_left": false,
	},
	"bee": {
		"name": "REINA ABEJA", "frames": "bee", "scale": 1.9, "shape": Vector2(54, 54),
		"hp": 190, "speed": 140.0, "damage": 18, "reward": 38, "hit_radius": 32.0,
		"tint": Color(1.0, 0.86, 0.4), "flying": true, "art_left": true,
	},
	"archmage": {
		"name": "ARCHIMAGO", "frames": "mage", "scale": 2.4, "shape": Vector2(56, 56),
		"hp": 280, "speed": 78.0, "damage": 18, "reward": 50, "hit_radius": 34.0,
		"tint": Color(0.72, 0.6, 1.0), "flying": false, "art_left": true,
	},
	"specter": {
		"name": "ESPECTRO", "frames": "mage", "scale": 2.0, "shape": Vector2(52, 52),
		"hp": 260, "speed": 92.0, "damage": 22, "reward": 48, "hit_radius": 32.0,
		"tint": Color(0.5, 1.0, 1.0, 0.8), "flying": true, "art_left": true,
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
var is_ranged := false
var flying := false
var hit_radius := 22.0
var alive := true

var _player = null
var _attack_cd := 0.0
var _anim_lock := 0.0
var _knockback := Vector2.ZERO
var _time := 0.0
var _damage_y := -46.0
var _base_tint := Color.WHITE
var _facing := -1.0
var _art_faces_left := true
var _strafe := 1.0

var _bstate := "chase"
var _btimer := 0.0
var _dash_dir := Vector2.LEFT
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


func setup(p_kind: String, floor_num: int, boss_variant := "cranial", tier := 0) -> void:
	kind = p_kind
	alive = true
	is_boss = false
	is_ranged = false
	flying = false
	boss_kind = ""
	display_name = ""
	_base_tint = Color.WHITE
	sprite.modulate = Color.WHITE
	sprite.position = Vector2.ZERO
	_bstate = "chase"
	_btimer = 0.0
	_did_hit = false
	_anim_lock = 0.0
	_knockback = Vector2.ZERO
	_art_faces_left = true
	_strafe = 1.0 if randf() > 0.5 else -1.0
	_attack_cd = randf_range(0.5, 1.2)

	if kind == "boss":
		is_boss = true
		boss_kind = boss_variant
		var def: Dictionary = BOSS_DEFS.get(boss_kind, BOSS_DEFS["cranial"])
		display_name = def["name"] + _tier_suffix(tier)
		sprite.sprite_frames = FRAMES[def["frames"]]
		sprite.scale = Vector2(def["scale"], def["scale"])
		_base_tint = def["tint"]
		sprite.modulate = _base_tint
		flying = def["flying"]
		_art_faces_left = def.get("art_left", true)
		_set_shape(def["shape"])
		max_health = int(def["hp"]) + floor_num * 10 + tier * 90
		speed = float(def["speed"]) + floor_num * 0.4
		damage = int(def["damage"]) + tier * 4
		reward = int(def["reward"]) + floor_num * 2
		hit_radius = def["hit_radius"]
		_damage_y = -70.0
		hp_bg.position = Vector2(-20, -58)
		is_ranged = boss_kind == "archmage" or boss_kind == "specter"
		match boss_kind:
			"cranial":
				sprite.play("idle")
			"goblin_king":
				sprite.play("idle")
			"knight":
				sprite.play("idle")
			"bee":
				sprite.play("fly")
			"archmage", "specter":
				sprite.play("idle")
	else:
		sprite.sprite_frames = FRAMES[kind]
		match kind:
			"boar":
				max_health = 45
				speed = 100.0 + floor_num * 2.0
				damage = 10
				reward = 1
				hit_radius = 22.0
				_set_shape(Vector2(38, 28))
				sprite.scale = Vector2(1.5, 1.5)
				sprite.play("idle")
			"slime":
				max_health = 70
				speed = 58.0 + floor_num * 1.5
				damage = 12
				reward = 2
				hit_radius = 22.0
				_set_shape(Vector2(36, 30))
				sprite.scale = Vector2(1.8, 1.8)
				sprite.play("idle")
			"goblin":
				max_health = 60
				speed = 95.0 + floor_num * 2.0
				damage = 12
				reward = 2
				hit_radius = 22.0
				_set_shape(Vector2(34, 30))
				sprite.scale = Vector2(1.4, 1.4)
				sprite.play("idle")
			"bee":
				max_health = 35
				speed = 120.0 + floor_num * 2.0
				damage = 12
				reward = 2
				hit_radius = 16.0
				flying = true
				_set_shape(Vector2(28, 28))
				sprite.scale = Vector2(1.0, 1.0)
				sprite.play("fly")
			"mage":
				max_health = 55
				speed = 60.0 + floor_num * 1.0
				damage = 12
				reward = 3
				hit_radius = 20.0
				is_ranged = true
				_set_shape(Vector2(32, 34))
				sprite.scale = Vector2(1.2, 1.2)
				sprite.play("idle")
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

	var to := Vector2.ZERO
	var dist := 0.0
	if is_instance_valid(_player):
		to = _player.global_position - global_position
		dist = to.length()
	var dir := Vector2.ZERO
	if dist > 0.001:
		dir = to / dist

	var move := Vector2.ZERO
	if is_boss:
		move = _boss_update(delta, dir, dist)
	elif kind == "mage":
		move = _mage_update(dir, dist)
	else:
		move = _normal_update(dir, dist)

	velocity = move + _knockback
	_knockback = _knockback.move_toward(Vector2.ZERO, 1800.0 * delta)
	move_and_slide()
	global_position.x = clampf(global_position.x, 62.0, 1218.0)
	global_position.y = clampf(global_position.y, 62.0, 658.0)
	_update_anim()


func _normal_update(dir: Vector2, dist: float) -> Vector2:
	if dist > 44.0:
		_face_towards(dir)
		return dir * speed
	_face_towards(dir)
	if _attack_cd <= 0.0 and is_instance_valid(_player):
		_attack_cd = 1.1
		_player.take_damage(damage, global_position)
	return Vector2.ZERO


func _mage_update(dir: Vector2, dist: float) -> Vector2:
	var move := Vector2.ZERO
	if dist < 150.0:
		move = -dir * speed
	elif dist > 300.0:
		move = dir * speed
	else:
		move = dir.orthogonal() * speed * 0.45 * _strafe
	_face_towards(dir)
	if dist > 0.01 and dist < 480.0 and _attack_cd <= 0.0:
		_attack_cd = 1.8
		_shoot(dir)
		_play_locked("attack", 0.4)
	return move


func _shoot(dir: Vector2, spread_deg := 0.0, dmg := -1) -> void:
	var p = PROJECTILE.instantiate()
	p.friendly = false
	p.damage = damage if dmg < 0 else dmg
	p.velocity = dir.rotated(deg_to_rad(spread_deg)) * 300.0
	p.position = global_position + dir * 24.0
	get_parent().add_child(p)


func _boss_update(delta: float, dir: Vector2, dist: float) -> Vector2:
	match boss_kind:
		"cranial":
			return _cranial_beast(dir, dist)
		"goblin_king":
			return _boar_boss(delta, dir, dist)
		"knight":
			return _knight_boss(dir, dist)
		"bee":
			return _bee_boss(delta, dir, dist)
		"archmage":
			return _archmage(dir, dist)
		"specter":
			return _specter(delta, dir, dist)
	return Vector2.ZERO


func _cranial_beast(dir: Vector2, dist: float) -> Vector2:
	match _bstate:
		"chase":
			_face_towards(dir)
			if dist > 76.0:
				if dist < 250.0 and _attack_cd <= 0.0:
					_bstate = "windup"
					_btimer = 0.5
					_attack_cd = 2.4
					_play_locked("attack", 0.5)
					return Vector2.ZERO
				return dir * speed
			if _attack_cd <= 0.0:
				_bstate = "windup"
				_btimer = 0.5
				_attack_cd = 2.4
				_play_locked("attack", 0.5)
			return Vector2.ZERO
		"windup":
			if _btimer <= 0.0:
				_bstate = "rest"
				_btimer = 0.8
				_play_locked("hit", 0.35)
				if is_instance_valid(_player):
					if global_position.distance_to(_player.global_position) < 140.0:
						_player.take_damage(damage, global_position)
					for a in [0.0, 1.5708, 3.1416, 4.7124]:
						_shoot(Vector2.RIGHT.rotated(a), 0.0, 12)
			return Vector2.ZERO
		"rest":
			if _btimer <= 0.0:
				_bstate = "chase"
			return Vector2.ZERO
	return Vector2.ZERO


func _boar_boss(delta: float, dir: Vector2, dist: float) -> Vector2:
	match _bstate:
		"chase":
			_face_towards(dir)
			if dist < 320.0 and _attack_cd <= 0.0:
				_bstate = "windup"
				_btimer = 0.45
				_dash_dir = dir
				_attack_cd = 2.8
				_play_locked("hit", 0.45)
				return Vector2.ZERO
			return dir * speed
		"windup":
			_face_towards(_dash_dir)
			if _btimer <= 0.0:
				_bstate = "dash"
				_btimer = 0.45
				_did_hit = false
			return Vector2.ZERO
		"dash":
			_face_towards(_dash_dir)
			if not _did_hit and is_instance_valid(_player):
				if global_position.distance_to(_player.global_position) < 62.0:
					_player.take_damage(damage, global_position)
					_did_hit = true
			if _btimer <= 0.0:
				_bstate = "rest"
				_btimer = 0.6
			return _dash_dir * speed * 3.6
		"rest":
			if _btimer <= 0.0:
				_bstate = "chase"
			return Vector2.ZERO
	return Vector2.ZERO


func _knight_boss(dir: Vector2, dist: float) -> Vector2:
	_face_towards(dir)
	if dist > 52.0:
		return dir * speed
	if _attack_cd <= 0.0 and is_instance_valid(_player):
		_attack_cd = 1.6
		_player.take_damage(damage, global_position)
		_play_locked("attack", 0.6)
	return Vector2.ZERO


func _bee_boss(delta: float, dir: Vector2, dist: float) -> Vector2:
	match _bstate:
		"hover":
			_face_towards(dir)
			if dist < 460.0 and _attack_cd <= 0.0:
				_bstate = "dive"
				_btimer = 0.5
				_dash_target = _player.global_position
				_did_hit = false
				_attack_cd = 2.4
				_play_locked("attack", 0.5)
				return Vector2.ZERO
			if dist > 140.0:
				return dir * speed * 0.55
			return dir.orthogonal() * speed * 0.35 * _strafe
		"dive":
			var d := (_dash_target - global_position)
			if d.length() < 8.0:
				_bstate = "hover"
				return Vector2.ZERO
			if not _did_hit and is_instance_valid(_player):
				if global_position.distance_to(_player.global_position) < 52.0:
					_player.take_damage(damage, global_position)
					_did_hit = true
			if _btimer <= 0.0:
				_bstate = "hover"
			return d.normalized() * speed * 2.4
	return Vector2.ZERO


func _archmage(dir: Vector2, dist: float) -> Vector2:
	_face_towards(dir)
	var move := Vector2.ZERO
	if dist < 200.0:
		move = -dir * speed
	elif dist > 320.0:
		move = dir * speed
	else:
		move = dir.orthogonal() * speed * 0.4 * _strafe
	if dir.length() > 0.1 and dist < 520.0 and _attack_cd <= 0.0:
		_attack_cd = 1.8
		_shoot(dir, -16.0)
		_shoot(dir, 0.0)
		_shoot(dir, 16.0)
		_play_locked("attack", 0.45)
	return move


func _specter(delta: float, dir: Vector2, dist: float) -> Vector2:
	_face_towards(dir)
	if _attack_cd <= 0.0 and is_instance_valid(_player):
		_attack_cd = 2.6
		if dist > 90.0:
			var ang := randf_range(0.0, TAU)
			var target: Vector2 = _player.global_position + Vector2(cos(ang), sin(ang)) * randf_range(70.0, 110.0)
			global_position = target.clamp(Vector2(70, 70), Vector2(1210, 650))
			_play_locked("attack", 0.4)
			if global_position.distance_to(_player.global_position) < 80.0:
				_player.take_damage(damage, global_position)
			return Vector2.ZERO
		_player.take_damage(damage, global_position)
		_play_locked("attack", 0.4)
		return Vector2.ZERO
	return dir * speed


func _face_towards(vec: Vector2) -> void:
	if vec.length() < 0.01:
		return
	_facing = signf(vec.x)
	var moving_right := _facing > 0.0
	sprite.flip_h = moving_right if _art_faces_left else not moving_right


func _update_anim() -> void:
	if _anim_lock > 0.0:
		return
	if is_boss:
		match boss_kind:
			"cranial":
				_play_anim("idle")
			"goblin_king":
				_play_anim("walk")
			"knight":
				_play_anim("run")
			"bee":
				_play_anim("fly")
			"archmage", "specter":
				_play_anim("walk")
		return
	match kind:
		"boar":
			_play_anim("run")
		"slime", "goblin":
			_play_anim("walk")
		"bee":
			_play_anim("fly")
		"mage":
			_play_anim("walk")


func _play_anim(anim_name: String) -> void:
	if sprite.animation != anim_name or not sprite.is_playing():
		sprite.play(anim_name)


func _play_locked(anim_name: String, duration: float) -> void:
	_anim_lock = duration
	sprite.play(anim_name)


func take_damage(amount: int, dir: Vector2) -> void:
	if not alive:
		return
	health = maxi(0, health - amount)
	_update_hp_bar()
	_flash()
	_show_damage(amount)
	Audio.play_sfx("hit", randf_range(0.92, 1.08))
	_knockback = dir * (110.0 if is_boss else 220.0)
	if is_boss:
		match boss_kind:
			"knight":
				pass
			_:
				_play_locked("hit", 0.2)
	else:
		match kind:
			"boar", "bee", "slime", "mage", "goblin":
				_play_locked("hit", 0.2)
	if health <= 0:
		_die()


func _die() -> void:
	alive = false
	collision_layer = 0
	collision_mask = 0
	velocity = Vector2.ZERO
	died.emit(reward, global_position, is_boss)
	Audio.play_sfx("enemy_die", randf_range(0.85, 1.05))
	var melts := kind == "slime"
	var magic := kind == "mage" or (is_boss and boss_kind == "archmage")
	var goblin_dies := kind == "goblin"
	var beast_dies := is_boss and boss_kind == "cranial"
	if melts or magic:
		sprite.play("dead")
		await get_tree().create_timer(0.8).timeout
	elif beast_dies:
		sprite.play("dead")
		await get_tree().create_timer(0.9).timeout
	elif goblin_dies:
		sprite.play("dead")
		await get_tree().create_timer(0.5).timeout
	elif is_boss and boss_kind == "knight":
		sprite.play("dead")
		var tween := create_tween()
		tween.tween_property(sprite, "modulate:a", 0.0, 0.8)
		await tween.finished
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
