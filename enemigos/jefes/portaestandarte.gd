extends "res://enemigos/enemy.gd"

# El Portaestandarte, jefe del Campo de las Banderas Rotas. Un oni con espadon:
# - De cerca, tres tajos: dos avanzando y un giro completo.
# - A media distancia entra de un salto con el primer tajo.
# - De lejos alterna el desenvaine (deja un corte en el aire que taja despues),
#   los estandartes que caen y estallan, y las ondas de corte.
# - Duelo: apunta con la espada y espera. Si lo golpeas, rechaza y contraataca;
#   si aguantas sin pegarle, se queda vendido.
# Por debajo de media vida desenvaina tres veces, abre las ondas y cruza la
# arena de cortes. Hoja creada con tools/pixel/oni.js.

signal enraged

const AimLine := preload("res://efectos/aim_line.gd")
const WarBanner := preload("res://enemigos/jefes/war_banner.gd")
const SwordScar := preload("res://enemigos/jefes/sword_scar.gd")
const BEARER_FRAMES := preload("res://assets/generated/portaestandarte_frames.tres")
const SPRITE_AT := Vector2(10, -70)  # deja los pies a la altura de los del jugador
const EMBER := preload("res://efectos/ember.tres")
const FAR_ATTACKS := ["sheathe", "raise", "windup_wave"]
const RAGE_ATTACKS := ["sheathe", "cross", "raise", "windup_wave"]
const SLASH_RANGE := 150.0
const SLASH_REACH := 142.0
const LUNGE_RANGE := 310.0  # hasta aqui entra saltando con el primer tajo
const SPIN_REACH := 134.0
const DUEL_TIME := 1.15
const DUEL_WAIT := 7.0
const DUEL_COL := Color(1.9, 1.35, 1.0)
const DASH_RATE := 1350.0
const DASH_WIDTH := 46.0
const MAX_BANNERS := 6

var _line: Node2D
var _dashes_left := 0
var _raging := false
var _duel_cd := 5.0
var _lunging := false
var _duel_glow: Node2D
var _dash_from := Vector2.ZERO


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


func take_damage(amount: int, dir: Vector2, crit := false) -> void:
	if alive and _bstate == "duel" and _frozen <= 0.0:
		_counter()
		return
	super(amount, dir, crit)
	if alive and not _raging and health * 2 <= max_health:
		_raging = true
		_drop_line()
		_enter("raise")
		enraged.emit()


# En duelo tambien rechaza los shuriken, y va a por quien los lanza.
func try_block_shot() -> bool:
	if not alive or _bstate != "duel" or _frozen > 0.0:
		return false
	_counter()
	return true


func _counter() -> void:
	Fx.spawn(self, "hit", Vector2(24.0 * _facing, -20), 0.0, 1.8)
	Audio.play_sfx("hit", 1.9)
	sprite.modulate = _base_tint
	if is_instance_valid(_duel_glow):
		_duel_glow.queue_free()
	_dashes_left = 1
	_start_sheathe(0.34)


func _die() -> void:
	_drop_line()
	super()


