extends "res://enemy.gd"

# El Portaestandarte, jefe del Campo de las Banderas Rotas. De cerca encadena
# dos tajos; de lejos alterna el desenvaine (una linea avisa por donde pasa),
# los estandartes que caen y luego estallan, y las ondas de corte.
# Por debajo de media vida desenvaina tres veces seguidas y abre las ondas.
# Hoja creada con tools/make_standard_bearer_boss.gd.

signal enraged

const AimLine := preload("res://aim_line.gd")
const WarBanner := preload("res://war_banner.gd")
const BEARER_FRAMES := preload("res://assets/generated/portaestandarte_frames.tres")
const SPRITE_AT := Vector2(10, -62)  # deja los pies a la altura de los del jugador
const FAR_ATTACKS := ["sheathe", "raise", "windup_wave"]
const SLASH_RANGE := 150.0
const SLASH_REACH := 142.0
const DASH_RATE := 1350.0
const DASH_WIDTH := 46.0
const MAX_BANNERS := 6

var _line: Node2D
var _dashes_left := 0
var _raging := false


func setup(_kind: String, _floor_num: int, _boss_variant := "", _tier := 0) -> void:
	kind = "boss"
	is_boss = true
	boss_kind = "portaestandarte"
	display_name = "EL PORTAESTANDARTE"
	sprite.sprite_frames = BEARER_FRAMES
	sprite.position = SPRITE_AT
	_art_faces_left = false
	_set_shape(Vector2(54, 34), FEET_Y)
	max_health = 420
	speed = 104.0
	damage = 17
	reward = 45
	hit_radius = 36.0
	hurt_radius = 34.0
	_damage_y = -120.0
	_attack_cd = 1.2
	health = max_health
	_update_hp_bar()
	_face_towards(Vector2.RIGHT)
	_play_anim("idle")


func _face_towards(vec: Vector2) -> void:
	super(vec)
	# El dibujo no esta centrado en su celda: al darse la vuelta cambia de lado.
	sprite.position.x = -SPRITE_AT.x if sprite.flip_h else SPRITE_AT.x


func _play_hit() -> void:
	if _bstate == "chase":
		_play_locked("hit", 0.16)


func take_damage(amount: int, dir: Vector2) -> void:
	super(amount, dir)
	if alive and not _raging and health * 2 <= max_health:
		_raging = true
		_drop_line()
		_enter("raise")
		enraged.emit()


func _die() -> void:
	_drop_line()
	super()


func _boss_update(_delta: float, dir: Vector2, dist: float) -> Vector2:
	match _bstate:
		"chase":
			return _choose(dir, dist)
		"windup":
			if _btimer <= 0.0:
				_enter("slash")
		"slash", "slash2":
			_cut()
			if _btimer <= 0.0:
				if _bstate == "slash":
					_dash_dir = dir
					_face_towards(dir)
					_enter("slash2")
				else:
					_rest(0.45, 0.8)
			return _dash_dir * (260.0 if _btimer > 0.12 else 0.0)
		"sheathe":
			# Apunta al jugador hasta justo antes de salir.
			if _btimer > 0.2:
				_aim(dir, dist)
			if _btimer <= 0.0:
				_drop_line()
				_enter("dash")
				_btimer = _dash_target.length() / DASH_RATE
				_dash_dir = _dash_target.normalized()
		"dash":
			if not _did_hit and is_instance_valid(_player) and dist < DASH_WIDTH + 14.0:
				_player.take_damage(damage + 3, global_position)
				_did_hit = true
			if _btimer <= 0.0:
				_dashes_left -= 1
				if _dashes_left > 0:
					_start_sheathe(0.42)
				else:
					_rest(0.6, 1.0)
				return Vector2.ZERO
			return _dash_dir * DASH_RATE
		"raise":
			if not _did_hit and _btimer <= 0.2:
				_did_hit = true
				_call_banners()
			if _btimer <= 0.0:
				_rest(0.3, 0.9)
		"command":
			if not _did_hit and _btimer <= 0.3:
				_did_hit = true
				var wait := 0.0
				for banner in _banners():
					banner.detonate(wait)
					wait += 0.12
			if _btimer <= 0.0:
				_rest(0.2, 0.7)
		"windup_wave":
			_dash_dir = dir
			_face_towards(dir)
			if _btimer <= 0.0:
				_enter("wave")
		"wave":
			if not _did_hit and _btimer <= 0.2:
				_did_hit = true
				for angle in ([-24.0, 0.0, 24.0] if _raging else [0.0]):
					_shoot(_dash_dir, angle, damage - 2, "wave", 430.0)
			if _btimer <= 0.0:
				_far_idx_step()
		"rest":
			if _btimer <= 0.0:
				_bstate = "chase"
	return Vector2.ZERO


