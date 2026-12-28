extends CharacterBody2D

signal died(reward: int, pos: Vector2, was_boss: bool)
signal health_changed(current: int, maximum: int)

const Arena := preload("res://torre/arena.gd")
const PROJECTILE := preload("res://efectos/projectile.tscn")
const HAZARD := preload("res://efectos/hazard.tscn")
const BossScythe := preload("res://enemigos/jefes/boss_scythe.gd")
const Fx := preload("res://efectos/fx.gd")
const GLOW_TEX := preload("res://assets/environment/glow.png")
const FIRE_COL := Color(1.0, 0.45, 0.14)
const TOXIC_COL := Color(0.32, 1.0, 0.45)
const HOLY_COL := Color(1.0, 0.85, 0.45)
const CRYSTAL_COL := Color(1.0, 0.42, 0.88)
const VIOLET_COL := Color(0.68, 0.42, 1.0)
const FRAMES := {
	"boar": preload("res://assets/generated/boar_frames.tres"),
	"slime": preload("res://assets/generated/slime_frames.tres"),
	"bee": preload("res://assets/generated/bee_frames.tres"),
	"mage": preload("res://assets/generated/mage_frames.tres"),
	"goblin": preload("res://assets/generated/goblin_frames.tres"),
	"bat": preload("res://assets/generated/bat_frames.tres"),
	"beast": preload("res://assets/generated/beast_frames.tres"),
	"hero": preload("res://assets/generated/hero_frames.tres"),
	"boss_espectro": preload("res://assets/generated/boss_espectro_frames.tres"),
	"boss_bestia": preload("res://assets/generated/boss_bestia_frames.tres"),
	"boss_luna": preload("res://assets/generated/boss_luna_frames.tres"),
	"boss_esqueleto": preload("res://assets/generated/boss_esqueleto_frames.tres"),
	"boss_angel": preload("res://assets/generated/boss_angel_frames.tres"),
	"boss_golem": preload("res://assets/generated/boss_golem_frames.tres"),
}

const FEET_Y := 24.0  # pies de los enemigos terrestres en su celda de 64x64
const BOSS_ORDER_NEW := ["espectro", "bestia", "luna", "esqueleto", "angel", "golem"]
const BOSS_DEFS := {
	"espectro": {
		"name": "ESPECTRO ARCANO", "frames": "boss_espectro", "scale": 1.0, "shape": Vector2(44, 50),
		"hp": 230, "speed": 86.0, "damage": 16, "reward": 42, "hit_radius": 34.0,
		"tint": Color(1, 1, 1), "flying": true, "art_left": false,
	},
	"bestia": {
		"name": "BESTIA VORAZ", "frames": "boss_bestia", "scale": 1.0, "shape": Vector2(120, 66),
		"hp": 260, "speed": 104.0, "damage": 24, "reward": 45, "hit_radius": 54.0,
		"tint": Color(1, 1, 1), "flying": false, "art_left": true,
	},
	"luna": {
		"name": "LUNA MALDITA", "frames": "boss_luna", "scale": 1.0, "shape": Vector2(42, 48),
		"hp": 240, "speed": 90.0, "damage": 18, "reward": 48, "hit_radius": 36.0,
		"tint": Color(1, 1, 1), "flying": true, "art_left": false,
	},
	"esqueleto": {
		"name": "ESQUELETO ESPECTRAL", "frames": "boss_esqueleto", "scale": 1.0, "shape": Vector2(40, 50),
		"hp": 280, "speed": 124.0, "damage": 20, "reward": 48, "hit_radius": 36.0,
		"tint": Color(1, 1, 1), "flying": false, "art_left": false,
	},
	"angel": {
		"name": "ÁNGEL CELESTIAL", "frames": "boss_angel", "scale": 1.0, "shape": Vector2(48, 48),
		"hp": 300, "speed": 148.0, "damage": 18, "reward": 52, "hit_radius": 38.0,
		"tint": Color(1, 1, 1), "flying": true, "art_left": true,
	},
	"golem": {
		"name": "GÓLEM CRISTALINO", "frames": "boss_golem", "scale": 1.0, "shape": Vector2(50, 54),
		"hp": 330, "speed": 84.0, "damage": 26, "reward": 55, "hit_radius": 40.0,
		"tint": Color(1, 1, 1), "flying": false, "art_left": false,
	},
}

# Jefes que ademas atacan al piso: que cae y cuanto dano hace.
const STRIKES := {
	"espectro": {"variant": "arcane", "damage": 14, "color": VIOLET_COL},
	"luna": {"variant": "moon", "damage": 14, "color": TOXIC_COL},
	"golem": {"variant": "rock", "damage": 18, "color": Color(1.0, 0.72, 0.4)},
}
# Esqueleto: de lejos alterna estos ataques, para que no baste con alejarse.
const SKELETON_FAR := ["throw_windup", "bones_windup", "leap_windup"]
const SKELETON_MELEE := 150.0  # por debajo, giro
const SKELETON_NEAR := 250.0  # por debajo, embestida o huesos
const SKELETON_PARRY := 3  # rechaza uno de cada tantos shuriken
const LEAP_TIME := 0.62
const LEAP_HEIGHT := 150.0
const LEAP_RADIUS := 84.0
const BONE_STEP := 62.0
const BONE_COL := Color(1.0, 0.2, 0.18)
const STRIKE_DELAY := 1.0
const STRIKE_GAP := 0.16

const Impacto := preload("res://efectos/impacto.gd")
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
var _detour_point := Vector2.ZERO
var _detour_t := 0.0
var obstacles: Array[Rect2] = []  # cajas del piso; las asigna main.gd
var hurt_radius := 14.0
var alive := true
var has_own_script := false  # zonas nuevas: decide su gesto de dolor y trae animacion de muerte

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
var _hits_done := 0
var boss_tier := 0
var _extra_cd := 0.0
var _fx_timer := 0.0
var _cast_wave := 0
var _cast_total := 0.0
var _flames: Array[Vector2] = []
var _wander_t := 0.0
var _wander_target := Vector2.ZERO
var _boss_invuln := false
var _aura: Sprite2D = null
var _aura_alpha := 0.4
var _frozen := 0.0
# Lluvia de proyectiles al piso (Espectro, Luna y Gólem).
var _strike_next := false  # alterna con el ataque propio del jefe
var _strikes_left := 0
var _strike_idx := 0
var _strike_t := 0.0
# Esqueleto
var _far_idx := 0
var _near_bones := false
var _shots_taken := 0
var _scythe: Node2D = null  # en vuelo; sin ella no puede atacar

@onready var sprite: AnimatedSprite2D = $Sprite
@onready var collision: CollisionShape2D = $CollisionShape2D
@onready var hp_bg: ColorRect = $HealthBG
@onready var hp_fill: ColorRect = $HealthBG/HealthFill


