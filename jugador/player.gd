extends CharacterBody2D

signal health_changed(current: int, maximum: int)
signal died
signal target_changed(enemy)
signal weapon_changed(weapon: String)
signal phoenix_used
signal stars_empty      # ha querido lanzar y no le quedan
signal star_recovered   # la espada le ha devuelto un shuriken

const SPEED := 250.0
const ATTACK_RANGE := 58.0
const ATTACK_DAMAGE := 30
const ATTACK_COOLDOWN := 0.35
const SHURIKEN_DAMAGE := 20
const SHURIKEN_COOLDOWN := 0.5
const SHURIKEN_SPEED := 720.0
# Los shuriken se gastan: vuelven golpeando con la espada, y muy despacio solos.
const MAX_STARS := 6
const STAR_REFILL := 2.2
const THROW_WINDUP := 0.07  # lo que dura el primer fotograma de lanzar: el shuriken sale al estirar el brazo
const INVULN_TIME := 0.8
const MAX_HEALTH := 100
const POTION_HEAL := 40
const DASH_SPEED := 950.0
const DASH_TIME := 0.17
const DASH_COOLDOWN := 0.6
const HOOK_SPEED := 1150.0  # tiron del Garfio
const GHOST_SPACING := 40.0  # pixeles entre una copia de la estela y la siguiente
const GHOST_FADE := 0.4
const GHOST_START := Color(0.45, 0.85, 1.0, 0.95)
const GHOST_END := Color(0.5, 0.25, 1.0, 0.0)
# Lo que enseñan los jefes de las zonas (ver BOSSES en overworld.gd).
const ABILITIES := ["paso_sombra", "hoja_ardiente", "aliento_helado"]
const SHADOW_START := Color(0.62, 0.3, 1.0, 1.0)  # estela del Paso de Sombra
const ICE_GRIP := 520.0   # lo que tarda en obedecer sobre el hielo
const WEB_SLOW := 0.42
const Burn := preload("res://efectos/burn.gd")
const Fx := preload("res://efectos/fx.gd")
const Arena := preload("res://torre/arena.gd")
const PROJECTILE := preload("res://efectos/projectile.tscn")
const Powers := preload("res://jugador/powers.gd")
const Impacto := preload("res://efectos/impacto.gd")
const GHOST_SHADER := preload("res://jugador/dash_ghost.gdshader")

# Criticos de la espada (se tocan en el Inspector): cada cuanto salen y cuanto multiplican.
@export_range(0.0, 1.0, 0.01) var crit_chance := 0.2
@export_range(1.0, 3.0, 0.05) var crit_multiplier := 1.5

var speed := SPEED
var attack_range := ATTACK_RANGE
var attack_damage := ATTACK_DAMAGE
var attack_cooldown := ATTACK_COOLDOWN
var shuriken_damage := SHURIKEN_DAMAGE
var shuriken_cooldown := SHURIKEN_COOLDOWN
var max_stars := MAX_STARS
var stars := MAX_STARS
var max_health := MAX_HEALTH
var health := MAX_HEALTH
var damage_taken := 1.0
var magnet_range := 0.0
var upgrade_levels := {}
var items := {}
var powers: Powers

var dead := false
var target = null
var weapon := "sword"

var _attack_cd := 0.0
var _attack_timer := 0.0
var _throw_timer := 0.0
var _star_time := 0.0
var _throw_aim := Vector2.ZERO
var _invuln := 0.0
var _knockback := Vector2.ZERO
var _dash_timer := 0.0
var _dash_cd := 0.0
var _dash_dir := Vector2.ZERO
var abilities := {}
var on_ice := false    # lo dice overworld.gd
var web_time := 0.0    # segundos que sigue enredado (ver web.gd)
var _walk := Vector2.ZERO
var _hook_to := Vector2.INF  # a donde tira el Garfio; INF si no esta en uso
var _last_ghost_pos := Vector2.ZERO
var _ghost_material := ShaderMaterial.new()
var _facing := "down"
var _side_sign := 1.0
var _current_anim := ""
var _using_pad := false
var _triggers_down := {}

@onready var sprite: AnimatedSprite2D = $Sprite
@onready var collision: CollisionShape2D = $CollisionShape2D


