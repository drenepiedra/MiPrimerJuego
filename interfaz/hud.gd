extends CanvasLayer

const ActionBar := preload("res://interfaz/action_bar.gd")
const Marcador := preload("res://mundo/trincheras/marcador.gd")

var _message_token := 0
var _objective_time := 0.0

@onready var floor_label: Label = $Root/FloorLabel
@onready var coins_label: Label = $Root/CoinsLabel
@onready var health_fill: ColorRect = $Root/HealthBG/HealthFill
@onready var health_label: Label = $Root/HealthLabel
@onready var objective_label: Label = $Root/ObjectiveLabel
@onready var controls_label: Label = $Root/ControlsLabel
@onready var message_label: Label = $Root/MessageLabel
@onready var boss_box: Control = $Root/BossBox
@onready var boss_name: Label = $Root/BossBox/BossName
@onready var boss_fill: ColorRect = $Root/BossBox/BossBarBG/BossBarFill
@onready var save_label: Label = $Root/SaveLabel
@onready var weapon_label: Label = $Root/WeaponLabel
@onready var fade: ColorRect = $Root/Fade
@onready var _bar: ActionBar = $Root/ActionBar

var _compact: Marcador


func _ready() -> void:
	fade.visible = true  # en la escena esta oculto: es negro y lo taparia todo


func add_action_bar(main, player) -> void:
	_bar.setup(main, player)
	_compact = Marcador.new()
	$Root.add_child(_compact)
	$Root.move_child(_compact, fade.get_index())  # el fundido a negro lo tapa
	_compact.setup(main, player)


# Marcador recogido en una esquina: vida, arma, monedas y lo que se lleva encima.
func set_compact(on: bool) -> void:
	_compact.visible = on
	for node in [floor_label, coins_label, $Root/HealthFrame, $Root/HealthBG, health_label, weapon_label, controls_label, _bar]:
		if node:
			node.visible = not on
	objective_label.modulate.a = 1.0
	_objective_time = 0.0


func _process(delta: float) -> void:
	# En el marcador recogido, el objetivo se lee un momento y se va.
	if _compact and _compact.visible:
		_objective_time += delta
		objective_label.modulate.a = clampf(4.0 - _objective_time, 0.0, 1.0)


func set_floor(number: int, boss_floor: bool) -> void:
	var suffix := "  ·  BOSS" if boss_floor else ""
	floor_label.text = "PISO %d%s" % [number, suffix]


func set_coins(amount: int) -> void:
	coins_label.text = "Monedas: %d" % amount


func set_health(current: int, maximum: int) -> void:
	var ratio := clampf(float(current) / float(maximum), 0.0, 1.0)
	health_fill.size = Vector2(240.0 * ratio, 18.0)
	health_fill.color = Color(0.5, 0.1, 0.13).lerp(Color(0.95, 0.28, 0.3), ratio)
	health_label.text = "%d / %d" % [current, maximum]


func set_objective(text: String, color: Color) -> void:
	if objective_label.text != text:
		_objective_time = 0.0
	objective_label.text = text
	objective_label.add_theme_color_override("font_color", color)


func set_weapon(weapon: String) -> void:
	var name := "ESPADA" if weapon == "sword" else "SHURIKEN"
	weapon_label.text = "ARMA: %s   [Q/X]" % name


func set_boss(title: String, max_hp: int) -> void:
	boss_box.visible = true
	boss_name.text = title.to_upper()
	boss_fill.size = Vector2(496.0, 12.0)
	update_boss(max_hp, max_hp)


func update_boss(current: int, maximum: int) -> void:
	var ratio := clampf(float(current) / float(maximum), 0.0, 1.0)
	boss_fill.size = Vector2(496.0 * ratio, 12.0)


func hide_boss() -> void:
	boss_box.visible = false


func show_message(text: String, color: Color, duration: float = 0.0) -> void:
	_message_token += 1
	var token := _message_token
	message_label.text = text
	message_label.add_theme_color_override("font_color", color)
	message_label.visible = true
	if duration > 0.0:
		await get_tree().create_timer(duration).timeout
		if token == _message_token:
			message_label.visible = false


func hide_message() -> void:
	_message_token += 1
	message_label.visible = false


func show_save() -> void:
	save_label.visible = true
	save_label.modulate.a = 1.0
	var tween := create_tween()
	tween.tween_interval(0.9)
	tween.tween_property(save_label, "modulate:a", 0.0, 0.45)
	tween.finished.connect(func() -> void: save_label.visible = false)


func fade_out(duration: float = 0.3) -> void:
	fade.visible = true
	var tween := create_tween()
	tween.tween_property(fade, "color:a", 1.0, duration)
	await tween.finished


func fade_in(duration: float = 0.3) -> void:
	var tween := create_tween()
	tween.tween_property(fade, "color:a", 0.0, duration)
	await tween.finished