func _ready() -> void:
	if Impacto.active:
		Impacto.active.dress(self)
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
	_hits_done = 0
	boss_tier = 0
	_extra_cd = 0.0
	_fx_timer = 0.0
	_cast_wave = 0
	_cast_total = 0.0
	_flames.clear()
	_strike_next = false
	_strikes_left = 0
	_far_idx = 0
	_near_bones = false
	_shots_taken = 0
	_wander_t = 0.0
	_wander_target = global_position
	_boss_invuln = false
	_anim_lock = 0.0
	_knockback = Vector2.ZERO
	_art_faces_left = true
	_strafe = 1.0 if randf() > 0.5 else -1.0
	_attack_cd = randf_range(0.5, 1.2)
	sprite.visible = true
	if _aura != null:
		_aura.visible = false

	if kind == "boss":
		is_boss = true
		boss_kind = boss_variant
		boss_tier = tier
		var def: Dictionary = BOSS_DEFS.get(boss_kind, BOSS_DEFS["espectro"])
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
		match boss_kind:
			"espectro":
				hurt_radius = 30.0
			"bestia":
				hurt_radius = 56.0
			"luna":
				hurt_radius = 30.0
			"esqueleto":
				hurt_radius = 34.0
			"angel":
				hurt_radius = 40.0
			"golem":
				hurt_radius = 36.0
			_:
				hurt_radius = hit_radius * 0.65
		_damage_y = -70.0
		hp_bg.position = Vector2(-20, -58)
		is_ranged = false
		sprite.play("idle")
		_attack_cd = randf_range(0.7, 1.3)
		match boss_kind:
			"espectro":
				_extra_cd = 1.8
				_ensure_aura(Color(0.62, 0.36, 1.0, 0.42), 1.45)
			"bestia":
				_extra_cd = 0.8
			"luna":
				_ensure_aura(Color(0.4, 1.0, 0.45, 0.36), 1.4)
			"angel":
				_ensure_aura(Color(1.0, 0.86, 0.5, 0.45), 2.0)
				_wander_target = global_position + Vector2(0, 140)
	else:
		sprite.sprite_frames = FRAMES[kind]
		_art_faces_left = kind not in ["slime", "goblin", "mage", "bat"]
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
				max_health = 82
				speed = 80.0 + floor_num * 1.6
				damage = 12
				reward = 2
				hit_radius = 17.0
				hurt_radius = 15.0
				_set_shape(Vector2(38, 24), FEET_Y)
				sprite.scale = Vector2(1.0, 1.0)
				sprite.play("idle")
			"goblin":
				max_health = 68
				speed = 112.0 + floor_num * 2.2
				damage = 14
				reward = 2
				hit_radius = 15.0
				hurt_radius = 13.0
				_set_shape(Vector2(26, 30), FEET_Y)
				sprite.scale = Vector2(1.0, 1.0)
				sprite.play("idle")
			"bat":
				max_health = 46
				speed = 150.0 + floor_num * 2.5
				damage = 11
				reward = 2
				hit_radius = 16.0
				hurt_radius = 14.0
				flying = true
				_set_shape(Vector2(28, 20))
				sprite.scale = Vector2(1.0, 1.0)
				sprite.play("fly")
			"bee":
				max_health = 35
				speed = 120.0 + floor_num * 2.0
				damage = 12
				reward = 2
				hit_radius = 16.0
				hurt_radius = 12.0
				flying = true
				_set_shape(Vector2(28, 28))
				sprite.scale = Vector2(1.0, 1.0)
				sprite.play("fly")
			"mage":
				max_health = 62
				speed = 78.0 + floor_num * 1.2
				damage = 12
				reward = 3
				hit_radius = 15.0
				hurt_radius = 13.0
				is_ranged = true
				_set_shape(Vector2(24, 32), FEET_Y)
				sprite.scale = Vector2(1.0, 1.0)
				sprite.play("idle")
		hp_bg.position = Vector2(-20, -40)
	health = max_health
	_update_hp_bar()


func _tier_suffix(tier: int) -> String:
	if tier <= 0:
		return ""
	var romans := ["", "II", "III", "IV", "V"]
	if tier < romans.size():
		return " " + romans[tier]
	return " " + str(tier + 1)


# feet_y: altura de los pies; la caja de colision termina justo ahi.
func _set_shape(size: Vector2, feet_y := size.y * 0.5) -> void:
	var shape := RectangleShape2D.new()
	shape.size = size
	collision.shape = shape
	collision.position.y = feet_y - size.y * 0.5


func _physics_process(delta: float) -> void:
	if not alive:
		return
	if _frozen > 0.0:
		_frozen -= delta
		if _frozen <= 0.0:
			_thaw()
		return
	if not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group("player")
	_time += delta
	_attack_cd = maxf(0.0, _attack_cd - delta)
	_extra_cd = maxf(0.0, _extra_cd - delta)
	_fx_timer = maxf(0.0, _fx_timer - delta)
	_anim_lock = maxf(0.0, _anim_lock - delta)
	_btimer = maxf(0.0, _btimer - delta)
	if _aura != null and _aura.visible:
		_aura.modulate.a = _aura_alpha * (0.78 + 0.22 * sin(_time * 4.5))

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
		_update_strikes(delta)
		move = _boss_update(delta, dir, dist)
	else:
		match kind:
			"slime":
				move = _slime_update(dir, dist)
			"goblin":
				move = _goblin_update(dir, dist)
			"mage":
				move = _mage_update(dir, dist)
			"bat":
				move = _bat_update(dir, dist)
			_:
				move = _normal_update(dir, dist)

	_detour_t = maxf(0.0, _detour_t - delta)
	if _detour_t > 0.0 and _bstate == "chase" and move != Vector2.ZERO:
		var to_corner := _detour_point - global_position
		if to_corner.length() < 3.0:
			_detour_t = 0.0
		else:
			move = to_corner.normalized() * move.length()

	velocity = move + _knockback
	_knockback = _knockback.move_toward(Vector2.ZERO, 1800.0 * delta)
	move_and_slide()
	if _detour_t <= 0.0 and _bstate == "chase" and get_slide_collision_count() > 0:
		if get_real_velocity().length() < move.length() * 0.35:
			_start_detour()
	global_position = Arena.keep_inside(global_position)
	_update_anim()


# Si una caja le corta el paso, rodea por la esquina mas cercana.
func _start_detour() -> void:
	var half: Vector2 = collision.shape.size * 0.5
	var center := collision.global_position
	for r in obstacles:
		var around := Rect2(r.position - half, r.size + half * 2.0)
		if not around.grow(3.0).has_point(center):
			continue
		around = around.grow(4.0)
		var end := around.end
		var corner := center
		if center.x > r.position.x - half.x + 1.0 and center.x < r.end.x + half.x - 1.0:
			corner.x = around.position.x if center.x < r.get_center().x else end.x
		else:
			corner.y = around.position.y if center.y < r.get_center().y else end.y
		_detour_point = corner - collision.position
		_detour_t = 2.0
		return


func _normal_update(dir: Vector2, dist: float) -> Vector2:
	if dist > 44.0:
		_face_towards(dir)
		return dir * speed
	_face_towards(dir)
	if _attack_cd <= 0.0 and is_instance_valid(_player):
		_attack_cd = 1.1
		_player.take_damage(damage, global_position)
	return Vector2.ZERO


