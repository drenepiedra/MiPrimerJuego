extends CanvasLayer

# Cuadro de texto: conversaciones, piedras grabadas y recuerdos. Pausa el juego
# y avanza con F, Espacio, Intro, clic, A o B.

signal closed

const LETTERS_PER_SECOND := 70.0

var _pages: Array = []  # [quien, texto]
var _index := 0
var _shown := 0.0

@onready var _name: Label = %Quien
@onready var _text: Label = %Texto
@onready var _next: Label = %Seguir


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