func _choose(dir: Vector2, dist: float) -> Vector2:
	_face_towards(dir)
	if _attack_cd > 0.0 or not is_instance_valid(_player) or _player.dead:
		return dir * speed * (0.8 if _raging else 0.55) if dist > SLASH_RANGE * 0.7 else Vector2.ZERO
	_dash_dir = dir
	if dist < SLASH_RANGE:
		_enter("windup")
		return Vector2.ZERO
	if _banners().size() >= 3 and _extra_cd <= 0.0:
		_extra_cd = 4.0
		_enter("command")
		return Vector2.ZERO
	var attack: String = FAR_ATTACKS[_far_idx % FAR_ATTACKS.size()]
	_far_idx += 1
	_cast_wave = 0
	if attack == "sheathe":
		_dashes_left = 3 if _raging else 1
		_start_sheathe(0.62)
	else:
		_enter(attack)
	return Vector2.ZERO


# Las ondas van en dos tandas, una por cada lado del tajo.
func _far_idx_step() -> void:
	_cast_wave += 1
	if _cast_wave < 2:
		_enter("windup_wave")
		_btimer = 0.24
	else:
		_rest(0.4, 0.9)


# Estado -> animacion y duracion.
func _enter(state: String) -> void:
	_bstate = state
	_did_hit = false
	match state:
		"windup":
			_btimer = 0.36
			_play_locked("windup", _btimer)
		"windup_wave":
			_btimer = 0.42
			_play_locked("windup", _btimer)
		"slash", "slash2":
			_btimer = 0.27
			_play_locked(state, _btimer)
			Audio.play_sfx("attack", 0.75 if state == "slash" else 0.85)
		"wave":
			_btimer = 0.27
			_play_locked("slash" if _cast_wave == 0 else "slash2", _btimer)
			Audio.play_sfx("attack", 0.6)
		"dash":
			_play_locked("dash", 0.5)
			Audio.play_sfx("attack", 0.55)
		"raise":
			_btimer = 0.7
			_play_locked("raise", _btimer)
		"command":
			_btimer = 0.55
			_play_locked("command", _btimer)
			Audio.play_sfx("boss", 1.3)


func _rest(time: float, cooldown: float) -> void:
	_bstate = "rest"
	_btimer = time * (0.7 if _raging else 1.0)
	_attack_cd = _btimer + cooldown * (0.55 if _raging else 1.0)
	_anim_lock = 0.0


func _cut() -> void:
	if _did_hit or not is_instance_valid(_player):
		return
	var to_p: Vector2 = _player.global_position - global_position
	if to_p.length() < SLASH_REACH and (to_p.length() < 40.0 or absf(rad_to_deg(_dash_dir.angle_to(to_p))) < 72.0):
		_player.take_damage(damage, global_position)
		_did_hit = true


func _start_sheathe(time: float) -> void:
	_bstate = "sheathe"
	_btimer = time
	_did_hit = false
	_play_locked("sheathe", time)
	Audio.play_sfx("hit", 1.6)
	_line = AimLine.new()
	add_child(_line)
	if is_instance_valid(_player):
		var to: Vector2 = _player.global_position - global_position
		_aim(to.normalized(), to.length())


func _aim(dir: Vector2, dist: float) -> void:
	_dash_target = dir * clampf(dist + 150.0, 260.0, 640.0)
	_face_towards(dir)
	if is_instance_valid(_line):
		_line.rotation = dir.angle()
		_line.length = _dash_target.length()


func _drop_line() -> void:
	if is_instance_valid(_line):
		_line.queue_free()


func _banners() -> Array:
	return get_tree().get_nodes_in_group("war_banners").filter(func(b) -> bool: return b.planted)


# Uno cae donde esta el jugador y el resto a su alrededor, sin juntarse.
func _call_banners() -> void:
	if not is_instance_valid(_player):
		return
	Audio.play_sfx("boss", 1.1)
	var spots: Array[Vector2] = []
	for banner in get_tree().get_nodes_in_group("war_banners"):
		spots.append(banner.global_position)
	var wanted := mini(MAX_BANNERS - spots.size(), 5 if _raging else 4)
	var turn := randf() * TAU
	for i in wanted:
		var pos: Vector2 = _player.global_position
		if i > 0:
			pos += Vector2.from_angle(turn + TAU * i / maxf(1.0, wanted - 1)) * Vector2(190, 150)
		pos = _safe_pos(pos)
		if spots.any(func(s: Vector2) -> bool: return s.distance_to(pos) < 80.0):
			continue
		spots.append(pos)
		var banner := WarBanner.new()
		banner.damage = damage - 3
		banner.delay = 0.85 + 0.1 * i
		banner.position = pos
		get_parent().add_child(banner)


func _update_anim() -> void:
	if _anim_lock <= 0.0:
		_play_anim("walk" if velocity.length() > 24.0 else "idle")