# ---------------------------------------------------------------- ENEMIGOS NORMALES
# Cieno acido: persigue a saltos y se abalanza sobre el jugador.
func _slime_update(dir: Vector2, dist: float) -> Vector2:
	match _bstate:
		"chase":
			_face_towards(dir)
			if _attack_cd <= 0.0 and dist < 155.0 and is_instance_valid(_player):
				_bstate = "windup"
				_btimer = 0.36
				_did_hit = false
				_dash_target = _player.global_position
				_attack_cd = 1.8 + randf_range(0.0, 0.4)
				_play_locked("attack", 0.36)
				return Vector2.ZERO
			if dist > 34.0:
				return dir * speed
			if _attack_cd <= 0.0 and is_instance_valid(_player):
				_attack_cd = 1.15
				_player.take_damage(damage, global_position)
			return Vector2.ZERO
		"windup":
			if _btimer <= 0.0:
				_bstate = "leap"
				_btimer = 0.34
				var aim: Vector2 = _dash_target - global_position
				_dash_dir = aim.normalized() if aim.length() > 1.0 else dir
				_did_hit = false
				_play_locked("leap", 0.34)
			return Vector2.ZERO
		"leap":
			if not _did_hit and is_instance_valid(_player) and global_position.distance_to(_player.global_position) < 36.0:
				_player.take_damage(damage, global_position)
				_did_hit = true
			if _btimer <= 0.0:
				_bstate = "recover"
				_btimer = 0.28
				Fx.spawn(get_parent(), "acid", global_position + Vector2(0, FEET_Y), 0.0, 0.8, 0)
			return _dash_dir * speed * 3.3
		"recover":
			if _btimer <= 0.0:
				_bstate = "chase"
			return Vector2.ZERO
	return Vector2.ZERO


# Trasgo cuchillero: zigzaguea, se acerca y corta en arco con su daga.
func _goblin_update(dir: Vector2, dist: float) -> Vector2:
	match _bstate:
		"chase":
			_face_towards(dir)
			if _attack_cd <= 0.0 and dist < 100.0 and is_instance_valid(_player):
				_bstate = "windup"
				_btimer = 0.24
				_did_hit = false
				_dash_dir = dir
				_attack_cd = 1.35 + randf_range(0.0, 0.3)
				_play_locked("attack", 0.24 + 0.2)
				return Vector2.ZERO
			if dist > 38.0:
				var wob := sin(_time * 6.0 + float(get_instance_id() % 17)) * 0.38
				return (dir + dir.orthogonal() * wob).normalized() * speed
			return Vector2.ZERO
		"windup":
			_face_towards(_dash_dir)
			if _btimer <= 0.0:
				_bstate = "slash"
				_btimer = 0.2
				_did_hit = false
				_swing_fx("dagger", _dash_dir, 1.1)
			return Vector2.ZERO
		"slash":
			_face_towards(_dash_dir)
			if not _did_hit and is_instance_valid(_player):
				var to_p: Vector2 = _player.global_position - global_position
				if to_p.length() < 78.0 and absf(rad_to_deg(_dash_dir.angle_to(to_p))) <= 68.0:
					_player.take_damage(damage, global_position)
					_did_hit = true
			if _btimer <= 0.0:
				_bstate = "recover"
				_btimer = 0.2
			return _dash_dir * speed * 1.7
		"recover":
			if _btimer <= 0.0:
				_bstate = "chase"
			return Vector2.ZERO
	return Vector2.ZERO


# Cultista arcano: mantiene distancia, dispara dos orbes en abanico y se
# teletransporta por un portal si el jugador se le acerca demasiado.
func _mage_update(dir: Vector2, dist: float) -> Vector2:
	_face_towards(dir)
	if _bstate == "cast":
		if not _did_hit and _btimer <= 0.22 and is_instance_valid(_player):
			_did_hit = true
			var aim: Vector2 = (_player.global_position - global_position).normalized()
			if aim.length() < 0.1:
				aim = dir
			_shoot(aim, 0.0, damage, "violet", 250.0, 1.25)
			_shoot(aim, 11.0, damage, "violet", 250.0, 1.25)
			_shoot(aim, -11.0, damage, "violet", 250.0, 1.25)
		if _btimer <= 0.0:
			_bstate = "chase"
		return Vector2.ZERO
	if dist < 108.0 and _extra_cd <= 0.0 and is_instance_valid(_player):
		_magic_blink()
		return Vector2.ZERO
	var move := Vector2.ZERO
	if dist < 160.0:
		move = -dir * speed
	elif dist > 320.0:
		move = dir * speed
	else:
		move = dir.orthogonal() * speed * 0.55 * _strafe
	if dist > 0.01 and dist < 520.0 and _attack_cd <= 0.0:
		_bstate = "cast"
		_btimer = 0.46
		_did_hit = false
		_attack_cd = 1.6
		_play_locked("attack", 0.46)
		var charge := Fx.spawn(self, "charge", Vector2(26.0 * _facing, -8), 0.0, 0.7)
		charge.life = 0.24
		return Vector2.ZERO
	return move


func _magic_blink() -> void:
	_extra_cd = 2.8
	var portal_col := Color(0.68, 0.42, 1.0)
	_spawn_hazard(global_position, "portal", 26.0, 0.0, 0.45, 0.0, 0, portal_col)
	for attempt in 14:
		if not is_instance_valid(_player):
			break
		var a := randf_range(0.0, TAU)
		var cand: Vector2 = _player.global_position + Vector2(cos(a), sin(a)) * randf_range(185.0, 245.0)
		if not Arena.inner(90, 100, 90, 90).has_point(cand):
			continue
		if _in_crates(cand, 42.0):
			continue
		global_position = cand
		break
	_spawn_hazard(global_position, "portal", 26.0, 0.0, 0.45, 0.0, 0, portal_col)


# Murcielago sombrio: revolotea alrededor del jugador y se lanza en picado.
func _bat_update(dir: Vector2, dist: float) -> Vector2:
	match _bstate:
		"chase":
			_face_towards(dir)
			if _attack_cd <= 0.0 and dist < 270.0 and is_instance_valid(_player):
				_bstate = "windup"
				_btimer = 0.34
				_dash_target = _player.global_position
				_dash_dir = dir
				_did_hit = false
				_attack_cd = 1.9 + randf_range(0.0, 0.4)
				_play_locked("attack", 0.34 + 0.32)
				return Vector2.ZERO
			if not Arena.inner(95, 105, 95, 95).has_point(global_position):
				_strafe = -_strafe
			elif randf() < 0.006:
				_strafe = -_strafe
			var tangent := dir.orthogonal() * _strafe
			var radial := 0.0
			if dist > 225.0:
				radial = 1.0
			elif dist < 130.0:
				radial = -1.0
			return (tangent + dir * radial).normalized() * speed
		"windup":
			if _btimer <= 0.0:
				_bstate = "dive"
				_btimer = 0.32
			return Vector2.ZERO
		"dive":
			var to_t: Vector2 = _dash_target - global_position
			if not _did_hit and is_instance_valid(_player) and global_position.distance_to(_player.global_position) < 34.0:
				_player.take_damage(damage, global_position)
				_did_hit = true
			if _btimer <= 0.0:
				_bstate = "recover"
				_btimer = 0.3
			_face_towards(to_t if to_t.length() > 1.0 else _dash_dir)
			if to_t.length() < 16.0:
				return Vector2.ZERO
			return to_t.normalized() * speed * 3.1
		"recover":
			if _btimer <= 0.0:
				_bstate = "chase"
			return -dir * speed * 0.55
	return dir * speed