func _ready() -> void:
	add_to_group("player")
	health = max_health
	powers = Powers.new()
	add_child(powers)
	_ghost_material.shader = GHOST_SHADER
	_play_anim("idle_down", true)
	health_changed.emit(health, max_health)


func _physics_process(delta: float) -> void:
	if dead:
		return
	_attack_cd = maxf(0.0, _attack_cd - delta)
	_invuln = maxf(0.0, _invuln - delta)
	_attack_timer = maxf(0.0, _attack_timer - delta)
	_dash_cd = maxf(0.0, _dash_cd - delta)
	_star_time = _star_time + delta if stars < max_stars else 0.0
	if _star_time >= STAR_REFILL:
		_star_time = 0.0
		stars += 1
	if is_hooked():
		_ride_hook(delta)
		return

	var input := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	var dashing := _dash_timer > 0.0
	_dash_timer = maxf(0.0, _dash_timer - delta)
	web_time = maxf(0.0, web_time - delta)
	var wanted := input * speed * (WEB_SLOW if web_time > 0.0 else 1.0)
	# Sobre el hielo cuesta arrancar, girar y pararse.
	_walk = _walk.move_toward(wanted, ICE_GRIP * delta) if on_ice else wanted
	velocity = (_dash_dir * DASH_SPEED if dashing else _walk) + _knockback
	_knockback = _knockback.move_toward(Vector2.ZERO, 1800.0 * delta)
	move_and_slide()

	global_position = Arena.keep_inside(global_position)
	if dashing and global_position.distance_to(_last_ghost_pos) >= GHOST_SPACING:
		_spawn_ghost()

	if _throw_timer > 0.0:
		_throw_timer -= delta
		if _throw_timer <= 0.0:
			_throw_shuriken(_throw_aim)

	if _attack_timer <= 0.0:
		if dashing:
			_set_facing_from(_dash_dir)
			_play_anim(_move_anim("walk"))
		elif input.length() > 0.1:
			_set_facing_from(input)
			_play_anim(_move_anim("walk"))
		else:
			_play_anim(_move_anim("idle"))
		_update_flip()

	if is_instance_valid(target) and not target.alive:
		target = null
		target_changed.emit(null)


func _unhandled_input(event: InputEvent) -> void:
	if dead:
		return
	# --- Mando: A atacar, B lanzar (con los shuriken en mano), X cambiar arma, LB/RB fijar objetivo,
	#     RT usar poder, LT elegir poder, R3 pocion, L3 dash ---
	if event is InputEventJoypadButton:
		_using_pad = true
		if event.pressed:
			match event.button_index:
				JOY_BUTTON_A:
					_attack()
				JOY_BUTTON_B:
					_throw_if_equipped()
				JOY_BUTTON_X:
					switch_weapon()
				JOY_BUTTON_LEFT_SHOULDER, JOY_BUTTON_RIGHT_SHOULDER:
					_lock_nearest()
				JOY_BUTTON_RIGHT_STICK:
					use_potion()
				JOY_BUTTON_LEFT_STICK:
					dash()
		return
	if event is InputEventJoypadMotion:
		_using_pad = true
		if _trigger_pressed(event, JOY_AXIS_TRIGGER_RIGHT):
			powers.cast_selected()
		elif _trigger_pressed(event, JOY_AXIS_TRIGGER_LEFT):
			powers.select_next()
		return
	# --- Teclado y raton ---
	if event is InputEventKey and event.pressed and not event.echo:
		_using_pad = false
		if event.keycode == KEY_E:
			_lock_nearest()
		elif event.keycode == KEY_Q:
			switch_weapon()
		elif event.keycode == KEY_R:
			use_potion()
		elif event.keycode == KEY_SHIFT:
			dash()
		elif event.keycode >= KEY_1 and event.keycode < KEY_1 + Powers.Catalog.POWERS.size():
			powers.cast_index(event.keycode - KEY_1)
	elif event is InputEventMouseMotion:
		_using_pad = false
	elif event is InputEventMouseButton and event.pressed:
		_using_pad = false
		if event.button_index == MOUSE_BUTTON_LEFT:
			_attack()
		elif event.button_index == MOUSE_BUTTON_RIGHT:
			_throw_if_equipped()


