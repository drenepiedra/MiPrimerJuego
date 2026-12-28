extends "res://enemigos/enemy.gd"

# Tropa de las zonas nuevas. Esperan quietos hasta que el jugador se acerca o los
# golpea, y todos avisan antes de atacar:
#  Bosque de Seda:   arana (salta encima) y marioneta (gira con dos cuchillas)
#  Las Forjas:       ascua (corre y revienta) y herrero (mazazo que quema el suelo)
#  Cumbres Blancas:  yuki (carambanos desde lejos) y guardia (dos tajos seguidos)
# Hojas creadas con tools/pixel/<nombre>.js y tools/build_zone_frames.gd.

const ZONE_FRAMES := {
	"arana": preload("res://assets/generated/arana_frames.tres"),
	"marioneta": preload("res://assets/generated/marioneta_frames.tres"),
	"ascua": preload("res://assets/generated/ascua_frames.tres"),
	"herrero": preload("res://assets/generated/herrero_frames.tres"),
	"yuki": preload("res://assets/generated/yuki_frames.tres"),
	"guardia": preload("res://assets/generated/guardia_frames.tres"),
}
# "at": donde va el dibujo para que los pies queden a la altura de los del jugador.
const STATS := {
	"arana": {"hp": 46, "speed": 150.0, "damage": 11, "reward": 1, "hit": 19.0, "hurt": 17.0, "shape": Vector2(36, 22), "at": Vector2(0, 0)},
	"marioneta": {"hp": 92, "speed": 92.0, "damage": 14, "reward": 3, "hit": 20.0, "hurt": 17.0, "shape": Vector2(30, 28), "at": Vector2(0, -27)},
	"ascua": {"hp": 38, "speed": 132.0, "damage": 17, "reward": 1, "hit": 17.0, "hurt": 15.0, "shape": Vector2(26, 24), "at": Vector2(0, -11)},
	"herrero": {"hp": 210, "speed": 64.0, "damage": 20, "reward": 6, "hit": 26.0, "hurt": 24.0, "shape": Vector2(44, 32), "at": Vector2(6, -49), "bar": -84.0},
	"yuki": {"hp": 58, "speed": 82.0, "damage": 11, "reward": 2, "hit": 20.0, "hurt": 17.0, "shape": Vector2(28, 28), "at": Vector2(0, -12)},
	"guardia": {"hp": 140, "speed": 88.0, "damage": 16, "reward": 4, "hit": 22.0, "hurt": 19.0, "shape": Vector2(34, 30), "at": Vector2(0, -41), "bar": -74.0},
}
const WAKE_RANGE := 460.0
const LEAP_RANGE := 190.0
const HOP_TIME := 0.36
const SPIN_RATE := 300.0
const BLAST := 78.0
const SMASH_AT := 70.0
const CUT_REACH := 98.0

var awake := false

var _at := Vector2.ZERO
var _chain := 0  # golpes que quedan de la serie
var _ring_next := false


func setup(p_kind: String, _floor_num: int, _boss_variant := "", _tier := 0) -> void:
	kind = p_kind
	has_own_script = true
	var stats: Dictionary = STATS[kind]
	_at = stats["at"]
	sprite.sprite_frames = ZONE_FRAMES[kind]
	sprite.position = _at
	max_health = stats["hp"]
	speed = stats["speed"]
	damage = stats["damage"]
	reward = stats["reward"]
	hit_radius = stats["hit"]
	hurt_radius = stats["hurt"]
	flying = kind == "yuki"
	_art_faces_left = false
	_strafe = 1.0 if randf() > 0.5 else -1.0
	_attack_cd = randf_range(0.4, 1.0)
	_set_shape(stats["shape"], hit_radius if flying else FEET_Y)
	if flying:
		collision_mask = 0  # pasa por encima de grietas y rocas
	if stats.has("bar"):
		_damage_y = stats["bar"]
		hp_bg.position = Vector2(-20, stats["bar"])
	health = max_health
	_update_hp_bar()
	_face_towards(Vector2(_strafe, 0))
	_play_anim("fly" if flying else "idle")


func _face_towards(vec: Vector2) -> void:
	super(vec)
	sprite.position.x = -_at.x if sprite.flip_h else _at.x


func take_damage(amount: int, dir: Vector2, crit := false) -> void:
	awake = true
	super(amount, dir, crit)


# Los gestos de ataque avisan al jugador: el golpe no los corta.
func _play_hit() -> void:
	if _bstate == "chase":
		_play_locked("hit", 0.18)


func _die() -> void:
	sprite.position = Vector2(sprite.position.x, _at.y)
	super()