# Estela de un arma, pegada a quien la blande y girada hacia el golpe.
func _swing_fx(sheet: String, dir: Vector2, size := 1.0, offset := Vector2(0, -4)) -> void:
	var fx := Fx.spawn(self, sheet, offset, dir.angle(), size)
	if dir.x < 0.0:
		fx.scale.y = -size  # que el arco no quede boca abajo


func _shoot(dir: Vector2, spread_deg := 0.0, dmg := -1, style := "", spd := 300.0, orb_scale := 1.6, wobble := 0.0, origin := Vector2.INF) -> void:
	var base: Vector2 = global_position if origin == Vector2.INF else origin
	var p = PROJECTILE.instantiate()
	p.friendly = false
	p.damage = damage if dmg < 0 else dmg
	p.style = style
	p.orb_scale = orb_scale
	p.wobble = wobble
	if style != "":
		p.lifetime = 4.2
	p.velocity = dir.rotated(deg_to_rad(spread_deg)) * spd
	p.position = base + dir * 24.0 + Vector2(0, -8)
	get_parent().add_child(p)


func _safe_pos(pos: Vector2) -> Vector2:
	var area := Arena.inner(95, 105, 95, 75)
	var p := pos.clamp(area.position, area.end)
	for r in obstacles:
		var rr: Rect2 = r.grow(58.0)
		if rr.has_point(p):
			var cx: float = r.position.x + r.size.x * 0.5
			var cy: float = r.position.y + r.size.y * 0.5
			if absf(p.x - cx) * rr.size.y > absf(p.y - cy) * rr.size.x:
				p.x = rr.position.x - 2.0 if p.x < cx else rr.end.x + 2.0
			else:
				p.y = rr.position.y - 2.0 if p.y < cy else rr.end.y + 2.0
			p = p.clamp(area.position, area.end)
	return p


func _in_crates(pos: Vector2, margin: float) -> bool:
	for r in obstacles:
		if r.grow(margin).has_point(pos):
			return true
	return false


# Mira tambien entre los dos puntos, por si solo se corta la esquina de una caja.
func _crate_between(from: Vector2, to: Vector2) -> bool:
	var steps := ceili(from.distance_to(to) / 6.0)
	for i in range(1, steps):
		if _in_crates(from.lerp(to, float(i) / steps), 0.0):
			return true
	return false


func _spawn_hazard(pos: Vector2, mode: String, radius: float, delay: float, duration: float, tick: float, dmg: int, color: Color, variant := "crystal", angle := 0.0, length := 180.0, width := 40.0, spin_dir := 1.0, avoid_crates := true) -> Node2D:
	var h = HAZARD.instantiate()
	h.mode = mode
	h.variant = variant
	h.radius = radius
	h.delay = delay
	h.duration = duration
	h.tick = tick
	h.damage = dmg
	h.color = color
	h.angle = angle
	h.length = length
	h.width = width
	h.spin_dir = spin_dir
	h.position = _safe_pos(pos) if avoid_crates else pos
	get_parent().add_child(h)
	return h


func _ensure_aura(col: Color, sc: float) -> void:
	if _aura == null:
		_aura = Sprite2D.new()
		_aura.texture = GLOW_TEX
		_aura.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		_aura.z_index = -1
		_aura.position = Vector2(0, -10)
		var mat := CanvasItemMaterial.new()
		mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		_aura.material = mat
		add_child(_aura)
		move_child(_aura, 0)
	_aura.visible = true
	_aura.modulate = col
	_aura.scale = Vector2(sc, sc)
	_aura_alpha = col.a


func _boss_update(delta: float, dir: Vector2, dist: float) -> Vector2:
	match boss_kind:
		"espectro":
			return _boss_espectro(dir, dist)
		"bestia":
			return _boss_bestia(delta, dir, dist)
		"luna":
			return _boss_luna(delta, dir, dist)
		"esqueleto":
			return _boss_esqueleto(delta, dir, dist)
		"angel":
			return _boss_angel(delta, dir, dist)
		"golem":
			return _boss_golem(delta, dir, dist)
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


# ---------------------------------------------------------------- LLUVIA AL PISO
# Marca dianas en el piso y deja caer encima rocas, orbes o lunas.
func _start_strikes(count: int) -> void:
	_strikes_left = count
	_strike_idx = 0
	_strike_t = 0.0


func _update_strikes(delta: float) -> void:
	if _strikes_left <= 0 or not is_instance_valid(_player):
		return
	_strike_t -= delta
	if _strike_t > 0.0:
		return
	_strike_t = STRIKE_GAP
	_strikes_left -= 1
	var pos: Vector2 = _player.global_position
	if _strike_idx % 3 == 0:
		# Una de cada tres va a donde se dirige el jugador.
		pos += _player.velocity * 0.35
	else:
		pos += Vector2.RIGHT.rotated(randf_range(0.0, TAU)) * randf_range(110.0, 270.0)
	_strike_idx += 1
	var def: Dictionary = STRIKES[boss_kind]
	_spawn_hazard(pos, "strike", 56.0, STRIKE_DELAY, 0.0, 0.0, int(def["damage"]) + boss_tier * 3, def["color"], def["variant"])


