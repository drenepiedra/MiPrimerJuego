extends Node2D

const BOSS_EVERY := 5
const MAX_FLOOR_ENEMIES := 9
const ENEMY_SCENE := preload("res://enemy.tscn")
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
@onready var door_panel: Sprite2D = $Door/Panel
@onready var door_glow: Polygon2D = $Door/Glow
@onready var background: TextureRect = $Wall

var floor_number := 1
var coins := 0
var door_open := false
var transitioning := false
var boss_enemy = null

var _door_tween: Tween


func _ready() -> void:
	player.health_changed.connect(hud.set_health)
	player.died.connect(_on_player_died)
	hud.set_coins(0)
	_build_floor()
	hud.fade_in(0.4)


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
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_R:
		_try_ascend()


func _build_floor() -> void:
	door_open = false
	boss_enemy = null
	hud.hide_boss()
	hud.hide_message()
	for enemy in get_tree().get_nodes_in_group("enemies"):
		enemy.queue_free()
	if _door_tween:
		_door_tween.kill()
	door_panel.position = Vector2.ZERO
	door_panel.modulate = Color.WHITE
	door_glow.visible = false
	background.modulate = BACKGROUND_TINTS[(floor_number - 1) % BACKGROUND_TINTS.size()]
	player.reset_for_floor(Vector2(160, 560))
	var boss_floor := floor_number % BOSS_EVERY == 0
	hud.set_floor(floor_number, boss_floor)
	hud.set_health(player.health, player.max_health)
	hud.set_coins(coins)
	_spawn_wave(boss_floor)
	if boss_floor:
		hud.show_message("¡GOLLUX, GUARDIÁN DEL PISO %d!" % floor_number, Color(1.0, 0.55, 0.75), 2.0)


func _spawn_wave(boss_floor: bool) -> void:
	if boss_floor:
		boss_enemy = _spawn_enemy("boss", 960.0)
		boss_enemy.health_changed.connect(hud.update_boss)
		hud.set_boss("GOLLUX · PISO %d" % floor_number, boss_enemy.max_health)
		_spawn_enemy("boar", 620.0)
		_spawn_enemy("boar", 800.0)
		hud.set_objective("Derrota a Gollux", Color(1.0, 0.8, 0.45))
		return

	var count := mini(3 + floor_number, MAX_FLOOR_ENEMIES)
	var used: Array[float] = []
	for i in count:
		var kind := "boar"
		if floor_number >= 3:
			var roll := randf()
			if roll < 0.4:
				kind = "snail"
			elif roll < 0.7:
				kind = "bee"
		var x := _pick_spawn_x(used)
		used.append(x)
		_spawn_enemy(kind, x)
	hud.set_objective("Enemigos: %d" % count, Color(0.85, 0.9, 1.0))


func _pick_spawn_x(used: Array[float]) -> float:
	for attempt in 24:
		var x := randf_range(280.0, 1180.0)
		if absf(x - 160.0) < 220.0:
			continue
		var ok := true
		for other in used:
			if absf(x - other) < 90.0:
				ok = false
				break
		if ok:
			return x
	return randf_range(280.0, 1180.0)


func _spawn_enemy(kind: String, x: float):
	var enemy = ENEMY_SCENE.instantiate()
	world.add_child(enemy)
	enemy.global_position = Vector2(x, 560.0)
	enemy.setup(kind, floor_number)
	if enemy.flying:
		enemy.global_position.y = 500.0
	enemy.died.connect(_on_enemy_died)
	return enemy


func _on_enemy_died(reward: int, pos: Vector2, was_boss: bool) -> void:
	coins += reward
	hud.set_coins(coins)
	_float_text("+%d" % reward, pos + Vector2(0, -50), Color(1.0, 0.9, 0.35))
	if was_boss:
		boss_enemy = null
		hud.hide_boss()
		hud.show_message("¡GOLLUX DERROTADO!", Color(0.5, 1.0, 0.6), 1.5)
	call_deferred("_check_floor_clear")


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
	door_glow.visible = true
	_door_tween = create_tween()
	_door_tween.set_parallel(true)
	_door_tween.tween_property(door_panel, "position:y", -90.0, 0.35)
	_door_tween.tween_property(door_panel, "modulate:a", 0.0, 0.35)
	hud.set_objective("¡SALIDA ABIERTA! Pulsa R para subir", Color(0.45, 1.0, 0.6))
	hud.show_message("PISO %d COMPLETADO" % floor_number, Color(0.5, 1.0, 0.7), 1.5)


func _try_ascend() -> void:
	if not door_open or transitioning:
		return
	transitioning = true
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
