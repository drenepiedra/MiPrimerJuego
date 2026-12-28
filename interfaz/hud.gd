extends CanvasLayer

# Lo que se ve encima del juego. En plena pelea solo queda el marcador de la esquina;
# cuando la sala esta en calma vuelven los botones (tienda, arma, poderes, mapa).

const ActionBar := preload("res://interfaz/action_bar.gd")
const Marcador := preload("res://interfaz/marcador.gd")
const Racha := preload("res://interfaz/racha.gd")
const Consejos := preload("res://interfaz/consejos.gd")
const READ_TIME := 4.0  # lo que se deja leer el objetivo en plena pelea

var calm := true

var _message_token := 0
var _objective_time := 0.0
var _look_time := 0.0
var _buttons: Array[Control] = []

@onready var floor_label: Label = $Root/FloorLabel
@onready var objective_label: Label = $Root/ObjectiveLabel
@onready var message_label: Label = $Root/MessageLabel
@onready var boss_box: Control = $Root/BossBox
@onready var boss_name: Label = $Root/BossBox/BossName
@onready var boss_fill: ColorRect = $Root/BossBox/BossBarBG/BossBarFill
@onready var save_label: Label = $Root/SaveLabel
@onready var fade: ColorRect = $Root/Fade
@onready var racha: Racha = $Root/Racha
@onready var consejos: Consejos = $Root/Consejos
@onready var _marker: Marcador = $Root/Marcador
@onready var _bar: ActionBar = $Root/ActionBar


func _ready() -> void:
	fade.visible = true  # en la escena esta oculto: es negro y lo taparia todo
	_buttons.append(_bar)


func setup(main, player) -> void:
	_bar.setup(main, player)
	_marker.setup(main, player)
	racha.setup(player)
	consejos.setup(main, player, self)


# Botones que, como la barra de la derecha, se apartan al pelear.
func add_buttons(node: Control) -> void:
	$Root.add_child(node)
	$Root.move_child(node, fade.get_index())
	_buttons.append(node)


func _process(delta: float) -> void:
	_look_time -= delta
	if _look_time <= 0.0:
		_look_time = 0.2
		calm = not get_tree().get_nodes_in_group("enemies").any(func(e) -> bool: return e.alive)
	for node in _buttons:
		node.modulate.a = move_toward(node.modulate.a, 1.0 if calm else 0.0, delta * 4.0)
		node.visible = node.modulate.a > 0.0
	# En calma el objetivo se queda a la vista; peleando se lee un momento y se va.
	_objective_time += delta
	var shown := 1.0 if calm else clampf(READ_TIME - _objective_time, 0.0, 1.0)
	objective_label.modulate.a = move_toward(objective_label.modulate.a, shown, delta * 4.0)
	floor_label.modulate.a = objective_label.modulate.a


# Al cambiar de sala: la vida perdida antes no se vuelve a pintar.
func settle() -> void:
	_marker.settle()


func set_place(title: String) -> void:
	floor_label.text = title
	_objective_time = 0.0


func set_floor(number: int, boss_floor: bool) -> void:
	set_place("PISO %d%s" % [number, "  ·  JEFE" if boss_floor else ""])


func set_objective(text: String, color: Color) -> void:
	if objective_label.text != text:
		_objective_time = 0.0
	objective_label.text = text
	objective_label.add_theme_color_override("font_color", color)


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