# ---------------------------------------------------------------- JEFES NUEVOS
# Espectro Arcano: abre portales para desaparecer y salir por otro lado del
# terreno, y dispara abanicos de energía arcana desde el portal.
func _boss_espectro(dir: Vector2, dist: float) -> Vector2:
	match _bstate:
		"portal_in":
			_face_towards(dir)
			if _btimer <= 0.0:
				_espectro_vanish()
			return Vector2.ZERO
		"vanished":
			if _btimer <= 0.0:
				_espectro_appear(dir)
			return Vector2.ZERO
		"burst":
			_face_towards(dir)
			if not _did_hit and _btimer <= 0.28 and is_instance_valid(_player):
				_did_hit = true
				var aim: Vector2 = (_player.global_position + Vector2(0, -8) - global_position).normalized()
				if aim.length() < 0.1:
					aim = dir
				var n := 5 + boss_tier * 2
				var total_deg := 56.0 + boss_tier * 10.0
				for i in n:
					var ang: float = -total_deg * 0.5 + total_deg * float(i) / float(maxi(n - 1, 1))
					_shoot(aim, ang, 13 + boss_tier * 2, "violet", 265.0, 2.0)
			if _btimer <= 0.0:
				_bstate = "chase"
			return Vector2.ZERO
		"volley":
			_face_towards(dir)
			if not _did_hit and _btimer <= 0.2 and is_instance_valid(_player):
				_did_hit = true
				_strike_next = not _strike_next
				if _strike_next:
					_start_strikes(7 + boss_tier * 2)
					return Vector2.ZERO
				var aim2: Vector2 = (_player.global_position + Vector2(0, -8) - global_position).normalized()
				if aim2.length() < 0.1:
					aim2 = dir
				var shots: Array = [0, 15, -15]
				if boss_tier >= 2:
					shots = [-26, -9, 9, 26]
				for a in shots:
					_shoot(aim2, float(a), 12 + boss_tier * 2, "violet", 280.0, 2.0)
			if _btimer <= 0.0:
				_bstate = "chase"
			return Vector2.ZERO
		"chase":
			_face_towards(dir)
			if _extra_cd <= 0.0 and is_instance_valid(_player):
				_bstate = "portal_in"
				_btimer = 0.42
				_extra_cd = 4.4 - boss_tier * 0.5
				_play_locked("portal", 0.42)
				_spawn_hazard(global_position, "portal", 82.0, 0.0, 1.1, 0.0, 0, VIOLET_COL)
				return Vector2.ZERO
			var move := Vector2.ZERO
			if dist < 235.0:
				move = -dir * speed
			elif dist > 380.0:
				move = dir * speed
			else:
				move = dir.orthogonal() * speed * 0.65 * _strafe
			if _attack_cd <= 0.0 and dist < 560.0 and is_instance_valid(_player):
				_bstate = "volley"
				_btimer = 0.48
				_did_hit = false
				_attack_cd = 1.8
				_play_locked("attack", 0.48)
				return Vector2.ZERO
			return move
	return Vector2.ZERO


func _espectro_vanish() -> void:
	var exit_pos := global_position
	for attempt in 28:
		if not is_instance_valid(_player):
			break
		var a := randf_range(0.0, TAU)
		var d := randf_range(310.0, 440.0)
		var cand: Vector2 = _player.global_position + Vector2(cos(a), sin(a)) * d
		if cand.x < 115.0 or cand.x > 1165.0 or cand.y < 120.0 or cand.y > 620.0:
			continue
		if _in_crates(cand, 52.0):
			continue
		exit_pos = cand
		break
	if exit_pos == global_position:
		exit_pos = Vector2(randf_range(160.0, 1120.0), randf_range(150.0, 590.0))
	global_position = _safe_pos(exit_pos).clamp(Vector2(110, 115), Vector2(1170, 625))
	sprite.visible = false
	if _aura != null:
		_aura.visible = false
	_boss_invuln = true
	_bstate = "vanished"
	_btimer = 0.34
	_spawn_hazard(global_position, "portal", 86.0, 0.0, 1.15, 0.0, 0, VIOLET_COL)


func _espectro_appear(dir: Vector2) -> void:
	sprite.visible = true
	sprite.modulate = _base_tint
	if _aura != null:
		_aura.visible = true
	_boss_invuln = false
	_bstate = "burst"
	_btimer = 0.56
	_did_hit = false
	_attack_cd = maxf(_attack_cd, 0.8)
	_face_towards(dir)
	_play_locked("attack", 0.56)


# Bestia Voraz: muerde a la carrera y golpea el suelo abriendo grietas que
# escupen llamaradas y bolas de fuego en todas direcciones.
func _boss_bestia(delta: float, dir: Vector2, dist: float) -> Vector2:
	match _bstate:
		"chase":
			_face_towards(dir)
			if _attack_cd <= 0.0 and is_instance_valid(_player):
				_bstate = "slam_windup"
				_btimer = 0.36
				_attack_cd = 2.9
				_did_hit = false
				_play_locked("slam", 0.36)
				return Vector2.ZERO
			if _extra_cd <= 0.0 and dist < 340.0 and dist > 85.0 and is_instance_valid(_player):
				_bstate = "lunge_windup"
				_btimer = 0.26
				_extra_cd = 1.9
				_dash_dir = dir
				_did_hit = false
				_play_locked("attack", 0.54)
				return Vector2.ZERO
			return dir * speed
		"slam_windup":
			_face_towards(dir)
			if _btimer <= 0.0:
				_bstate = "fissure"
				_btimer = 0.62
				_did_hit = false
				_play_locked("slam_hit", 0.2)
				_bestia_open_fissures(dir)
			return Vector2.ZERO
		"fissure":
			if _btimer <= 0.0:
				if not _did_hit:
					_did_hit = true
					_bestia_spit_fireballs()
					_btimer = 0.26
				else:
					_bstate = "recover"
					_btimer = 0.42
			return Vector2.ZERO
		"lunge_windup":
			_face_towards(_dash_dir)
			if _btimer <= 0.0:
				_bstate = "lunge"
				_btimer = 0.3
			return Vector2.ZERO
		"lunge":
			_face_towards(_dash_dir)
			if not _did_hit and is_instance_valid(_player):
				if global_position.distance_to(_player.global_position) < 112.0:
					_player.take_damage(damage, global_position)
					_did_hit = true
			if _btimer <= 0.0:
				_bstate = "recover"
				_btimer = 0.46
			return _dash_dir * speed * 4.4
		"recover":
			if _btimer <= 0.0:
				_bstate = "chase"
			return Vector2.ZERO
	return Vector2.ZERO


func _bestia_open_fissures(dir: Vector2) -> void:
	_flames.clear()
	var target: Vector2 = _safe_pos(_player.global_position) if is_instance_valid(_player) else _safe_pos(global_position + dir * 150.0)
	_flames.append(target)
	_spawn_hazard(target, "eruption", 94.0, 0.62, 0.0, 0.0, damage, FIRE_COL, "fire")
	var perp := dir.orthogonal()
	if perp.length() < 0.1:
		perp = Vector2(1, 0)
	var p1 := _safe_pos(global_position + perp * 122.0 + dir * 30.0)
	var p2 := _safe_pos(global_position - perp * 122.0 + dir * 30.0)
	_flames.append(p1)
	_flames.append(p2)
	_spawn_hazard(p1, "eruption", 84.0, 0.64, 0.0, 0.0, int(damage * 0.75), FIRE_COL, "fire")
	_spawn_hazard(p2, "eruption", 84.0, 0.64, 0.0, 0.0, int(damage * 0.75), FIRE_COL, "fire")
	var extra_n := 1 + boss_tier
	for i in extra_n:
		var a := randf_range(0.0, TAU)
		var p := _safe_pos(target + Vector2(cos(a), sin(a)) * randf_range(115.0, 180.0))
		_flames.append(p)
		_spawn_hazard(p, "eruption", 76.0, 0.66 + 0.05 * float(i), 0.0, 0.0, int(damage * 0.65), FIRE_COL, "fire")


