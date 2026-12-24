extends CanvasLayer

# Cuadro de texto: conversaciones, piedras grabadas y recuerdos. Pausa el juego
# y avanza con F, Espacio, Intro, clic, A o B.

signal closed

const THEME := preload("res://assets/ui/pixel_theme.tres")
const LETTERS_PER_SECOND := 70.0

var _pages: Array = []  # [quien, texto]
var _index := 0
var _shown := 0.0
var _name: Label
var _text: Label
var _next: Label


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 18
	var root := Control.new()
	root.theme = THEME
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)

	var panel := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.07, 0.045, 0.08, 0.95)
	style.border_color = Color(0.82, 0.58, 0.28)
	style.set_border_width_all(4)
	style.set_content_margin_all(18)
	style.anti_aliasing = false
	panel.add_theme_stylebox_override("panel", style)
	panel.position = Vector2(200, 520)
	panel.custom_minimum_size = Vector2(880, 160)
	root.add_child(panel)

	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 8)
	panel.add_child(column)
	_name = _label(20, Color(1.0, 0.72, 0.36))
	column.add_child(_name)
	_text = _label(20, Color(0.96, 0.91, 0.82))
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(_text)
	_next = _label(14, Color(0.72, 0.62, 0.6))
	_next.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	column.add_child(_next)


func _label(font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	return label


func open(pages: Array) -> void:
	_pages = pages
	get_tree().paused = true
	_show_page()


func _show_page() -> void:
	_name.text = _pages[_index][0]
	_name.visible = _name.text != ""
	_text.text = _pages[_index][1]
	_text.visible_characters = 0
	_shown = 0.0
	_next.text = "SEGUIR  [F/A]" if _index < _pages.size() - 1 else "CERRAR  [F/A]"
	Audio.play_sfx("coin", 0.6)


func _process(delta: float) -> void:
	_shown += LETTERS_PER_SECOND * delta
	_text.visible_characters = -1 if _shown >= _text.text.length() else int(_shown)


# Va antes que nadie: mientras hay texto, ninguna tecla llega al juego.
func _input(event: InputEvent) -> void:
	var pressed := false
	if event is InputEventKey:
		pressed = event.pressed and not event.echo and event.keycode in [KEY_F, KEY_SPACE, KEY_ENTER, KEY_KP_ENTER, KEY_ESCAPE]
	elif event is InputEventMouseButton:
		pressed = event.pressed and event.button_index == MOUSE_BUTTON_LEFT
	elif event is InputEventJoypadButton:
		pressed = event.pressed and event.button_index in [JOY_BUTTON_A, JOY_BUTTON_B]
	if event is InputEventKey or event is InputEventMouseButton or event is InputEventJoypadButton:
		get_viewport().set_input_as_handled()
	if pressed:
		advance()


# El primer toque completa el texto; el siguiente pasa de pagina.
func advance() -> void:
	if _index >= _pages.size():
		return  # ya se cerro: dos teclas a la vez no cobran un cofre dos veces
	if _text.visible_characters >= 0:
		_shown = INF
		_text.visible_characters = -1
		return
	_index += 1
	if _index < _pages.size():
		_show_page()
		return
	get_tree().paused = false
	closed.emit()
	queue_free()
