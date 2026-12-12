extends CharacterBody2D

signal health_changed(current: int, maximum: int)
signal died
signal target_changed(enemy)

const SPEED := 300.0
const JUMP_VELOCITY := -640.0
const GRAVITY := 1600.0
const ATTACK_RANGE := 100.0
const ATTACK_DAMAGE := 30
const ATTACK_COOLDOWN := 0.34
const INVULN_TIME := 0.8
const MAX_HEALTH := 100
const FEET_OFFSET := 30.0

# Estas copias se modifican con las mejoras de la tienda.
var speed := SPEED
var jump_velocity := JUMP_VELOCITY
var attack_range := ATTACK_RANGE
var attack_damage := ATTACK_DAMAGE
var attack_cooldown := ATTACK_COOLDOWN
var upgrade_levels := {}

# Alto del frame y pixeles transparentes bajo los pies de cada animacion.
# Las hojas del heroe traen margen abajo; sin esto el personaje flota.
const ANIM_LAYOUT := {
	"idle": Vector2i(80, 16),
	"run": Vector2i(80, 13),
	"attack": Vector2i(80, 16),
	"jump_start": Vector2i(64, 0),
	"jump_air": Vector2i(64, 0),
	"jump_end": Vector2i(64, 0),
	"dead": Vector2i(64, 16),
}

var max_health := MAX_HEALTH
var health := MAX_HEALTH
var facing := 1
var target = null
var dead := false

var _attack_cd := 0.0
var _attack_timer := 0.0
var _land_lock := 0.0
var _jump_timer := 1.0
var _was_on_floor := true
var _invuln := 0.0
var _knockback := 0.0
var _current_anim := ""

@onready var sprite: AnimatedSprite2D = $Sprite
@onready var collision: CollisionShape2D = $CollisionShape2D


func _ready() -> void:
	add_to_group("player")
	health = max_health
	_play_anim("idle", true)
	health_changed.emit(health, max_health)


func apply_upgrades(levels: Dictionary) -> void:
	upgrade_levels = levels.duplicate()
	var vit := int(upgrade_levels.get("vitality", 0))
	var dmg := int(upgrade_levels.get("damage", 0))
	var spd := int(upgrade_levels.get("speed", 0))
	var rng := int(upgrade_levels.get("range", 0))
	var fury := int(upgrade_levels.get("fury", 0))
	var jmp := int(upgrade_levels.get("jump", 0))

	speed = SPEED * (1.0 + 0.08 * spd)
	attack_damage = ATTACK_DAMAGE + 10 * dmg
	attack_range = ATTACK_RANGE + 15 * rng
	attack_cooldown = maxf(0.14, ATTACK_COOLDOWN * pow(0.85, fury))
	jump_velocity = JUMP_VELOCITY * (1.0 + 0.06 * jmp)

	var new_max := MAX_HEALTH + 20 * vit
	var gained := new_max - max_health
	max_health = new_max
	if gained > 0 and not dead:
		health = mini(max_health, health + gained)
	health = clampi(health, 1, max_health)
	health_changed.emit(health, max_health)


func buy_upgrade(id: String) -> void:
	upgrade_levels[id] = int(upgrade_levels.get(id, 0)) + 1
	apply_upgrades(upgrade_levels)


func _physics_process(delta: float) -> void:
	if dead:
		return
	_attack_cd = maxf(0.0, _attack_cd - delta)
	_invuln = maxf(0.0, _invuln - delta)

	if not is_on_floor():
		velocity.y += GRAVITY * delta

	var direction := 0.0
	if Input.is_action_pressed("move_left"):
		direction -= 1.0
	if Input.is_action_pressed("move_right"):
		direction += 1.0

	if direction != 0.0:
		_set_facing(int(signf(direction)))

	var jump := Input.is_action_pressed("jump")
	if jump and is_on_floor():
		velocity.y = jump_velocity
		_jump_timer = 0.0
		_was_on_floor = false
		Audio.play_sfx("jump", randf_range(0.95, 1.05))

	velocity.x = direction * speed + _knockback
	_knockback = move_toward(_knockback, 0.0, 1600.0 * delta)
	move_and_slide()
	global_position.x = clampf(global_position.x, 24.0, 1256.0)

	_update_animation(delta)

	if is_instance_valid(target) and not target.alive:
		target = null
		target_changed.emit(null)