func _bestia_spit_fireballs() -> void:
	for k in _flames.size():
		var origin: Vector2 = _flames[k]
		var count := 5 if k == 0 else 4
		if boss_tier >= 2:
			count += 1
		if k >= 5:
			count = 3
		var off := randf_range(0.0, TAU)
		for j in count:
			var ang: float = off + TAU * float(j) / float(count) + randf_range(-0.24, 0.24)
			var spd := randf_range(185.0, 245.0)
			var wob := randf_range(16.0, 34.0) * (1.0 if randf() > 0.5 else -1.0)
			_shoot(Vector2.RIGHT.rotated(ang), 0.0, 10 + boss_tier * 2, "fire", spd, 1.9, wob, origin + Vector2(0, -6))


# Luna Maldita: desata oleadas de charcos tóxicos por toda la arena; cada
# oleada rodea al jugador y deja un charco bajo sus pies.
func _boss_luna(delta: float, dir: Vector2, dist: float) -> Vector2:
	_face_towards(dir)
	if _bstate == "cast":
		var waves := 3 + (1 if boss_tier >= 2 else 0)
		if _cast_wave < waves and _btimer <= _cast_total - float(_cast_wave) * 0.36:
			_luna_wave(_cast_wave)
			_cast_wave += 1
		if _btimer <= 0.0:
			_bstate = "chase"
		return Vector2.ZERO
	var move := Vector2.ZERO
	if dist < 180.0:
		move = -dir * speed
	elif dist > 330.0:
		move = dir * speed
	else:
		move = dir.orthogonal() * speed * 0.7 * _strafe
	if _attack_cd <= 0.0 and dist < 580.0 and is_instance_valid(_player):
		_strike_next = not _strike_next
		if not _strike_next:
			_start_strikes(9 + boss_tier * 2)
			_attack_cd = 3.0
			_play_locked("attack", 0.6)
			return Vector2.ZERO
		_bstate = "cast"
		_cast_wave = 0
		_cast_total = 1.44 + (0.36 if boss_tier >= 2 else 0.0)
		_btimer = _cast_total
		_attack_cd = 3.1 + (0.4 if boss_tier >= 2 else 0.0)
		_play_locked("attack", _cast_total)
		return Vector2.ZERO
	return move


func _luna_wave(_wave_idx: int) -> void:
	if not is_instance_valid(_player):
		return
	var center: Vector2 = _safe_pos(_player.global_position)
	var dmg := 8 + boss_tier * 2
	var off := randf_range(0.0, TAU)
	var count := 5 + (1 if boss_tier >= 2 else 0)
	for i in count:
		var a: float = off + TAU * float(i) / float(count)
		var p := _safe_pos(center + Vector2(cos(a), sin(a) * 0.82) * 170.0)
		_spawn_hazard(p, "vortex", 48.0, 0.8, 1.5, 0.45, dmg, TOXIC_COL)
	# Charco central bajo los pies del jugador.
	_spawn_hazard(center, "vortex", 56.0, 0.84, 1.45, 0.45, dmg, TOXIC_COL)
	# Charcos aleatorios por la arena.
	var rand_n := 3 + boss_tier
	for i in rand_n:
		var p := _safe_pos(Vector2(randf_range(120.0, 1160.0), randf_range(130.0, 620.0)))
		if p.distance_to(center) < 120.0:
			continue
		_spawn_hazard(p, "vortex", randf_range(42.0, 54.0), randf_range(0.72, 1.0), 1.4, 0.45, int(dmg * 0.75), TOXIC_COL)


# Esqueleto Espectral: de cerca gira la guadaña en 360° o embiste girando; de
# lejos la lanza como un bumerán, hace brotar huesos en línea hacia el jugador
# o salta sobre él. La guadaña rechaza parte de los shuriken (try_block_shot).
func _boss_esqueleto(_delta: float, dir: Vector2, dist: float) -> Vector2:
	match _bstate:
		"chase":
			_face_towards(dir)
			if _attack_cd <= 0.0 and is_instance_valid(_player):
				_skeleton_pick_attack(dir, dist)
				return Vector2.ZERO
			return dir * speed
		"spin_windup":
			_face_towards(dir)
			if _btimer <= 0.0:
				_bstate = "spin"
				_btimer = 0.62
				_play_locked("spin", 0.62)
				_skeleton_slash(SKELETON_MELEE, 0.66)
			return Vector2.ZERO
		"spin":
			_skeleton_hit(SKELETON_MELEE)
			if _btimer <= 0.0:
				_skeleton_rest(1.55, 0.32)
			return dir * speed * 0.45
		"dash_windup":
			_face_towards(_dash_dir)
			if _btimer <= 0.0:
				_bstate = "dash"
				_btimer = 0.36
				_play_locked("spin", 0.36)
				_skeleton_slash(118.0, 0.46)
			return Vector2.ZERO
		"dash":
			_skeleton_hit(118.0)
			if _btimer <= 0.0:
				_skeleton_rest(1.7, 0.3)
			return _dash_dir * speed * 5.2
		"throw_windup":
			_face_towards(dir)
			if _btimer <= 0.0:
				_bstate = "disarmed"
				_btimer = 0.24
				_play_locked("release", 0.24)
				_throw_scythe(dir)
			return Vector2.ZERO
		"disarmed":
			if not is_instance_valid(_scythe):
				_play_locked("catch", 0.24)
				_skeleton_rest(0.7, 0.24)
			return Vector2.ZERO
		"bones_windup":
			_face_towards(dir)
			if _btimer <= 0.0:
				_bstate = "bones"
				_btimer = 0.34
				_play_locked("stab", 0.34)
				_raise_bones(dir)
			return Vector2.ZERO
		"bones":
			if _btimer <= 0.0:
				_skeleton_rest(0.75, 0.2)
			return Vector2.ZERO
		"leap_windup":
			_face_towards(dir)
			if _btimer <= 0.0:
				_start_leap()
			return Vector2.ZERO
		"leap":
			var t := clampf(1.0 - _btimer / LEAP_TIME, 0.0, 1.0)
			sprite.position.y = -LEAP_HEIGHT * 4.0 * t * (1.0 - t)
			if _btimer <= 0.0:
				_end_leap()
				return Vector2.ZERO
			return _dash_dir
		"recover":
			if _btimer <= 0.0:
				_bstate = "chase"
			return Vector2.ZERO
	return Vector2.ZERO


func _skeleton_pick_attack(dir: Vector2, dist: float) -> void:
	_did_hit = false
	if dist < SKELETON_MELEE:
		_bstate = "spin_windup"
	elif dist < SKELETON_NEAR:
		_near_bones = not _near_bones
		_bstate = "bones_windup" if _near_bones else "dash_windup"
	else:
		_bstate = SKELETON_FAR[_far_idx % SKELETON_FAR.size()]
		_far_idx += 1
	match _bstate:
		"spin_windup", "dash_windup":
			_btimer = 0.3
			_dash_dir = dir
			_play_locked("windup", 0.3)
		"throw_windup":
			_btimer = 0.42
			_play_locked("throw", 0.42)
		"bones_windup":
			_btimer = 0.4
			_play_locked("raise", 0.4)
		"leap_windup":
			_btimer = 0.38
			_play_locked("crouch", 0.38)