func _boss_update(delta: float, dir: Vector2, dist: float) -> Vector2:
	_duel_cd = maxf(0.0, _duel_cd - delta)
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
					_enter("windup_spin")
			if _btimer <= 0.12:
				return Vector2.ZERO
			return _dash_dir * (980.0 if _lunging and _bstate == "slash" else 300.0)
		"windup_spin":
			if _btimer <= 0.0:
				_enter("spin")
			return dir * speed * 0.9 if dist > 60.0 else Vector2.ZERO
		"spin":
			if not _did_hit and is_instance_valid(_player) and dist < SPIN_REACH:
				_player.take_damage(damage + 2, global_position)
				_did_hit = true
			if _btimer <= 0.0:
				_rest(0.5, 0.45)
		"duel":
			_face_towards(dir)
			sprite.modulate = _base_tint.lerp(DUEL_COL, 0.5 + 0.5 * sin(_time * 12.0))
			if _btimer <= 0.0:
				sprite.modulate = _base_tint
				_rest(1.1, 0.3)
		"cross":
			if not _did_hit and _btimer <= 0.55:
				_did_hit = true
				_cross_cuts()
			if _btimer <= 0.0:
				_rest(0.5, 0.6)
		"sheathe":
			# Apunta al jugador hasta justo antes de salir.
			if _btimer > 0.2:
				_aim(dir, dist)
			if _btimer <= 0.0:
				_drop_line()
				_dash_from = global_position
				_enter("dash")
				_btimer = _dash_target.length() / DASH_RATE
				_dash_dir = _dash_target.normalized()
		"dash":
			if not _did_hit and is_instance_valid(_player) and dist < DASH_WIDTH + 14.0:
				_player.take_damage(damage + 3, global_position)
				_did_hit = true
			if _btimer <= 0.0:
				_leave_scar(_dash_from, _dash_dir, _dash_from.distance_to(global_position), 0.55)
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
		return dir * speed * (1.25 if _raging else 0.95) if dist > SLASH_RANGE * 0.7 else Vector2.ZERO
	_dash_dir = dir
	if _duel_cd <= 0.0 and dist < 420.0:
		_duel_cd = DUEL_WAIT
		_enter("duel")
		return Vector2.ZERO
	# De un lado a otro: a media distancia salta uno de cada dos ataques.
	_lunging = dist >= SLASH_RANGE and dist < LUNGE_RANGE and not _lunging
	if dist < SLASH_RANGE or _lunging:
		_enter("windup")
		return Vector2.ZERO
	if _banners().size() >= 3 and _extra_cd <= 0.0:
		_extra_cd = 4.0
		_enter("command")
		return Vector2.ZERO
	var attacks: Array = RAGE_ATTACKS if _raging else FAR_ATTACKS
	var attack: String = attacks[_far_idx % attacks.size()]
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
		"windup_spin":
			_btimer = 0.34
			_play_locked("windup", _btimer)
			var hint := Fx.spawn(self, "sweep", Vector2(0, 14), 0.0, 0.5)
			hint.material = EMBER
			hint.modulate.a = 0.5
		"spin":
			_btimer = 0.3
			_play_locked("spin", _btimer)
			var fx := Fx.spawn(self, "sweep", Vector2(0, 14), 0.0, SPIN_REACH / 84.0)
			fx.material = EMBER
			Audio.play_sfx("attack", 0.62)
		"duel":
			_btimer = DUEL_TIME
			_play_locked("duel", _btimer)
			_duel_glow = Fx.spawn(self, "charge", Vector2(0, FEET_Y), 0.0, 1.7, -1)
			_duel_glow.life = DUEL_TIME
			_duel_glow.material = EMBER
			Audio.play_sfx("hit", 1.6)
		"cross":
			_btimer = 0.95
			_play_locked("sheathe", _btimer)
			Audio.play_sfx("boss", 1.4)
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


func _leave_scar(from: Vector2, dir: Vector2, length: float, delay: float) -> void:
	var scar := SwordScar.new()
	scar.damage = damage - 4
	scar.delay = delay
	scar.length = length
	scar.position = from
	scar.rotation = dir.angle()
	get_parent().add_child(scar)


# Cuatro cortes que pasan cerca del jugador y tajan uno tras otro.
func _cross_cuts() -> void:
	if not is_instance_valid(_player):
		return
	var turn := randf() * PI
	for i in 4:
		var dir := Vector2.from_angle(turn + PI * i / 4.0)
		var middle: Vector2 = _player.global_position + dir.orthogonal() * randf_range(-45.0, 45.0)
		_leave_scar(middle - dir * 330.0, dir, 660.0, 0.8 + 0.2 * i)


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
	_line.material = EMBER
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
