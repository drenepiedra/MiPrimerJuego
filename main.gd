extends Node2D

const BOSS_EVERY := 5
const MAX_FLOOR_ENEMIES := 9
const ENEMY_SCENE := preload("res://enemy.tscn")
const PICKUP_SCENE := preload("res://pickup.tscn")
const SHOP_SCENE := preload("res://shop.tscn")
const BOSS_ORDER := ["slime_king", "boar", "knight", "bee"]
const BACKGROUND_TINTS := [
	Color(1.0, 0.97, 0.94),
	Color(0.98, 0.9, 0.92),
	Color(0.92, 0.97, 0.94),
	Color(1.0, 0.94, 0.86),
	Color(0.93, 0.92, 1.0),
]

@onready var player = $Player
@onready var hud = $HUD
@onready var world = $World
@onready var target_marker: Node2D = $TargetMarker
@onready var door_panel := get_node_or_null("Door/Panel") as Sprite2D
@onready var door_glow := get_node_or_null("Door/Glow") as Polygon2D
@onready var exit_area := get_node_or_null("ExitArea") as Area2D
@onready var save_gem := get_node_or_null("SavePoint/Gem") as Polygon2D
@onready var background := get_node_or_null("Wall") as TextureRect
@onready var merchant := get_node_or_null("Merchant") as Node2D

var floor_number := 1
var coins := 0
var door_open := false
var transitioning := false
var boss_enemy = null
var boss_key := "slime_king"
var shop_open := false

var _door_tween: Tween
var _save_tween: Tween


func _ready() -> void:
	_apply_start_data()
	player.health_changed.connect(hud.set_health)
	player.died.connect(_on_player_died)
	if exit_area == null:
		exit_area = _make_exit_area()
	exit_area.body_entered.connect(_on_exit_body_entered)
	hud.set_coins(coins)
	_build_floor()
	hud.fade_in(0.4)
	Audio.play_music()


func _apply_start_data() -> void:
	var data := GameState.take_start_data()
	if data.is_empty():
		return
	floor_number = maxi(1, int(data.get("floor", 1)))
	coins = maxi(0, int(data.get("coins", 0)))
	var levels = data.get("upgrades", {})
	if levels is Dictionary:
		player.apply_upgrades(levels)
	else:
		player.apply_upgrades({})
	player.health = clampi(int(data.get("health", player.max_health)), 1, player.max_health)


# Si una escena vieja no trae ExitArea, se crea para que la puerta siga funcionando.
func _make_exit_area() -> Area2D:
	var area := Area2D.new()
	area.name = "ExitArea"
	area.position = Vector2(1145, 470)
	area.collision_layer = 0
	area.collision_mask = 1
	area.monitoring = true
	var col := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(90, 130)
	col.shape = rect
	area.add_child(col)
	add_child(area)
	return area


func _process(_delta: float) -> void:
	var locked = player.target
	if is_instance_valid(locked) and locked.alive:
		target_marker.visible = true
		var y_offset := -140.0 if locked.is_boss else -85.0
		target_marker.global_position = locked.global_position + Vector2(0, y_offset)
		var pulse := 1.0 + sin(Time.get_ticks_msec() * 0.01) * 0.15
		target_marker.scale = Vector2(pulse, pulse)
	else:
		target_marker.visible = false


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_T:
		if not shop_open:
			_try_open_shop()
			if shop_open:
				get_viewport().set_input_as_handled()


func _try_open_shop() -> void:
	if shop_open or transitioning or player.dead:
		return
	if merchant == null:
		return
	if player.global_position.distance_to(merchant.global_position + Vector2(0, -40)) > 125.0:
		return
	shop_open = true
	var shop = SHOP_SCENE.instantiate()
	add_child(shop)
	shop.tree_exited.connect(func() -> void: shop_open = false)
	shop.open(player, self)


