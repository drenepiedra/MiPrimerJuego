extends "res://enemigos/enemy.gd"

# Tropa del Campo de las Banderas Rotas: ashigaru (lanza), arquero, cuervo,
# capitán, mastín (salta a morder) y ronin (samurái azul, dos tajos). Esperan quietos hasta que el jugador se acerca o los golpea.
# Hojas creadas con tools/make_field_enemies.gd y tools/pixel/ (mastin, arquero y ronin).

const AimLine := preload("res://efectos/aim_line.gd")
const FIELD_FRAMES := {
	"ashigaru": preload("res://assets/generated/ashigaru_frames.tres"),
	"arquero": preload("res://assets/generated/arquero_frames.tres"),
	"cuervo": preload("res://assets/generated/cuervo_frames.tres"),
	"capitan": preload("res://assets/generated/capitan_frames.tres"),
	"mastin": preload("res://assets/generated/mastin_frames.tres"),
	"ronin": preload("res://assets/generated/ronin_frames.tres"),
}
const STATS := {
	"ashigaru": {"hp": 74, "speed": 96.0, "damage": 13, "reward": 2, "hit": 17.0, "hurt": 15.0, "shape": Vector2(28, 28), "y": -26.0},
	"arquero": {"hp": 52, "speed": 84.0, "damage": 13, "reward": 2, "hit": 16.0, "hurt": 14.0, "shape": Vector2(26, 28), "y": -26.0},
	"cuervo": {"hp": 38, "speed": 158.0, "damage": 10, "reward": 1, "hit": 17.0, "hurt": 15.0, "shape": Vector2(28, 20), "y": 0.0},
	"capitan": {"hp": 300, "speed": 92.0, "damage": 18, "reward": 14, "hit": 28.0, "hurt": 26.0, "shape": Vector2(46, 34), "y": -39.0},
	"mastin": {"hp": 46, "speed": 172.0, "damage": 11, "reward": 1, "hit": 18.0, "hurt": 16.0, "shape": Vector2(36, 22), "y": 0.0},
	"ronin": {"hp": 88, "speed": 104.0, "damage": 14, "reward": 3, "hit": 18.0, "hurt": 16.0, "shape": Vector2(30, 28), "y": -26.0},
}
const WAKE_RANGE := 470.0
const THRUST_REACH := 104.0
const SWEEP_REACH := 128.0
const BITE_RANGE := 165.0
const KATANA_RANGE := 150.0
const KATANA_REACH := 82.0
const RONIN_PARRY := 3  # para uno de cada tantos shuriken

var awake := false
var _sweep_next := false
var _line: Node2D


func setup(p_kind: String, _floor_num: int, _boss_variant := "", _tier := 0) -> void:
	kind = p_kind
	var stats: Dictionary = STATS[kind]
	sprite.sprite_frames = FIELD_FRAMES[kind]
	sprite.position.y = stats["y"]
	max_health = stats["hp"]
	speed = stats["speed"]
	damage = stats["damage"]
	reward = stats["reward"]
	hit_radius = stats["hit"]
	hurt_radius = stats["hurt"]
	flying = kind == "cuervo"
	_art_faces_left = false
	_strafe = 1.0 if randf() > 0.5 else -1.0
	_attack_cd = randf_range(0.4, 1.0)
	_set_shape(stats["shape"], hit_radius if flying else FEET_Y)
	if flying:
		collision_mask = 0  # pasa por encima de barrancos y carros
	if kind == "capitan":
		_damage_y = -92.0
		hp_bg.position = Vector2(-20, -92)
	health = max_health
	_update_hp_bar()
	_play_anim("fly" if flying else "idle")


func take_damage(amount: int, dir: Vector2, crit := false) -> void:
	awake = true
	super(amount, dir, crit)


# Los gestos de ataque avisan al jugador: el golpe no los corta.
func _play_hit() -> void:
	if _bstate == "chase":
		_play_locked("hit", 0.18)


func _die() -> void:
	_drop_line()
	super()


func _normal_update(dir: Vector2, dist: float) -> Vector2:
	if not awake:
		awake = dist < WAKE_RANGE and dist > 0.0
		return Vector2.ZERO
	match kind:
		"arquero":
			return _archer_update(dir, dist)
		"cuervo":
			return _bat_update(dir, dist)
		"mastin":
			return _hound_update(dir, dist)
		"ronin":
			return _ronin_update(dir, dist)
	return _spear_update(dir, dist)


