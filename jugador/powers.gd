extends Node2D

# Poderes del jugador. Cuelga del jugador; los niveles viven en player.upgrade_levels
# para que se guarden igual que el resto de mejoras.

const Catalog := preload("res://interfaz/catalog.gd")
const Fx := preload("res://efectos/fx.gd")
const SHIELD_AT := Vector2(0, 44)  # la esfera flota 52 px por encima de su origen
const SHIELD_TINT := Color(1, 1, 1, 0.6)  # deja ver al samurái
const PowerFx := preload("res://jugador/power_fx.gd")
const COOLDOWNS := {"nova": 8.0, "ice": 14.0, "shield": 16.0, "bolt": 10.0}
const BOLT_JUMP := 260.0

var selected := 0  # poder elegido con el mando
var shield_left := 0.0

var _cooldowns := {}

@onready var _player = get_parent()


func _process(delta: float) -> void:
	for id in _cooldowns:
		_cooldowns[id] = maxf(0.0, _cooldowns[id] - delta)
	if shield_left > 0.0:
		shield_left = maxf(0.0, shield_left - delta)
		queue_redraw()


func level(id: String) -> int:
	return int(_player.upgrade_levels.get(id, 0))


func cooldown_left(id: String) -> float:
	return _cooldowns.get(id, 0.0)


func cooldown_total(id: String) -> float:
	return COOLDOWNS[id]


func cast_index(index: int) -> bool:
	return cast(Catalog.POWERS[index]["id"])


func cast_selected() -> bool:
	if level(Catalog.POWERS[selected]["id"]) == 0:
		select_next()
	return cast_index(selected)


# Pasa al siguiente poder comprado.
func select_next() -> void:
	for step in range(1, Catalog.POWERS.size() + 1):
		var index := (selected + step) % Catalog.POWERS.size()
		if level(Catalog.POWERS[index]["id"]) > 0:
			selected = index
			return


func cast(id: String) -> bool:
	if _player.dead or level(id) == 0 or cooldown_left(id) > 0.0:
		return false
	var done := true
	match id:
		"nova":
			_cast_nova()
		"ice":
			_cast_ice()
		"shield":
			_cast_shield()
		"bolt":
			done = _cast_bolt()
	if done:
		_cooldowns[id] = cooldown_total(id)
	return done


func _cast_nova() -> void:
	var radius := 150.0 + 20.0 * level("nova")
	var damage := int(_player.attack_damage * (1.2 + 0.4 * level("nova")))
	_spawn_fx("nova", radius)
	Audio.play_sfx("boss", 1.6)
	for enemy in _enemies_within(radius):
		enemy.take_damage(damage, _player.global_position.direction_to(enemy.global_position))


func _cast_ice() -> void:
	var radius := 240.0 + 30.0 * level("ice")
	_spawn_fx("ice", radius)
	Audio.play_sfx("save", 1.7)
	for enemy in _enemies_within(radius):
		enemy.freeze(2.0 + 0.5 * level("ice"))


func _cast_shield() -> void:
	shield_left = 2.5 + 0.75 * level("shield")
	Audio.play_sfx("door", 1.6)


# Empieza en el enemigo mas cercano y salta a otros cercanos.
func _cast_bolt() -> bool:
	var damage := int(_player.attack_damage * (1.6 + 0.4 * level("bolt")))
	var pending := _enemies_within(420.0)
	var from: Vector2 = _player.global_position
	var points := PackedVector2Array([from])
	var hits := []
	for jump in 2 + level("bolt"):
		var next = null
		var best := 420.0 if jump == 0 else BOLT_JUMP
		for enemy in pending:
			var dist := from.distance_to(enemy.global_position)
			if dist <= best:
				best = dist
				next = enemy
		if next == null:
			break
		pending.erase(next)
		hits.append(next)
		from = next.global_position
		points.append(from)
	if hits.is_empty():
		return false  # sin nadie cerca no se gasta
	_spawn_fx("bolt", 0.0, points)
	Audio.play_sfx("attack", 0.6)
	for enemy in hits:
		enemy.take_damage(damage, Vector2.ZERO)
	return true


func _enemies_within(radius: float) -> Array:
	return get_tree().get_nodes_in_group("enemies").filter(func(enemy) -> bool:
		return enemy.alive and enemy.global_position.distance_to(_player.global_position) \
			<= radius + float(enemy.hurt_radius))


func _spawn_fx(mode: String, radius: float, points := PackedVector2Array()) -> void:
	var fx := PowerFx.new()
	fx.mode = mode
	fx.radius = radius
	fx.points = points
	fx.position = _player.global_position
	_player.get_parent().add_child(fx)


func _draw() -> void:
	if shield_left <= 0.0:
		return
	# Parpadea en el ultimo segundo para avisar de que se acaba.
	if shield_left < 1.0 and fmod(shield_left, 0.2) < 0.08:
		return
	draw_set_transform(SHIELD_AT)
	Fx.draw_frame(self, "shield", Fx.frame_at("shield", shield_left), SHIELD_TINT)
