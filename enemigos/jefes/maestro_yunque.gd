extends "res://enemigos/jefes/zone_boss.gd"

# El Maestro del Yunque, jefe de Las Forjas. Lento y enorme: de cerca alterna el
# barrido con el mazazo, que abre una fila de fuego hacia el jugador; de lejos
# hace llover hierro al rojo o escupe bolas de fuego por la barriga.
# Por debajo de media vida el mazazo abre tres filas y el rugido hace las dos cosas.

const STATS := {
	"name": "EL MAESTRO DEL YUNQUE", "hp": 760, "speed": 78.0, "damage": 21, "reward": 75, "hit": 44.0, "hurt": 40.0,
	"shape": Vector2(74, 40), "at": Vector2(16, -103), "top": -166.0,
}
const FAR := ["spit", "rain", "smash"]
const NEAR_RANGE := 165.0
const SWING_REACH := 176.0
const SMASH_AT := 104.0
const HOT := Color(3.0, 0.85, 0.3)  # el barrido, del color del mazo

var _swing_next := true
var _rain_left := 0


func setup(_kind: String, _floor_num: int, _boss_variant := "", _tier := 0) -> void:
	_setup_boss("maestro_yunque", STATS)


func _begin_rage() -> void:
	_go("rain", "roar", 1.0)
	_rain_left = 9


func _boss_update(_delta: float, dir: Vector2, dist: float) -> Vector2:
	match _bstate:
		"chase":
			return _choose(dir, dist)
		"windup":
			if _btimer > 0.24:
				_dash_dir = dir
				_face_towards(dir)
			if _btimer <= 0.0:
				_go("smash", "smash", 0.36)
				_strike_ground()
		"smash":
			if _btimer <= 0.0:
				_rest(0.75, 0.8)
		"pull":
			if _btimer > 0.16:
				_dash_dir = dir
				_face_towards(dir)
			if _btimer <= 0.0:
				_go("swing", "swing", 0.32)
				Fx.spawn(self, "sweep", Vector2(0, 10), 0.0, SWING_REACH / 84.0).modulate = HOT
				Audio.play_sfx("attack", 0.5)
		"swing":
			if not _did_hit:
				_did_hit = _cut(SWING_REACH, 100.0, damage)
			if _btimer <= 0.0:
				if _raging and not _swing_next:
					_go("windup", "windup", 0.4)  # enlaza con el mazazo
				else:
					_rest(0.6, 0.7)
				return Vector2.ZERO
			return _dash_dir * (230.0 if _btimer > 0.16 else 0.0)
		"rain":
			_drop_iron()
			if _btimer <= 0.0 and _rain_left <= 0:
				if _raging:
					_spit(dir)
				_rest(0.4, 1.0)
		"spit":
			_face_towards(dir)
			if _moment(0.2):
				_spit(dir)
			if _btimer <= 0.0:
				_rest(0.4, 0.8)
		"rest":
			if _btimer <= 0.0:
				_bstate = "chase"
	return Vector2.ZERO


func _choose(dir: Vector2, dist: float) -> Vector2:
	_face_towards(dir)
	if not _can_attack():
		return dir * speed * (1.35 if _raging else 1.0) if dist > 110.0 else Vector2.ZERO
	_dash_dir = dir
	if dist < NEAR_RANGE:
		_swing_next = not _swing_next
		if _swing_next:
			_go("windup", "windup", 0.62)
		else:
			_go("pull", "pull", 0.5)
		return Vector2.ZERO
	var attack: String = FAR[_far_idx % FAR.size()]
	_far_idx += 1
	match attack:
		"smash":
			_go("windup", "windup", 0.72)
		"rain":
			_go("rain", "roar", 1.0)
			_rain_left = 7
			Audio.play_sfx("boss", 0.7)
		"spit":
			_go("spit", "roar", 0.8)
	return Vector2.ZERO


# El golpe quema donde cae y el suelo se abre en fila hacia el jugador.
func _strike_ground() -> void:
	Audio.play_sfx("boss", 0.8)
	var spot := global_position + _dash_dir * SMASH_AT
	_ground(spot, "fire", 88.0, 0.04, damage + 3)
	Fx.spawn(get_parent(), "nova", spot + Vector2(0, 12), 0.0, 1.5, 2)
	for turn in ([-0.5, 0.0, 0.5] if _raging else [0.0]):
		var way := _dash_dir.rotated(turn)
		for i in 5:
			var at := spot + way * (96.0 + 78.0 * i)
			if Arena.inner(70, 70, 70, 50).has_point(at) and not _in_crates(at, 0.0):
				_ground(at, "fire", 46.0, 0.34 + 0.13 * i, damage - 6)


# Hierro al rojo sobre el jugador y cerca de el.
func _drop_iron() -> void:
	if _rain_left <= 0 or _fx_timer > 0.0 or _btimer > 0.75 or not is_instance_valid(_player):
		return
	_fx_timer = 0.13
	_rain_left -= 1
	var at: Vector2 = _player.global_position
	if _rain_left % 3 != 0:
		at += Vector2.from_angle(randf() * TAU) * Vector2(210, 150) * randf_range(0.5, 1.0)
	_ground(_safe_pos(at), "rock", 46.0, 1.0, damage - 5, "strike").modulate = Color(1.7, 0.95, 0.7)


func _spit(dir: Vector2) -> void:
	Audio.play_sfx("attack", 0.5)
	for angle in ([-40.0, -20.0, 0.0, 20.0, 40.0] if _raging else [-20.0, 0.0, 20.0]):
		_shoot(dir, angle, damage - 7, "fire", 250.0, 1.6, 9.0)