# Lancero y capitán: se acercan, apuntan un momento y dan la estocada en linea
# recta. El capitán la alterna con un barrido a todo su alrededor.
func _spear_update(dir: Vector2, dist: float) -> Vector2:
	var big := kind == "capitan"
	var reach := THRUST_REACH * (1.35 if big else 1.0)
	match _bstate:
		"chase":
			_face_towards(dir)
			if _attack_cd <= 0.0 and dist < reach + 20.0:
				_bstate = "windup"
				_btimer = 0.5 if big else 0.42
				_dash_dir = dir
				_did_hit = false
				_sweep_next = big and not _sweep_next
				_play_locked("windup", _btimer)
				return Vector2.ZERO
			if dist > reach * 0.7:
				return dir * speed
			if _attack_cd > 0.35 and dist < 70.0:
				return -dir * speed * 0.6
			return Vector2.ZERO
		"windup":
			if _btimer <= 0.0:
				_bstate = "sweep" if _sweep_next else "thrust"
				_btimer = 0.3
				_play_locked(_bstate, _btimer)
				if _bstate == "sweep":
					Fx.spawn(self, "sweep", Vector2(0, 14), 0.0, SWEEP_REACH / 84.0)
				else:
					_swing_fx("thrust", _dash_dir, 1.35 if big else 1.0, _dash_dir * 26.0 + Vector2(0, -6))
				Audio.play_sfx("attack", 0.72 if big else 0.86)
			return Vector2.ZERO
		"thrust", "sweep":
			if not _did_hit and is_instance_valid(_player):
				var to_p: Vector2 = _player.global_position - global_position
				var hits := to_p.length() < SWEEP_REACH
				if _bstate == "thrust":
					# Solo lo que tenga delante de la lanza.
					var along := to_p.dot(_dash_dir)
					hits = along > 0.0 and along < reach + 16.0 and absf(to_p.dot(_dash_dir.orthogonal())) < (34.0 if big else 26.0)
				if hits:
					_player.take_damage(damage, global_position)
					_did_hit = true
			var lunge := _dash_dir * (speed * 2.6 if _btimer > 0.14 and _bstate == "thrust" else 0.0)
			if _btimer <= 0.0:
				_bstate = "recover"
				_btimer = 0.45 if big else 0.32
				_attack_cd = 0.9 if big else 1.5 + randf_range(0.0, 0.4)
			return lunge
		"recover":
			if _btimer <= 0.0:
				_bstate = "chase"
	return Vector2.ZERO


# Mastín: corre en zigzag, se agacha un momento y salta a morder donde estaba el
# jugador. Tras el salto se queda vendido.
func _hound_update(dir: Vector2, dist: float) -> Vector2:
	match _bstate:
		"chase":
			_face_towards(dir)
			if _attack_cd <= 0.0 and dist < BITE_RANGE:
				_bstate = "windup"
				_btimer = 0.4
				_did_hit = false
				_play_locked("windup", _btimer)
				return Vector2.ZERO
			if dist < 110.0:
				return (dir.orthogonal() * _strafe - dir * 0.5).normalized() * speed * 0.8
			return (dir + dir.orthogonal() * sin(_time * 4.0) * 0.5 * _strafe).normalized() * speed
		"windup":
			if _btimer > 0.14:
				_dash_dir = dir
				_face_towards(dir)
			if _btimer <= 0.0:
				_bstate = "bite"
				_btimer = 0.32
				_play_locked("bite", _btimer)
				Audio.play_sfx("attack", 1.25)
			return Vector2.ZERO
		"bite":
			if not _did_hit and is_instance_valid(_player) and global_position.distance_to(_player.global_position) < 36.0:
				_player.take_damage(damage, global_position)
				_did_hit = true
			if _btimer <= 0.0:
				_bstate = "recover"
				_btimer = 0.5
				_attack_cd = 1.5 + randf_range(0.0, 0.5)
				_strafe = -_strafe
			return _dash_dir * speed * 3.0
		"recover":
			if _btimer <= 0.0:
				_bstate = "chase"
	return Vector2.ZERO


