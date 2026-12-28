extends "res://enemigos/jefes/zone_boss.gd"

# La Dama de Nieve, jefa de Cumbres Blancas. Flota y no tiene prisa: de cerca
# aparta con la manga; de lejos levanta puas de hielo que persiguen al jugador,
# sopla una ventisca en cono, o se deshace en nieve y aparece a su espalda con un
# corro de carambanos. Por debajo de media vida desaparece dos veces seguidas.

const STATS := {
	"name": "LA DAMA DE NIEVE", "hp": 700, "speed": 92.0, "damage": 18, "reward": 90, "hit": 40.0, "hurt": 36.0,
	"shape": Vector2(48, 36), "at": Vector2(0, -98), "top": -156.0,
}
const FAR := ["spikes", "blow", "vanish"]
const SWEEP_RANGE := 130.0
const SWEEP_REACH := 160.0

var _waves := 0
var _vanishes := 0


func setup(_kind: String, _floor_num: int, _boss_variant := "", _tier := 0) -> void:
	_setup_boss("dama_nieve", STATS)
	flying = true
	collision_mask = 0  # flota por encima de todo


func _begin_rage() -> void:
	_boss_invuln = false
	sprite.visible = true
	_vanishes = 2
	_go("vanish", "vanish", 0.36)


func _boss_update(_delta: float, dir: Vector2, dist: float) -> Vector2:
	match _bstate:
		"chase":
			return _choose(dir, dist)
		"draw_back":
			_dash_dir = dir
			_face_towards(dir)
			if _btimer <= 0.0:
				_go("sweep", "sweep", 0.3)
				_fx_timer = 0.0
		"sweep":
			if not _did_hit:
				if _fx_timer <= 0.0:
					_fx_timer = 1.0
					_swing_fx("dagger", _dash_dir, 2.7, _dash_dir * 36.0 + Vector2(0, -10))
					Audio.play_sfx("attack", 1.1)
				_did_hit = _cut(SWEEP_REACH, 75.0, damage)
			if _btimer <= 0.0:
				# Deja una fila de hielo entre los dos y se aparta.
				for turn in [-0.55, 0.0, 0.55]:
					_ground(global_position + _dash_dir.rotated(turn) * 120.0, "ice", 42.0, 0.45, damage - 4)
				_rest(0.45, 0.8)
		"spikes":
			_face_towards(dir)
			if _waves > 0 and _fx_timer <= 0.0 and _btimer < 1.0:
				_fx_timer = 0.34
				_waves -= 1
				_raise_spikes()
			if _btimer <= 0.0 and _waves <= 0:
				_rest(0.4, 0.9)
		"inhale":
			_dash_dir = dir
			_face_towards(dir)
			if _btimer <= 0.0:
				_bstate = "blow"
				_btimer = 1.15 if _raging else 0.85
				_anim_lock = _btimer  # se queda en el ultimo dibujo, soplando
				Audio.play_sfx("boss", 1.6)
		"blow":
			# La ventisca gira despacio detras del jugador.
			_dash_dir = _dash_dir.slerp(dir, 0.022) if dist > 1.0 else _dash_dir
			_face_towards(_dash_dir)
			if _fx_timer <= 0.0:
				_fx_timer = 0.06
				_shoot(_dash_dir, randf_range(-21.0, 21.0), damage - 8, "ice", randf_range(330.0, 430.0), 1.2)
			if _btimer <= 0.0:
				_rest(0.55, 0.9)
		"vanish":
			_boss_invuln = true
			if _btimer <= 0.0:
				sprite.visible = false
				_bstate = "gone"
				_btimer = 0.5
				_pick_spot()
		"gone":
			if _btimer <= 0.0:
				global_position = _dash_target
				sprite.visible = true
				_face_towards(_player.global_position - global_position)
				_go("appear", "appear", 0.36)
		"appear":
			if _btimer <= 0.0:
				_boss_invuln = false
				_burst(12 if _raging else 8)
				_vanishes -= 1
				if _vanishes > 0:
					_go("vanish", "vanish", 0.36)
				else:
					_rest(0.7, 0.8)
		"rest":
			if _btimer <= 0.0:
				_bstate = "chase"
	return Vector2.ZERO


func _choose(dir: Vector2, dist: float) -> Vector2:
	_face_towards(dir)
	if not _can_attack():
		if dist < 190.0:
			return -dir * speed * 0.7
		return (dir + dir.orthogonal() * _strafe * 0.8).normalized() * speed if dist > 300.0 else dir.orthogonal() * speed * 0.7 * _strafe
	_dash_dir = dir
	_strafe = -_strafe
	if dist < SWEEP_RANGE:
		_go("draw_back", "raise", 0.38)
		return Vector2.ZERO
	var attack: String = FAR[_far_idx % FAR.size()]
	_far_idx += 1
	match attack:
		"spikes":
			_waves = 5 if _raging else 3
			_go("spikes", "raise", 1.4)
			Audio.play_sfx("boss", 1.4)
		"blow":
			_go("inhale", "blow", 0.55)
		"vanish":
			_vanishes = 2 if _raging else 1
			_go("vanish", "vanish", 0.36)
	return Vector2.ZERO


# Una pua bajo el jugador y dos a los lados de por donde va a huir.
func _raise_spikes() -> void:
	if not is_instance_valid(_player):
		return
	var at: Vector2 = _player.global_position
	var lead: Vector2 = _player.velocity * 0.45
	_ground(at + lead, "ice", 50.0, 0.7, damage - 3)
	var side := (lead.normalized() if lead.length() > 10.0 else Vector2.from_angle(randf() * TAU)).orthogonal()
	for k in [-1.0, 1.0]:
		_ground(at + lead + side * 104.0 * k, "ice", 38.0, 0.78, damage - 5)


# A la espalda del jugador, con sitio para verla venir.
func _pick_spot() -> void:
	var back: Vector2 = -_player._facing_vector()
	_dash_target = _safe_pos(_player.global_position + back.rotated(randf_range(-0.6, 0.6)) * 190.0)
	Fx.spawn(get_parent(), "ice_spike", _dash_target + Vector2(0, 18), 0.0, 1.0, 2)


func _burst(count: int) -> void:
	Audio.play_sfx("attack", 1.5)
	var turn := randf() * TAU
	for i in count:
		_shoot(Vector2.from_angle(turn + TAU * i / count), 0.0, damage - 6, "ice", 240.0, 1.4)
