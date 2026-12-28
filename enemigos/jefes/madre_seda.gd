extends "res://enemigos/jefes/zone_boss.gd"

# La Madre de Seda, jefa del Bosque de Seda. De cerca clava las patas dos veces;
# de lejos alterna el salto (una diana avisa donde cae), los ovillos que dejan
# telas en el suelo y los hilos que cruzan la sala y se tensan.
# Por debajo de media vida llama a sus crias, encadena saltos y tensa mas hilos.

const Web := preload("res://mundo/objetos/web.gd")
const SilkThread := preload("res://enemigos/jefes/silk_thread.gd")
const STATS := {
	"name": "LA MADRE DE SEDA", "hp": 620, "speed": 118.0, "damage": 17, "reward": 60, "hit": 46.0, "hurt": 42.0,
	"shape": Vector2(84, 40), "at": Vector2(0, -96), "top": -150.0,
}
const FAR := ["leap", "webs", "threads"]
const STAB_RANGE := 170.0
const POUNCE_TIME := 0.7
const POUNCE_RADIUS := 92.0
const MAX_WEBS := 6

var _leaps := 0
var _stabs := 0
var _brood := false  # las crias salen una sola vez


func setup(_kind: String, _floor_num: int, _boss_variant := "", _tier := 0) -> void:
	_setup_boss("madre_seda", STATS)


func _begin_rage() -> void:
	if _bstate != "air":
		_go("brood", "raise", 0.9)


func _boss_update(_delta: float, dir: Vector2, dist: float) -> Vector2:
	match _bstate:
		"chase":
			return _choose(dir, dist)
		"windup":
			if _btimer > 0.14:
				_dash_dir = dir
				_face_towards(dir)
			if _btimer <= 0.0:
				_go("stab", "stab", 0.3)
				_swing_fx("thrust", _dash_dir, 1.5, _dash_dir * 30.0 + Vector2(0, 6))
				Audio.play_sfx("attack", 0.6)
		"stab":
			if not _did_hit:
				_did_hit = _cut(178.0, 38.0, damage)
			if _btimer <= 0.0:
				_stabs -= 1
				if _stabs > 0:
					_go("windup", "windup", 0.3)
				else:
					_rest(0.6, 0.7)
				return Vector2.ZERO
			return _dash_dir * (330.0 if _btimer > 0.14 else 0.0)
		"crouch":
			_face_towards(dir)
			if _btimer <= 0.0:
				_take_off()
		"air":
			var k := 1.0 - _btimer / POUNCE_TIME
			sprite.position.y = _at.y - 190.0 * sin(PI * k)
			if _btimer <= 0.0:
				_land()
				return Vector2.ZERO
			return (_dash_target - global_position) / maxf(_btimer, 0.02)
		"webs":
			if _moment(0.3):
				_throw_webs(dir)
			if _btimer <= 0.0:
				_rest(0.25, 0.8)
		"threads":
			if _moment(0.35):
				_stretch_threads()
			if _btimer <= 0.0:
				_rest(0.5, 0.9)
		"brood":
			if _moment(0.35):
				_call_brood()
			if _btimer <= 0.0:
				_rest(0.3, 0.6)
		"rest":
			if _btimer <= 0.0:
				if _raging and not _brood:
					_go("brood", "raise", 0.9)
				else:
					_bstate = "chase"
	return Vector2.ZERO


func _choose(dir: Vector2, dist: float) -> Vector2:
	_face_towards(dir)
	if not _can_attack():
		return dir * speed * (0.9 if _raging else 0.65) if dist > 130.0 else Vector2.ZERO
	_dash_dir = dir
	if dist < STAB_RANGE:
		_stabs = 3 if _raging else 2
		_go("windup", "windup", 0.46)
		return Vector2.ZERO
	var attack: String = FAR[_far_idx % FAR.size()]
	_far_idx += 1
	match attack:
		"leap":
			_leaps = 2 if _raging else 1
			_go("crouch", "crouch", 0.5)
		"webs":
			_go("webs", "throw", 0.55)
		"threads":
			_go("threads", "raise", 0.85)
			Audio.play_sfx("boss", 1.5)
	return Vector2.ZERO


func _take_off() -> void:
	_go("air", "leap", POUNCE_TIME)
	_boss_invuln = true
	collision_mask = 0
	_dash_target = _safe_pos(_player.global_position)
	_ground(_dash_target, "", POUNCE_RADIUS, POUNCE_TIME, damage + 3, "leap")
	Audio.play_sfx("jump", 0.7)


func _land() -> void:
	sprite.position.y = _at.y
	global_position = _dash_target
	_boss_invuln = false
	collision_mask = 4
	Audio.play_sfx("boss", 0.9)
	Fx.spawn(get_parent(), "poof", global_position + Vector2(0, 20), 0.0, 2.0, 2)
	var turn := randf() * TAU
	for i in 8:
		_shoot(Vector2.from_angle(turn + TAU * i / 8.0), 0.0, damage - 5, "silk", 230.0, 1.5)
	_leaps -= 1
	if _leaps > 0:
		_go("crouch", "crouch", 0.32)
	else:
		_rest(0.8, 0.8)


# Tres ovillos en abanico y telas que caen alrededor del jugador.
func _throw_webs(dir: Vector2) -> void:
	Audio.play_sfx("attack", 0.9)
	for angle in ([-32.0, -16.0, 0.0, 16.0, 32.0] if _raging else [-18.0, 0.0, 18.0]):
		_shoot(dir, angle, damage - 4, "silk", 300.0, 1.7)
	var webs := get_tree().get_nodes_in_group("webs")
	for i in mini(3, MAX_WEBS - webs.size()):
		var web := Web.new()
		web.position = _safe_pos(_player.global_position + Vector2.from_angle(randf() * TAU) * Vector2(130, 90) * float(i))
		get_parent().add_child(web)
		web.add_to_group("hazards")  # se van al acabar la pelea o cambiar de sala


# Uno pasa por el jugador y los demas dejan huecos por los que escapar.
func _stretch_threads() -> void:
	var count := 5 if _raging else 3
	var turn := randf() * PI
	for i in count:
		var thread := SilkThread.new()
		thread.damage = damage - 2
		thread.delay = SilkThread.WARN + 0.16 * i
		thread.rotation = turn + PI * i / count
		thread.position = _player.global_position + Vector2(0, 8)
		if i > 0:
			thread.position += Vector2.from_angle(randf() * TAU) * 110.0
		get_parent().add_child(thread)


func _call_brood() -> void:
	_brood = true
	Audio.play_sfx("boss", 1.3)
	for side in [-1.0, 1.0]:
		var spider = load("res://enemigos/zone_enemy.tscn").instantiate()
		get_parent().add_child(spider)
		spider.global_position = _safe_pos(global_position + Vector2(150.0 * side, 60))
		spider.obstacles = obstacles
		spider.setup("arana", 1)
		spider.reward = 0
		spider.awake = true
		spider.add_to_group("brood")
		Fx.spawn(get_parent(), "poof", spider.global_position + Vector2(0, 16), 0.0, 1.0, 2)


# Sin su madre, las crias se deshacen con ella.
func _die() -> void:
	for spider in get_tree().get_nodes_in_group("brood"):
		if spider.alive:
			spider.take_damage(9999, Vector2.ZERO)
	super()