# Los gatillos son ejes: solo cuenta el momento en que se aprietan.
func _trigger_pressed(event: InputEventJoypadMotion, axis: JoyAxis) -> bool:
	if event.axis != axis:
		return false
	var was_down: bool = _triggers_down.get(axis, false)
	_triggers_down[axis] = event.axis_value > 0.5
	return _triggers_down[axis] and not was_down


# Impulso corto hacia donde camina (o hacia donde mira, si esta quieto).
func dash() -> void:
	if dead or _dash_cd > 0.0 or is_hooked():
		return
	var input := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	_dash_dir = input.normalized() if input.length() > 0.1 else _facing_vector()
	_dash_timer = DASH_TIME
	_dash_cd = DASH_COOLDOWN
	Audio.play_sfx("jump", randf_range(1.2, 1.35))
	_spawn_ghost()


# El Garfio lo lleva en linea recta por encima de barrancos y trampas.
func hook_to(pos: Vector2) -> void:
	if dead or is_hooked():
		return
	_hook_to = pos
	_dash_timer = 0.0
	_attack_timer = 0.0
	_throw_timer = 0.0
	_knockback = Vector2.ZERO
	_set_facing_from(pos - global_position)
	_update_flip()
	_play_anim(_move_anim("walk"), true)
	_spawn_ghost()


func is_hooked() -> bool:
	return _hook_to != Vector2.INF


func _ride_hook(delta: float) -> void:
	_invuln = maxf(_invuln, 0.15)
	global_position = global_position.move_toward(_hook_to, HOOK_SPEED * delta)
	if global_position.distance_to(_last_ghost_pos) >= GHOST_SPACING:
		_spawn_ghost()
	if global_position == _hook_to:
		_hook_to = Vector2.INF


# Copia del dibujo actual que se queda en el sitio y se desvanece.
func _spawn_ghost() -> void:
	_last_ghost_pos = global_position
	var ghost := Sprite2D.new()
	ghost.texture = sprite.sprite_frames.get_frame_texture(sprite.animation, sprite.frame)
	ghost.texture_filter = sprite.texture_filter
	ghost.flip_h = sprite.flip_h
	ghost.scale = sprite.scale
	ghost.z_index = z_index - 1
	ghost.material = _ghost_material
	ghost.modulate = SHADOW_START if has_ability("paso_sombra") else GHOST_START
	ghost.add_to_group("dash_ghosts")
	get_parent().add_child(ghost)
	ghost.global_position = sprite.global_position
	var tween := ghost.create_tween()
	tween.tween_property(ghost, "modulate", GHOST_END, GHOST_FADE)
	tween.tween_callback(ghost.queue_free)


func switch_weapon() -> void:
	set_weapon("shuriken" if weapon == "sword" else "sword")


func set_weapon(new_weapon: String) -> void:
	weapon = new_weapon
	weapon_changed.emit(weapon)


func _set_facing_from(vec: Vector2) -> void:
	if vec.length() < 0.1:
		return
	if absf(vec.x) > absf(vec.y):
		_facing = "side"
		_side_sign = signf(vec.x)
	elif vec.y < 0.0:
		_facing = "up"
	else:
		_facing = "down"


func _move_anim(prefix: String) -> String:
	return prefix + "_" + _facing


# De lado solo hay dibujos hacia la derecha; hacia la izquierda se ven en espejo.
func _update_flip() -> void:
	sprite.flip_h = _facing == "side" and _side_sign < 0.0


func _facing_vector() -> Vector2:
	match _facing:
		"up":
			return Vector2.UP
		"side":
			return Vector2(_side_sign, 0.0)
		_:
			return Vector2.DOWN


func _aim_vector() -> Vector2:
	var aim := Vector2.ZERO
	if is_instance_valid(target) and target.alive:
		aim = target.global_position - global_position
	elif _using_pad:
		# Mando: apunta con el stick derecho, si no con el movimiento, si no con la mirada.
		var stick := Vector2(Input.get_joy_axis(0, JOY_AXIS_RIGHT_X), Input.get_joy_axis(0, JOY_AXIS_RIGHT_Y))
		if stick.length() > 0.35:
			aim = stick
		else:
			var move := Input.get_vector("move_left", "move_right", "move_up", "move_down")
			aim = move * 60.0 if move.length() > 0.25 else _facing_vector()
	else:
		aim = get_global_mouse_position() - global_position
	if aim.length_squared() < 1.0:
		aim = _facing_vector()
	return aim.normalized()