func _normal_update(dir: Vector2, dist: float) -> Vector2:
	if not awake:
		awake = dist < WAKE_RANGE and dist > 0.0
		return Vector2.ZERO
	match kind:
		"arana":
			return _spider_update(dir, dist)
		"marioneta":
			return _puppet_update(dir, dist)
		"ascua":
			return _ember_update(dir, dist)
		"herrero":
			return _smith_update(dir, dist)
		"yuki":
			return _snow_update(dir, dist)
	return _guard_update(dir, dist)


func _start(state: String, anim: String, time: float) -> void:
	_bstate = state
	_btimer = time
	_did_hit = false
	_play_locked(anim, time)


func _recover(time: float, cooldown: float) -> void:
	_bstate = "recover"
	_btimer = time
	_attack_cd = time + cooldown + randf_range(0.0, 0.5)
	_anim_lock = 0.0
	_strafe = -_strafe


func _wait_recover() -> Vector2:
	if _btimer <= 0.0:
		_bstate = "chase"
	return Vector2.ZERO


# Araña: corretea en zigzag, se agacha y salta a donde estaba el jugador.
func _spider_update(dir: Vector2, dist: float) -> Vector2:
	match _bstate:
		"chase":
			_face_towards(dir)
			if _attack_cd <= 0.0 and dist < LEAP_RANGE:
				_start("windup", "windup", 0.42)
				return Vector2.ZERO
			if dist < 100.0:
				return (dir.orthogonal() * _strafe - dir * 0.6).normalized() * speed * 0.8
			return (dir + dir.orthogonal() * sin(_time * 5.0) * 0.6 * _strafe).normalized() * speed
		"windup":
			if _btimer > 0.12:
				_dash_target = dir * minf(dist + 14.0, LEAP_RANGE + 40.0)
				_face_towards(dir)
			if _btimer <= 0.0:
				_start("leap", "leap", HOP_TIME)
				Audio.play_sfx("jump", 1.5)
			return Vector2.ZERO
		"leap":
			var k := 1.0 - _btimer / HOP_TIME
			sprite.position.y = _at.y - 44.0 * sin(PI * k)
			if not _did_hit and k > 0.55 and dist < 38.0:
				_did_hit = true
				_player.take_damage(damage, global_position)
			if _btimer <= 0.0:
				sprite.position.y = _at.y
				_recover(0.45, 1.0)
				return Vector2.ZERO
			return _dash_target / HOP_TIME
	return _wait_recover()


# Marioneta: camina a tirones, abre los brazos y gira hacia el jugador.
func _puppet_update(dir: Vector2, dist: float) -> Vector2:
	match _bstate:
		"chase":
			_face_towards(dir)
			if _attack_cd <= 0.0 and dist < 200.0:
				_start("windup", "windup", 0.55)
				return Vector2.ZERO
			# Los hilos tiran de ella: anda a golpes.
			return dir * speed * (1.7 if fmod(_time, 0.7) < 0.35 else 0.25)
		"windup":
			_dash_dir = dir
			_face_towards(dir)
			if _btimer <= 0.0:
				_start("spin", "spin", 0.95)
				_fx_timer = 0.0
				Audio.play_sfx("attack", 1.2)
			return Vector2.ZERO
		"spin":
			_dash_dir = _dash_dir.slerp(dir, 0.03) if dist > 1.0 else _dash_dir
			if _fx_timer <= 0.0:
				_fx_timer = 0.3
				Fx.spawn(self, "sweep", Vector2(0, 12), 0.0, 0.72)
			if not _did_hit and dist < 58.0:
				_did_hit = true
				_player.take_damage(damage, global_position)
			if _btimer <= 0.0:
				_recover(0.75, 1.2)
			return _dash_dir * SPIN_RATE
	return _wait_recover()


# Ascua: persigue, se hincha y revienta. Si cae antes, no estalla.
func _ember_update(dir: Vector2, dist: float) -> Vector2:
	_face_towards(dir)
	match _bstate:
		"chase":
			if dist < 74.0 and dist > 0.0:
				_start("windup", "windup", 0.8)
				Audio.play_sfx("hit", 1.9)
				return Vector2.ZERO
			return (dir + dir.orthogonal() * sin(_time * 6.0) * 0.4 * _strafe).normalized() * speed
		"windup":
			sprite.modulate = Color(1.9, 1.5, 1.2) if fmod(_btimer, 0.2) < 0.1 else Color.WHITE
			if _btimer <= 0.0:
				_spawn_hazard(global_position, "eruption", BLAST, 0.02, 0.0, 0.0, damage, FIRE_COL, "fire", 0.0, 0.0, 0.0, 1.0, false)
				Audio.play_sfx("boss", 1.7)
				health = 0
				_die()
				return Vector2.ZERO
			return dir * speed * 0.45
	return Vector2.ZERO