func _build_floor() -> void:
	door_open = false
	boss_enemy = null
	hud.hide_boss()
	hud.hide_message()
	for enemy in get_tree().get_nodes_in_group("enemies"):
		enemy.queue_free()
	for pickup in get_tree().get_nodes_in_group("pickups"):
		pickup.queue_free()
	if _door_tween:
		_door_tween.kill()
	if door_panel:
		door_panel.position = Vector2.ZERO
		door_panel.modulate = Color.WHITE
	if door_glow:
		door_glow.visible = false
	if background:
		background.modulate = BACKGROUND_TINTS[(floor_number - 1) % BACKGROUND_TINTS.size()]
	player.reset_for_floor(Vector2(160, 560))
	var boss_floor := floor_number % BOSS_EVERY == 0
	hud.set_floor(floor_number, boss_floor)
	hud.set_health(player.health, player.max_health)
	hud.set_coins(coins)
	_spawn_wave(boss_floor)
	_save_checkpoint()
	if boss_floor:
		hud.show_message("¡%s, GUARDIÁN DEL PISO %d!" % [boss_enemy.display_name, floor_number],
			Color(1.0, 0.55, 0.75), 2.0)


func _spawn_wave(boss_floor: bool) -> void:
	if boss_floor:
		boss_key = _boss_key_for_floor(floor_number)
		var tier := _boss_tier_for_floor(floor_number)
		boss_enemy = _spawn_enemy("boss", 800.0, boss_key, tier)
		boss_enemy.health_changed.connect(hud.update_boss)
		hud.set_boss("%s · PISO %d" % [boss_enemy.display_name, floor_number], boss_enemy.max_health)
		hud.set_objective("Derrota a %s" % boss_enemy.display_name, Color(1.0, 0.8, 0.45))
		var minion := _boss_minion(boss_key)
		_spawn_enemy(minion, 600.0)
		_spawn_enemy(minion, 690.0)
		Audio.play_sfx("boss")
		return

	var count := mini(3 + floor_number, MAX_FLOOR_ENEMIES)
	var used: Array[float] = []
	for i in count:
		var kind := "boar"
		if floor_number >= 3:
			var roll := randf()
			if roll < 0.45:
				kind = "slime"
			elif roll < 0.75:
				kind = "bee"
		var x := _pick_spawn_x(used)
		used.append(x)
		_spawn_enemy(kind, x)
	hud.set_objective("Enemigos: %d" % count, Color(0.85, 0.9, 1.0))


func _boss_key_for_floor(floor_num: int) -> String:
	var index := floori(float(floor_num) / float(BOSS_EVERY)) - 1
	return BOSS_ORDER[posmod(index, BOSS_ORDER.size())]


func _boss_tier_for_floor(floor_num: int) -> int:
	var index := floori(float(floor_num) / float(BOSS_EVERY)) - 1
	return maxi(0, floori(float(index) / float(BOSS_ORDER.size())))


func _boss_minion(key: String) -> String:
	match key:
		"boar", "bee":
			return key
		_:
			return "slime"


func _pick_spawn_x(used: Array[float]) -> float:
	for attempt in 24:
		var x := randf_range(420.0, 1180.0)
		if absf(x - 160.0) < 220.0:
			continue
		var ok := true
		for other in used:
			if absf(x - other) < 90.0:
				ok = false
				break
		if ok:
			return x
	return randf_range(420.0, 1180.0)


func _spawn_enemy(kind: String, x: float, boss_variant := "golem", tier := 0):
	var enemy = ENEMY_SCENE.instantiate()
	world.add_child(enemy)
	enemy.global_position = Vector2(x, 560.0)
	enemy.setup(kind, floor_number, boss_variant, tier)
	if enemy.flying:
		enemy.global_position.y = 500.0
	enemy.died.connect(_on_enemy_died)
	return enemy


func _save_checkpoint() -> void:
	GameState.write_save({
		"floor": floor_number,
		"coins": coins,
		"health": player.health,
		"max_health": player.max_health,
		"upgrades": player.upgrade_levels.duplicate(),
	})
	hud.show_save()
	Audio.play_sfx("save")
	if save_gem:
		if _save_tween:
			_save_tween.kill()
		save_gem.scale = Vector2.ONE
		_save_tween = create_tween()
		_save_tween.tween_property(save_gem, "scale", Vector2(1.7, 1.7), 0.18)
		_save_tween.tween_property(save_gem, "scale", Vector2.ONE, 0.28)