# Clic derecho y B solo lanzan: con la espada en mano no hacen nada.
func _throw_if_equipped() -> void:
	if weapon == "shuriken":
		_attack()


# Cada arma hace lo suyo: la espada da el tajo y los shuriken se lanzan.
func _attack() -> void:
	if dead or is_hooked() or _attack_cd > 0.0:
		return
	var with_sword := weapon == "sword"
	if not with_sword and stars <= 0:
		_attack_cd = 0.25
		Audio.play_sfx("jump", 0.6)
		stars_empty.emit()
		return
	_attack_cd = attack_cooldown if with_sword else shuriken_cooldown
	_attack_timer = 0.25

	var aim := _aim_vector()
	_set_facing_from(aim)
	_update_flip()
	_play_anim(("attack_" if with_sword else "throw_") + _facing, true)
	Audio.play_sfx("attack", randf_range(0.92, 1.08))

	if with_sword:
		if Impacto.active:
			Impacto.active.slash(aim, attack_range)
		_hit_enemies(aim)
	else:
		stars -= 1
		_throw_aim = aim
		_throw_timer = THROW_WINDUP


func _hit_enemies(aim: Vector2) -> void:
	# Hitbox fiel al arco de la espada: alcance corto al frente y cono de ~110°.
	# "breakables": muros agrietados que solo ceden a la espada.
	for enemy in get_tree().get_nodes_in_group("enemies") + get_tree().get_nodes_in_group("breakables"):
		if not enemy.alive:
			continue
		var to: Vector2 = enemy.global_position - global_position
		var dist := to.length()
		var body: float = float(enemy.hurt_radius)
		if dist > attack_range + body:
			continue
		if dist > 0.01:
			var ang := absf(rad_to_deg(aim.angle_to(to)))
			var cone := 55.0 + rad_to_deg(atan2(body, maxf(dist, 1.0)))
			if ang > cone:
				continue
		var dir := to.normalized() if dist > 0.01 else aim
		if enemy.is_in_group("breakables"):
			enemy.take_damage(attack_damage, dir)
			continue
		var crit := randf() < crit_chance  # cada enemigo del tajo tira su suerte
		enemy.take_damage(roundi(attack_damage * crit_multiplier) if crit else attack_damage, dir, crit)
		_recover_stars(1 if enemy.alive else 2)
		if has_ability("hoja_ardiente") and enemy.alive:
			Burn.ignite(enemy)


func _recover_stars(amount: int) -> void:
	if stars < max_stars:
		stars = mini(max_stars, stars + amount)
		star_recovered.emit()


func _throw_shuriken(aim: Vector2) -> void:
	var p = PROJECTILE.instantiate()
	p.friendly = true
	p.damage = shuriken_damage
	p.chills = has_ability("aliento_helado")
	p.velocity = aim * SHURIKEN_SPEED
	p.position = global_position + aim * 20.0
	get_parent().add_child(p)


func _play_anim(anim_name: String, force := false) -> void:
	if not force and _current_anim == anim_name:
		return
	_current_anim = anim_name
	sprite.play(anim_name)


func _lock_nearest() -> void:
	var best = null
	var best_dist := 720.0
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if not enemy.alive:
			continue
		var d: float = global_position.distance_to(enemy.global_position)
		if d < best_dist:
			best_dist = d
			best = enemy
	target = best
	target_changed.emit(target)


func take_damage(amount: int, from_pos: Vector2) -> void:
	if dead or _invuln > 0.0 or powers.shield_left > 0.0:
		return
	if _dash_timer > 0.0 and has_ability("paso_sombra"):
		return  # es sombra: lo que venga pasa de largo
	health = maxi(0, health - maxi(1, roundi(amount * damage_taken)))
	if health <= 0 and item_count("phoenix") > 0:
		_rise_from_ashes()
		return
	_invuln = INVULN_TIME
	_knockback = (global_position - from_pos).normalized() * 260.0
	health_changed.emit(health, max_health)
	Audio.play_sfx("hit", randf_range(0.95, 1.05))
	Fx.spawn(get_parent(), "hurt", global_position + Vector2(0, -8), _knockback.angle(), 1.2)
	_flash()
	if Impacto.active:
		Impacto.active.hurt(_knockback.normalized())
	if health <= 0:
		die()