# Herrero: lento y duro. Levanta el mazo y deja el suelo ardiendo delante de el.
func _smith_update(dir: Vector2, dist: float) -> Vector2:
	match _bstate:
		"chase":
			_face_towards(dir)
			if _attack_cd <= 0.0 and dist < SMASH_AT + 50.0:
				_start("windup", "windup", 0.8)
				_dash_dir = dir
				return Vector2.ZERO
			return dir * speed if dist > 60.0 else Vector2.ZERO
		"windup":
			if _btimer > 0.3:
				_dash_dir = dir
				_face_towards(dir)
			if _btimer <= 0.0:
				_start("smash", "smash", 0.32)
				Audio.play_sfx("boss", 1.3)
				var spot := global_position + _dash_dir * SMASH_AT
				_spawn_hazard(spot, "eruption", 66.0, 0.05, 0.0, 0.0, damage, FIRE_COL, "fire", 0.0, 0.0, 0.0, 1.0, false)
				for turn in [-0.6, 0.6]:
					_spawn_hazard(spot + _dash_dir.rotated(turn) * 84.0, "eruption", 38.0, 0.4, 0.0, 0.0, damage - 8, FIRE_COL, "fire", 0.0, 0.0, 0.0, 1.0, false)
			return Vector2.ZERO
		"smash":
			if _btimer <= 0.0:
				_recover(0.8, 1.0)
			return Vector2.ZERO
	return _wait_recover()


# Yuki: flota lejos y alterna un abanico de carambanos con un corro de seis.
func _snow_update(dir: Vector2, dist: float) -> Vector2:
	_face_towards(dir)
	match _bstate:
		"chase":
			if _attack_cd <= 0.0 and dist < 430.0:
				_start("windup", "windup", 0.65)
				return Vector2.ZERO
			if dist < 180.0:
				return -dir * speed
			if dist > 320.0:
				return dir * speed
			return dir.orthogonal() * speed * 0.8 * _strafe
		"windup":
			if _btimer <= 0.0:
				_ring_next = not _ring_next
				if _ring_next:
					for spread in [-15.0, 0.0, 15.0]:
						_shoot(dir, spread, damage, "ice", 270.0, 1.4)
				else:
					for i in 6:
						_shoot(dir, i * 60.0, damage, "ice", 190.0, 1.4)
				Audio.play_sfx("attack", 1.6)
				_recover(0.3, 1.7)
				_play_locked("cast", 0.3)
			return Vector2.ZERO
	return _wait_recover()


# Guardia helado: tajo con paso adelante y, enseguida, otro. Luego respira.
func _guard_update(dir: Vector2, dist: float) -> Vector2:
	match _bstate:
		"chase":
			_face_towards(dir)
			if _attack_cd <= 0.0 and dist < CUT_REACH + 40.0:
				_chain = 2
				_dash_dir = dir
				_start("windup", "windup", 0.5)
				return Vector2.ZERO
			if dist > CUT_REACH * 0.8:
				return dir * speed
			return dir.orthogonal() * speed * 0.4 * _strafe
		"windup":
			if _btimer > 0.16:
				_dash_dir = dir
				_face_towards(dir)
			if _btimer <= 0.0:
				_start("slash", "slash", 0.28)
				_swing_fx("dagger", _dash_dir, 1.9, _dash_dir * 26.0 + Vector2(0, -8))
				Audio.play_sfx("attack", 0.8)
			return Vector2.ZERO
		"slash":
			if not _did_hit and is_instance_valid(_player):
				var to_p: Vector2 = _player.global_position - global_position
				if to_p.length() < CUT_REACH and absf(rad_to_deg(_dash_dir.angle_to(to_p))) < 62.0:
					_did_hit = true
					_player.take_damage(damage, global_position)
			if _btimer <= 0.0:
				_chain -= 1
				if _chain > 0:
					_dash_dir = dir
					_start("windup", "windup", 0.26)
				else:
					_recover(0.6, 1.1)
				return Vector2.ZERO
			return _dash_dir * (290.0 if _btimer > 0.14 else 0.0)
	return _wait_recover()


func _update_anim() -> void:
	if _anim_lock > 0.0:
		return
	if flying:
		_play_anim("fly")
	else:
		_play_anim("walk" if velocity.length() > 14.0 else "idle")