func _on_enemy_died(reward: int, pos: Vector2, was_boss: bool) -> void:
	if was_boss:
		var pile := maxi(1, int(reward / 5.0))
		for i in 5:
			_spawn_pickup("coin", pile, pos + Vector2(randf_range(-42.0, 42.0), randf_range(-18.0, 0.0)))
		_spawn_pickup("potion", 40, pos + Vector2(0, -12))
		boss_enemy = null
		hud.hide_boss()
		hud.show_message("¡GUARDIÁN DERROTADO!", Color(0.5, 1.0, 0.6), 1.5)
	else:
		if randf() < 0.7:
			_spawn_pickup("coin", randi_range(1, 3), pos + Vector2(randf_range(-14.0, 14.0), -6.0))
		var potion_chance := 0.22
		if player.health < player.max_health * 0.4:
			potion_chance = 0.45
		if randf() < potion_chance:
			_spawn_pickup("potion", 25, pos + Vector2(randf_range(-10.0, 10.0), -10.0))
	call_deferred("_check_floor_clear")


func _spawn_pickup(pickup_kind: String, amount: int, pos: Vector2) -> void:
	var pickup = PICKUP_SCENE.instantiate()
	pickup.kind = pickup_kind
	pickup.amount = amount
	pickup.position = pos
	pickup.target_y = _ground_height_at(pos.x)
	world.add_child(pickup)
	pickup.collected.connect(_on_pickup_collected)


func _ground_height_at(x: float) -> float:
	if x >= 1010.0:
		return 520.0
	if x <= 900.0:
		return 600.0
	return 600.0 - (x - 900.0) * (80.0 / 110.0)


func _on_pickup_collected(pickup_kind: String, amount: int) -> void:
	if pickup_kind == "coin":
		coins += amount
		hud.set_coins(coins)
		Audio.play_sfx("coin", randf_range(0.95, 1.1))
		_float_text("+%d" % amount, player.global_position + Vector2(0, -72), Color(1.0, 0.9, 0.35))
	else:
		var before: int = player.health
		player.heal(amount)
		var gained: int = player.health - before
		Audio.play_sfx("save", 1.15)
		_float_text("+%d VIDA" % gained, player.global_position + Vector2(0, -82), Color(0.5, 1.0, 0.6))


func _check_floor_clear() -> void:
	if transitioning:
		return
	var living := 0
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if enemy.alive:
			living += 1
	if living == 0:
		_open_door()
	else:
		hud.set_objective("Enemigos restantes: %d" % living, Color(0.85, 0.9, 1.0))


func _open_door() -> void:
	door_open = true
	if door_glow:
		door_glow.visible = true
	Audio.play_sfx("door")
	if door_panel:
		_door_tween = create_tween()
		_door_tween.set_parallel(true)
		_door_tween.tween_property(door_panel, "position:y", -90.0, 0.35)
		_door_tween.tween_property(door_panel, "modulate:a", 0.0, 0.35)
	hud.set_objective("¡SALIDA ABIERTA! Ve a la puerta de la derecha", Color(0.45, 1.0, 0.6))
	hud.show_message("PISO %d COMPLETADO" % floor_number, Color(0.5, 1.0, 0.7), 1.5)


func _on_exit_body_entered(body: Node2D) -> void:
	if door_open and not transitioning and body.is_in_group("player"):
		_ascend()


func _ascend() -> void:
	if not door_open or transitioning:
		return
	transitioning = true
	Audio.play_sfx("door")
	await hud.fade_out(0.3)
	floor_number += 1
	player.heal(20)
	_build_floor()
	await hud.fade_in(0.3)
	transitioning = false


func _on_player_died() -> void:
	if transitioning:
		return
	transitioning = true
	hud.show_message("HAS CAÍDO", Color(1.0, 0.35, 0.35))
	await get_tree().create_timer(1.6).timeout
	hud.hide_message()
	coins = maxi(0, coins - 5)
	hud.set_coins(coins)
	player.revive(Vector2(160, 560))
	_build_floor()
	transitioning = false


func _float_text(text: String, pos: Vector2, color: Color) -> void:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", 22)
	label.add_theme_color_override("font_color", color)
	label.z_index = 30
	label.position = pos
	world.add_child(label)
	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(label, "position:y", pos.y - 46.0, 0.6)
	tween.tween_property(label, "modulate:a", 0.0, 0.6)
	tween.finished.connect(label.queue_free)