# Ronin: ronda con la katana en alto, entra de un paso largo con el primer tajo
# y sigue con otro de vuelta. Despues tarda en rehacer la guardia.
func _ronin_update(dir: Vector2, dist: float) -> Vector2:
	match _bstate:
		"chase":
			_face_towards(dir)
			if _attack_cd <= 0.0 and dist < KATANA_RANGE:
				_bstate = "windup"
				_btimer = 0.45
				_play_locked("windup", _btimer)
				return Vector2.ZERO
			if _attack_cd > 0.0 and dist < 190.0:
				return (dir.orthogonal() * _strafe - dir * (0.6 if dist < 120.0 else 0.0)).normalized() * speed * 0.7
			return dir * speed
		"windup":
			if _btimer > 0.12:
				_dash_dir = dir
				_face_towards(dir)
			if _btimer <= 0.0:
				_katana("slash", 0.24)
		"slash", "slash2":
			var to_p: Vector2 = _player.global_position - global_position if is_instance_valid(_player) else Vector2.INF
			if not _did_hit and to_p.length() < KATANA_REACH and (to_p.length() < 30.0 or absf(_dash_dir.angle_to(to_p)) < 1.2):
				_player.take_damage(damage, global_position)
				_did_hit = true
			if _btimer <= 0.0:
				if _bstate == "slash":
					_dash_dir = dir
					_face_towards(dir)
					_katana("slash2", 0.26)
				else:
					_bstate = "recover"
					_btimer = 0.6
					_attack_cd = 1.5 + randf_range(0.0, 0.5)
					_strafe = -_strafe
				return Vector2.ZERO
			if _btimer > 0.1 and dist > 44.0:
				return _dash_dir * (560.0 if _bstate == "slash" else 240.0)
		"recover":
			if _btimer <= 0.0:
				_bstate = "chase"
	return Vector2.ZERO


func _katana(state: String, time: float) -> void:
	_bstate = state
	_btimer = time
	_did_hit = false
	_play_locked(state, time)
	Audio.play_sfx("attack", 1.05 if state == "slash" else 1.2)


# En guardia desvia algun shuriken; atacando o vendido, ninguno.
func try_block_shot() -> bool:
	if kind != "ronin" or _bstate != "chase" or _frozen > 0.0:
		return false
	awake = true
	_shots_taken += 1
	if _shots_taken < RONIN_PARRY:
		return false
	_shots_taken = 0
	_play_locked("block", 0.25)
	return true


# Arquero: guarda la distancia y tensa el arco marcando la linea del disparo.
func _archer_update(dir: Vector2, dist: float) -> Vector2:
	match _bstate:
		"chase":
			_face_towards(dir)
			if _attack_cd <= 0.0 and dist < 540.0:
				_bstate = "windup"
				_btimer = 0.75
				_dash_dir = dir
				_play_locked("windup", _btimer)
				_line = AimLine.new()
				_line.thin = true
				_line.length = 520.0
				add_child(_line)
				_line.rotation = dir.angle()
				return Vector2.ZERO
			if dist < 210.0:
				return -dir * speed
			if dist > 420.0:
				return dir * speed
			return dir.orthogonal() * speed * 0.5 * _strafe
		"windup":
			# Sigue al jugador hasta el ultimo cuarto de segundo.
			if _btimer > 0.25:
				_dash_dir = dir
				_face_towards(dir)
				if is_instance_valid(_line):
					_line.rotation = dir.angle()
			if _btimer <= 0.0:
				_drop_line()
				_shoot(_dash_dir, 0.0, damage, "arrow", 560.0)
				Audio.play_sfx("attack", 1.5)
				_bstate = "recover"
				_btimer = 0.3
				_play_locked("loose", _btimer)
				_attack_cd = 1.7 + randf_range(0.0, 0.6)
				if randf() < 0.5:
					_strafe = -_strafe
		"recover":
			if _btimer <= 0.0:
				_bstate = "chase"
	return Vector2.ZERO


func _drop_line() -> void:
	if is_instance_valid(_line):
		_line.queue_free()


func _update_anim() -> void:
	if _anim_lock > 0.0:
		return
	if flying:
		_play_anim("fly")
	else:
		_play_anim("walk" if velocity.length() > 14.0 else "idle")