# Pausa entre ataques: mas corta en las versiones II, III... y con poca vida.
func _skeleton_rest(cooldown: float, pause: float) -> void:
	_bstate = "recover"
	_btimer = pause
	_attack_cd = maxf(0.4, cooldown - boss_tier * 0.12) * (0.65 if _skeleton_enraged() else 1.0)


func _skeleton_enraged() -> bool:
	return health * 2 <= max_health


func _skeleton_hit(reach: float) -> void:
	if _did_hit or not is_instance_valid(_player):
		return
	if global_position.distance_to(_player.global_position) < reach:
		_player.take_damage(damage, global_position)
		_did_hit = true


func _skeleton_slash(radius: float, duration: float) -> void:
	var h = _spawn_hazard(global_position, "slash", radius, 0.0, duration, 0.0, 0, BONE_COL)
	h.follow = self


func _throw_scythe(dir: Vector2) -> void:
	Audio.play_sfx("attack", 0.6)
	_scythe = BossScythe.new()
	_scythe.setup(self, dir, int(damage * 0.9))
	get_parent().add_child(_scythe)


# Hileras de huesos que avanzan hacia el jugador y siguen de largo; las cajas
# las frenan. Con poca vida (o desde la version II) salen tres en abanico.
func _raise_bones(dir: Vector2) -> void:
	Audio.play_sfx("door", 0.75)
	var spreads := [0.0]
	if boss_tier >= 1 or _skeleton_enraged():
		spreads = [0.0, -0.42, 0.42]
	for spread: float in spreads:
		var step := dir.rotated(spread) * BONE_STEP
		var last := global_position
		for i in 11:
			var pos := global_position + step * (i + 1.2)
			if pos.x < 80.0 or pos.x > 1200.0 or pos.y < 80.0 or pos.y > 645.0 or _in_crates(pos + Vector2(0, 10), 16.0) or _crate_between(last, pos):
				break
			last = pos
			_spawn_hazard(pos, "bones", 40.0, 0.5 + 0.055 * i, 0.0, 0.0, int(damage * 0.7), BONE_COL, "", 0.0, 0.0, 0.0, 1.0, false)


# Salto hasta donde esta el jugador: la diana marca la caida y en el aire no
# se le puede golpear.
func _start_leap() -> void:
	_bstate = "leap"
	_btimer = LEAP_TIME
	_dash_target = _safe_pos(_player.global_position + _player.velocity * 0.2) if is_instance_valid(_player) else global_position
	_dash_dir = (_dash_target - global_position) / LEAP_TIME
	_boss_invuln = true
	_knockback = Vector2.ZERO
	collision_mask = 0  # pasa por encima de las cajas
	z_index = 5
	_play_locked("leap", LEAP_TIME)
	Audio.play_sfx("jump", 0.7)
	_spawn_hazard(_dash_target, "leap", LEAP_RADIUS, LEAP_TIME, 0.0, 0.0, int(damage * 1.2), BONE_COL)


func _end_leap() -> void:
	global_position = _dash_target
	sprite.position.y = 0.0
	collision_mask = 4
	z_index = 1
	_boss_invuln = false
	_play_locked("land", 0.36)
	Audio.play_sfx("door", 0.6)
	_skeleton_slash(LEAP_RADIUS * 1.2, 0.3)
	_skeleton_rest(0.9, 0.5)
	if boss_tier >= 1 or _skeleton_enraged():
		for i in 8:
			var pos := global_position + Vector2.RIGHT.rotated(TAU * i / 8.0) * Vector2(135, 105)
			if not _in_crates(pos + Vector2(0, 10), 16.0):
				_spawn_hazard(pos.clamp(Vector2(80, 80), Vector2(1200, 645)), "bones", 40.0, 0.45, 0.0, 0.0, int(damage * 0.7), BONE_COL, "", 0.0, 0.0, 0.0, 1.0, false)


# Lo llama cada shuriken que lo alcanza: true si lo rechaza. Girando los para
# todos; el resto del tiempo, uno de cada tres, y contraataca al momento.
func try_block_shot() -> bool:
	if boss_kind != "esqueleto" or _frozen > 0.0:
		return false
	if _bstate in ["spin", "dash"]:
		return true
	if _bstate != "chase":
		return false
	_shots_taken += 1
	if _shots_taken < SKELETON_PARRY:
		return false
	_shots_taken = 0
	_attack_cd = 0.0
	return true


# Ángel Celestial: vuela por toda la arena batiendo las alas y desata una
# lluvia de espadas de luz que marcan pasillos antes de tajar.
func _boss_angel(delta: float, dir: Vector2, dist: float) -> Vector2:
	_wander_t -= delta
	var to_wp: Vector2 = _wander_target - global_position
	if _wander_t <= 0.0 or to_wp.length() < 34.0:
		_angel_pick_waypoint()
		to_wp = _wander_target - global_position
	var move := Vector2.ZERO
	if to_wp.length() > 4.0:
		move = to_wp.normalized() * speed
	if _bstate == "cast":
		_fx_timer -= delta
		if _fx_timer <= 0.0 and float(_hits_done) < _cast_total:
			_fx_timer = 0.115
			_angel_sword()
			_hits_done += 1
		move *= 1.15
		if _btimer <= 0.0:
			_bstate = "chase"
			_attack_cd = 1.25
		_face_towards(move if move.length() > 0.1 else dir)
		return move
	if _attack_cd <= 0.0:
		_bstate = "cast"
		_hits_done = 0
		_cast_total = float(10 + boss_tier * 4)
		_btimer = 0.2 + _cast_total * 0.115
		_fx_timer = 0.1
	_face_towards(move if move.length() > 0.1 else dir)
	return move


func _angel_pick_waypoint() -> void:
	_wander_t = randf_range(0.9, 1.5)
	var center := Vector2(640, 380)
	if is_instance_valid(_player):
		center = _player.global_position
	for attempt in 14:
		var a := randf_range(0.0, TAU)
		var r := randf_range(190.0, 370.0)
		var p: Vector2 = center + Vector2(cos(a), sin(a) * 0.8) * r
		if p.x < 120.0 or p.x > 1160.0 or p.y < 125.0 or p.y > 610.0:
			continue
		if _in_crates(p, 44.0):
			continue
		_wander_target = p
		return
	_wander_target = Vector2(randf_range(160.0, 1120.0), randf_range(140.0, 590.0))


