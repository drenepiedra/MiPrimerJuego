extends "res://enemigos/enemy.gd"

# Lo que comparten los jefes de las zonas nuevas (madre_seda.gd, maestro_yunque.gd
# y dama_nieve.gd): ficha, dibujo, descanso entre ataques y furia a media vida.
# Cada uno rellena STATS y escribe _boss_update y _begin_rage.
# Hojas creadas con tools/pixel/<jefe>.js y tools/build_zone_frames.gd.

signal enraged

var _raging := false
var _at := Vector2.ZERO  # donde va el dibujo para que pise a la altura de los pies


func _setup_boss(id: String, stats: Dictionary) -> void:
	kind = "boss"
	is_boss = true
	has_own_script = true
	boss_kind = id
	display_name = stats["name"]
	_at = stats["at"]
	sprite.sprite_frames = load("res://assets/generated/%s_frames.tres" % id)
	sprite.position = _at
	_art_faces_left = false
	_set_shape(stats["shape"], FEET_Y)
	max_health = stats["hp"]
	speed = stats["speed"]
	damage = stats["damage"]
	reward = stats["reward"]
	hit_radius = stats["hit"]
	hurt_radius = stats["hurt"]
	_damage_y = stats["top"]
	_attack_cd = 1.2
	health = max_health
	_update_hp_bar()
	_face_towards(Vector2.LEFT)
	_play_anim("idle")


func _face_towards(vec: Vector2) -> void:
	super(vec)
	sprite.position.x = -_at.x if sprite.flip_h else _at.x


func _play_hit() -> void:
	if _bstate == "chase":
		_play_locked("hit", 0.16)


func take_damage(amount: int, dir: Vector2, crit := false) -> void:
	super(amount, dir, crit)
	if alive and not _raging and health * 2 <= max_health:
		_raging = true
		_begin_rage()
		enraged.emit()


func _begin_rage() -> void:
	pass


func _die() -> void:
	sprite.position.y = _at.y
	super()


func _go(state: String, anim: String, time: float) -> void:
	_bstate = state
	_btimer = time
	_did_hit = false
	_play_locked(anim, time)


func _rest(time: float, cooldown: float) -> void:
	_bstate = "rest"
	_btimer = time * (0.7 if _raging else 1.0)
	_attack_cd = _btimer + cooldown * (0.55 if _raging else 1.0)
	_anim_lock = 0.0


# Verdadero una sola vez, cuando al gesto le quedan "left" segundos.
func _moment(left: float) -> bool:
	if _did_hit or _btimer > left:
		return false
	_did_hit = true
	return true


func _can_attack() -> bool:
	return _attack_cd <= 0.0 and is_instance_valid(_player) and not _player.dead


# Golpe en cono delante del jefe.
func _cut(reach: float, half_angle: float, dmg: int) -> bool:
	if not is_instance_valid(_player):
		return false
	var to_p: Vector2 = _player.global_position - global_position
	if to_p.length() < reach and (to_p.length() < 44.0 or absf(rad_to_deg(_dash_dir.angle_to(to_p))) < half_angle):
		_player.take_damage(dmg, global_position)
		return true
	return false


# Peligro en el suelo, exactamente donde se dice.
func _ground(pos: Vector2, variant: String, radius: float, delay: float, dmg: int, mode := "eruption") -> Node2D:
	var tint := FIRE_COL if variant == "fire" or variant == "rock" else Color(0.5, 0.82, 1.0)
	return _spawn_hazard(pos, mode, radius, delay, 0.0, 0.0, dmg, tint, variant, 0.0, 0.0, 0.0, 1.0, false)


func _update_anim() -> void:
	if _anim_lock <= 0.0:
		_play_anim("walk" if velocity.length() > 24.0 and sprite.sprite_frames.has_animation("walk") else "idle")