func _update_animation(delta: float) -> void:
	if dead:
		return
	if _attack_timer > 0.0:
		_attack_timer -= delta
		return
	if _land_lock > 0.0:
		_land_lock -= delta
		return
	if not is_on_floor():
		_jump_timer += delta
		if _jump_timer < 0.16 and velocity.y < 0.0:
			_play_anim("jump_start")
		else:
			_play_anim("jump_air")
		_was_on_floor = false
		return
	if not _was_on_floor:
		_play_anim("jump_end", true)
		_land_lock = 0.12
		_was_on_floor = true
		return
	var moving := absf(velocity.x) > 10.0
	_play_anim("run" if moving else "idle")


func _unhandled_input(event: InputEvent) -> void:
	if dead:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_E:
			_lock_nearest()
	elif event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			_attack()


func _lock_nearest() -> void:
	var best = null
	var best_dist := INF
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if not enemy.alive:
			continue
		var d: float = global_position.distance_to(enemy.global_position)
		if d < best_dist:
			best_dist = d
			best = enemy
	target = best
	target_changed.emit(target)


func _attack() -> void:
	if _attack_cd > 0.0 or dead:
		return
	_attack_cd = attack_cooldown
	_attack_timer = 0.34
	Audio.play_sfx("attack", randf_range(0.92, 1.08))

	var aim: Vector2
	if is_instance_valid(target) and target.alive:
		aim = target.global_position - global_position
	else:
		aim = get_global_mouse_position() - global_position
	if aim.length_squared() < 1.0:
		aim = Vector2(facing, 0.0)
	aim = aim.normalized()

	if absf(aim.x) > 0.1:
		_set_facing(1 if aim.x > 0.0 else -1)

	_play_anim("attack", true)
	_hit_enemies(aim)


func _set_facing(value: int) -> void:
	facing = value
	sprite.flip_h = facing < 0


func _play_anim(anim_name: String, force := false) -> void:
	if not force and _current_anim == anim_name:
		return
	_current_anim = anim_name
	sprite.play(anim_name)
	_apply_anim_layout(anim_name)


func _apply_anim_layout(anim_name: String) -> void:
	var layout: Vector2i = ANIM_LAYOUT.get(anim_name, Vector2i(80, 16))
	var frame_h := float(layout.x)
	var bottom_gap := float(layout.y)
	var scale_y := absf(sprite.scale.y)
	# Coloca el borde inferior del dibujo (no del frame) justo en los pies.
	sprite.position.y = FEET_OFFSET - (frame_h * 0.5 - bottom_gap) * scale_y


func _hit_enemies(aim: Vector2) -> void:
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if not enemy.alive:
			continue
		var to: Vector2 = enemy.global_position - global_position
		if to.length() > attack_range + float(enemy.hit_radius):
			continue
		if absf(rad_to_deg(aim.angle_to(to))) <= 72.0:
			enemy.take_damage(attack_damage, to.normalized())


func take_damage(amount: int, from_pos: Vector2) -> void:
	if dead or _invuln > 0.0:
		return
	health = maxi(0, health - amount)
	_invuln = INVULN_TIME
	_knockback = signf(global_position.x - from_pos.x) * 260.0
	health_changed.emit(health, max_health)
	Audio.play_sfx("hit", randf_range(0.95, 1.05))
	_flash()
	if health <= 0:
		die()


func heal(amount: int) -> void:
	if dead:
		return
	health = mini(max_health, health + amount)
	health_changed.emit(health, max_health)


func die() -> void:
	if dead:
		return
	dead = true
	target = null
	target_changed.emit(null)
	collision_layer = 0
	collision_mask = 0
	_play_anim("dead", true)
	Audio.play_sfx("enemy_die", 0.7)
	died.emit()


func revive(pos: Vector2) -> void:
	dead = false
	health = max_health
	global_position = pos
	velocity = Vector2.ZERO
	_knockback = 0.0
	_invuln = 1.0
	_attack_timer = 0.0
	_land_lock = 0.0
	_jump_timer = 1.0
	_was_on_floor = true
	collision_layer = 1
	collision_mask = 1
	modulate = Color.WHITE
	_play_anim("idle", true)
	health_changed.emit(health, max_health)


func reset_for_floor(pos: Vector2) -> void:
	global_position = pos
	velocity = Vector2.ZERO
	_knockback = 0.0
	target = null
	target_changed.emit(null)
	_attack_timer = 0.0
	_land_lock = 0.0
	_jump_timer = 1.0
	_was_on_floor = true
	if not dead:
		_play_anim("idle", true)


func _flash() -> void:
	modulate = Color(1.0, 0.45, 0.45)
	var tween := create_tween()
	tween.tween_property(self, "modulate", Color.WHITE, 0.18)