func _angel_sword() -> void:
	var pl_pos := global_position
	if is_instance_valid(_player):
		pl_pos = _player.global_position
	var idx := _hits_done
	var p := Vector2.ZERO
	var ang := randf_range(0.0, TAU)
	if idx % 2 == 0:
		# Espada cerca de la posición futura del jugador.
		var lead := Vector2.ZERO
		if is_instance_valid(_player):
			lead = _player.velocity * randf_range(0.1, 0.3)
		p = _safe_pos(pl_pos + lead + Vector2(randf_range(-42.0, 42.0), randf_range(-42.0, 42.0)))
		if idx % 4 == 0:
			var to_p: Vector2 = pl_pos - p
			if to_p.length() > 1.0:
				ang = to_p.angle() + randf_range(-0.3, 0.3)
	else:
		p = _safe_pos(Vector2(randf_range(125.0, 1155.0), randf_range(130.0, 615.0)))
		if idx % 4 == 1:
			var from_b: Vector2 = p - global_position
			ang = from_b.angle() + randf_range(-0.35, 0.35)
	_spawn_hazard(p, "sword", 0.0, 0.8, 0.0, 0.0, 16 + boss_tier * 3, HOLY_COL, "", ang, 210.0, 40.0)


# Gólem Cristalino: golpea el suelo y provoca una gran erupción de cristales
# alrededor del jugador (más área y más rápido).
func _boss_golem(delta: float, dir: Vector2, dist: float) -> Vector2:
	_face_towards(dir)
	if _bstate == "slam":
		if not _did_hit and _btimer <= 0.36 and is_instance_valid(_player):
			_did_hit = true
			_strike_next = not _strike_next
			if not _strike_next:
				_start_strikes(10 + boss_tier * 3)
				return Vector2.ZERO
			var target: Vector2 = _safe_pos(_player.global_position)
			_spawn_hazard(target, "eruption", 116.0, 0.85, 0.0, 0.0, damage, CRYSTAL_COL, "crystal")
			var off_a := randf_range(0.0, TAU)
			var base_n := 4
			for i in base_n + boss_tier * 2:
				var a: float = off_a + TAU * float(i) / float(base_n)
				var dd := 132.0 if i < base_n else randf_range(150.0, 205.0)
				var p := _safe_pos(target + Vector2(cos(a), sin(a) * 0.85) * dd)
				_spawn_hazard(p, "eruption", 88.0, 0.98 + 0.04 * float(i), 0.0, 0.0, int(damage * 0.7), CRYSTAL_COL, "crystal")
		if _btimer <= 0.0:
			_bstate = "chase"
		return Vector2.ZERO
	if _attack_cd <= 0.0 and dist < 480.0 and is_instance_valid(_player):
		_bstate = "slam"
		_btimer = 0.72
		_did_hit = false
		_attack_cd = 2.9
		_play_locked("attack", 0.68)
		return Vector2.ZERO
	return dir * speed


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
			"angel":
				# Alza la espada al empezar la lluvia y la mantiene en alto.
				if _bstate != "cast":
					_play_anim("fly")
				elif _hits_done < 2:
					_play_anim("raise")
				else:
					_play_anim("cast")
			"esqueleto":
				if _bstate == "disarmed":
					_play_anim("unarmed")
				else:
					_play_anim("walk" if velocity.length() > 24.0 else "idle")
			_:
				if velocity.length() > 24.0:
					_play_anim("walk")
				else:
					_play_anim("idle")
		return
	match kind:
		"boar":
			_play_anim("run")
		"slime", "goblin", "mage":
			_play_anim("walk" if velocity.length() > 14.0 else "idle")
		"bat", "bee":
			_play_anim("fly")


func _play_anim(anim_name: String) -> void:
	if sprite.animation != anim_name or not sprite.is_playing():
		sprite.play(anim_name)


func _play_locked(anim_name: String, duration: float) -> void:
	_anim_lock = duration
	sprite.play(anim_name)


func take_damage(amount: int, dir: Vector2) -> void:
	if not alive or _boss_invuln:
		return
	health = maxi(0, health - amount)
	_update_hp_bar()
	_flash()
	_show_damage(amount)
	if dir != Vector2.ZERO:  # el rayo trae su propio impacto
		Fx.spawn(get_parent(), "hit", global_position + Vector2(0, -8) - dir * 6.0, dir.angle(), 1.4 if is_boss else 1.1)
	Audio.play_sfx("hit", randf_range(0.92, 1.08))
	_knockback = dir * 110.0 if is_boss else Vector2.ZERO
	if Impacto.active:
		Impacto.active.hit(self, dir, health <= 0)
	if has_own_script:
		_play_hit()
	elif is_boss:
		match boss_kind:
			"knight":
				pass
			"portaestandarte":
				_play_hit()
			"esqueleto":
				# El golpe no corta los gestos de ataque, que avisan al jugador.
				if _bstate == "chase":
					_play_locked("hit", 0.2)
			_:
				_play_locked("hit", 0.2)
	else:
		match kind:
			"boar", "bee", "slime", "mage", "goblin", "bat":
				_play_locked("hit", 0.18)
			_:
				_play_hit()
	if health <= 0:
		_die()


# Gesto de dolor de los enemigos con script propio (field_enemy.gd, portaestandarte.gd).
func _play_hit() -> void:
	_play_locked("hit", 0.18)


# Hielo del jugador: quieto y azul. A los jefes les dura la mitad.
func freeze(seconds: float) -> void:
	if not alive or _boss_invuln:
		return
	_frozen = seconds * (0.5 if is_boss else 1.0)
	velocity = Vector2.ZERO
	modulate = Color(0.45, 0.85, 1.6)
	sprite.speed_scale = 0.0


func is_frozen() -> bool:
	return _frozen > 0.0


func _thaw() -> void:
	_frozen = 0.0
	modulate = Color.WHITE
	sprite.speed_scale = 1.0


func _die() -> void:
	alive = false
	if _frozen > 0.0:
		_thaw()
	_boss_invuln = false
	sprite.visible = true
	if _aura != null:
		_aura.visible = false
	collision_layer = 0
	collision_mask = 0
	velocity = Vector2.ZERO
	died.emit(reward, global_position, is_boss)
	Audio.play_sfx("enemy_die", randf_range(0.85, 1.05))
	var melts := kind == "slime"
	var magic := kind == "mage" or (is_boss and boss_kind == "archmage")
	var goblin_dies := kind == "goblin"
	var bat_dies := kind == "bat"
	if goblin_dies or bat_dies or magic:
		Fx.spawn(get_parent(), "poof", global_position + Vector2(0, FEET_Y - 4.0), 0.0, 1.0, 2)
	var beast_dies := is_boss and boss_kind == "cranial"
	var new_boss_dies := is_boss and (boss_kind in BOSS_ORDER_NEW or boss_kind == "portaestandarte" or has_own_script)
	if new_boss_dies:
		sprite.play("dead")
		await get_tree().create_timer(0.95).timeout
		var fade_tween := create_tween()
		fade_tween.tween_property(sprite, "modulate:a", 0.0, 0.3)
		await fade_tween.finished
	elif melts:
		sprite.play("dead")
		await get_tree().create_timer(0.75).timeout
	elif magic:
		sprite.play("dead")
		await get_tree().create_timer(0.62).timeout
	elif beast_dies:
		sprite.play("dead")
		await get_tree().create_timer(0.9).timeout
	elif goblin_dies or bat_dies or has_own_script or kind in ["ashigaru", "arquero", "cuervo", "capitan", "mastin", "ronin"]:
		sprite.play("dead")
		await get_tree().create_timer(0.55).timeout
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