func _rise_from_ashes() -> void:
	items["phoenix"] = item_count("phoenix") - 1
	health = maxi(1, int(max_health * 0.5))
	_invuln = 2.0
	health_changed.emit(health, max_health)
	phoenix_used.emit()


# Lo aprendido va en las marcas de la partida: vale igual en el mundo y en la torre.
func learn(flags: Dictionary) -> void:
	abilities = {}
	for id in ABILITIES:
		if flags.has(id):
			abilities[id] = true


func has_ability(id: String) -> bool:
	return abilities.has(id)


func item_count(id: String) -> int:
	return int(items.get(id, 0))


func add_item(id: String) -> void:
	items[id] = item_count(id) + 1


func load_items(data) -> void:
	items = {}
	if data is Dictionary:
		for id in data:
			items[id] = maxi(0, int(data[id]))


func use_potion() -> void:
	if dead or item_count("potion") == 0 or health >= max_health:
		return
	items["potion"] = item_count("potion") - 1
	heal(POTION_HEAL)
	Audio.play_sfx("save", 1.15)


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
	velocity = Vector2.ZERO
	modulate = Color(1, 0.6, 0.6, 0.5)
	Audio.play_sfx("enemy_die", 0.7)
	died.emit()


func revive(pos: Vector2) -> void:
	dead = false
	_hook_to = Vector2.INF
	health = max_health
	stars = max_stars
	global_position = pos
	velocity = Vector2.ZERO
	_knockback = Vector2.ZERO
	_invuln = 1.0
	_attack_timer = 0.0
	_throw_timer = 0.0
	_dash_timer = 0.0
	collision_layer = 1
	collision_mask = 4
	modulate = Color.WHITE
	_play_anim("idle_down", true)
	health_changed.emit(health, max_health)


func reset_for_floor(pos: Vector2) -> void:
	on_ice = false
	web_time = 0.0
	_walk = Vector2.ZERO
	_hook_to = Vector2.INF
	global_position = pos
	velocity = Vector2.ZERO
	_knockback = Vector2.ZERO
	target = null
	target_changed.emit(null)
	_attack_timer = 0.0
	_attack_cd = 0.0
	_throw_timer = 0.0
	_dash_timer = 0.0
	_dash_cd = 0.0
	_side_sign = 1.0
	_facing = "down"
	sprite.flip_h = false
	if not dead:
		_play_anim("idle_down", true)


func apply_upgrades(levels: Dictionary) -> void:
	upgrade_levels = levels.duplicate()
	var vit := int(upgrade_levels.get("vitality", 0))
	var dmg := int(upgrade_levels.get("damage", 0))
	var spd := int(upgrade_levels.get("speed", 0))
	var rng := int(upgrade_levels.get("range", 0))
	var fury := int(upgrade_levels.get("fury", 0))
	var shu := int(upgrade_levels.get("shuriken", 0))

	speed = SPEED * (1.0 + 0.08 * spd)
	attack_damage = ATTACK_DAMAGE + 10 * dmg
	attack_range = ATTACK_RANGE + 15 * rng
	attack_cooldown = maxf(0.14, ATTACK_COOLDOWN * pow(0.85, fury))
	shuriken_damage = int(round(attack_damage * 0.65)) + 8 * shu
	var had := max_stars
	max_stars = MAX_STARS + shu
	stars = clampi(stars + maxi(0, max_stars - had), 0, max_stars)
	shuriken_cooldown = maxf(0.2, SHURIKEN_COOLDOWN * pow(0.85, fury))

	damage_taken = 1.0 - 0.08 * int(upgrade_levels.get("armor", 0))
	var magnet := int(upgrade_levels.get("magnet", 0))
	magnet_range = 60.0 + 70.0 * magnet if magnet > 0 else 0.0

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


func _flash() -> void:
	modulate = Color(1.0, 0.45, 0.45)
	var tween := create_tween()
	tween.tween_property(self, "modulate", Color.WHITE, 0.18)
