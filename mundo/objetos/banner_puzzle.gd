extends CanvasLayer

# Armar la Primera Bandera: tres trozos revueltos y algunos del reves. Se eligen
# con arriba y abajo, se cogen para cambiarlos de sitio y se giran. Con el raton,
# arrastrar cambia de sitio y un clic gira. Pausa el juego; se puede dejar y volver.

signal solved

const Relics := preload("res://mundo/datos/relics.gd")
const THEME := preload("res://assets/ui/pixel_theme.tres")
const ZOOM := 4.0
const LEFT := 640.0 - 42.0 * ZOOM
const TOP := 146.0
const GAP := 26.0  # separacion de los trozos mientras se arman
const GOLD := Color(0.91, 0.7, 0.29)
const CREAM := Color(0.99, 0.94, 0.85)

var order := [2, 0, 1]                # trozo que hay en cada hueco
var turned := [true, false, true]     # por trozo: del reves
var cursor := 0
var held := false
var done := false

var _canvas: Control
var _gap := GAP
var _sewn := 0.0       # de 0 a 1: puntadas dadas
var _drag := -1        # hueco que se arrastra con el raton
var _drag_from := Vector2.ZERO
var _mouse := Vector2.ZERO
var _time := 0.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 18
	_canvas = Control.new()
	_canvas.theme = THEME
	_canvas.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_canvas.draw.connect(_draw_board)
	add_child(_canvas)
	get_tree().paused = true


func _process(delta: float) -> void:
	_time += delta
	_canvas.queue_redraw()
	if not done:
		move(int(Input.is_action_just_pressed("move_down")) - int(Input.is_action_just_pressed("move_up")))


func move(step: int) -> void:
	var to := clampi(cursor + step, 0, 2)
	if to == cursor or done:
		return
	if held:
		_swap(cursor, to)
	cursor = to
	Audio.play_sfx("coin", 0.7)


func _swap(a: int, b: int) -> void:
	var piece: int = order[a]
	order[a] = order[b]
	order[b] = piece


func turn() -> void:
	if done:
		return
	turned[order[cursor]] = not turned[order[cursor]]
	Audio.play_sfx("attack", 1.6)
	_check()


func grab() -> void:
	if done:
		return
	held = not held
	Audio.play_sfx("coin", 1.0 if held else 0.8)
	_check()


func close() -> void:
	get_tree().paused = false
	queue_free()


func _check() -> void:
	if held or order != [0, 1, 2] or true in turned:
		return
	done = true
	Audio.play_sfx("save")
	var tween := create_tween()
	tween.tween_property(self, "_gap", 0.0, 0.35).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(self, "_sewn", 1.0, 0.9)
	tween.tween_interval(0.7)
	tween.tween_callback(func() -> void:
		close()
		solved.emit())


func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		_mouse = event.position
		return
	if not (event is InputEventKey or event is InputEventMouseButton or event is InputEventJoypadButton):
		return
	get_viewport().set_input_as_handled()
	if done:
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		_mouse = event.position
		if event.pressed:
			_drag = _slot_at(_mouse)
			_drag_from = _mouse
			if _drag >= 0:
				cursor = _drag
				held = false
		elif _drag >= 0:
			_drop()
		return
	if not event.pressed or event.is_echo():
		return
	var key: int = event.keycode if event is InputEventKey else KEY_NONE
	var button: int = event.button_index if event is InputEventJoypadButton else JOY_BUTTON_INVALID
	if key == KEY_F or button == JOY_BUTTON_A:
		turn()
	elif key == KEY_SPACE or button == JOY_BUTTON_X:
		grab()
	elif key in [KEY_ESCAPE, KEY_M] or button == JOY_BUTTON_B:
		close()


func _drop() -> void:
	var to := _slot_at(_mouse)
	var from := _drag
	_drag = -1
	if _mouse.distance_to(_drag_from) < 12.0:
		turn()
	elif to >= 0 and to != from:
		_swap(from, to)
		cursor = to
		Audio.play_sfx("coin", 0.8)
		_check()


func _slot_center(slot: int) -> Vector2:
	return Vector2(640, TOP + (slot + 0.5) * Relics.PIECE_STEP * ZOOM + (slot - 1) * _gap + GAP)


func _slot_at(point: Vector2) -> int:
	for slot in 3:
		if Rect2(_slot_center(slot), Vector2.ZERO).grow_individual(42 * ZOOM, 76, 42 * ZOOM, 76).has_point(point):
			return slot
	return -1


func _draw_board() -> void:
	_canvas.draw_rect(Rect2(0, 0, 1280, 720), Color(0.02, 0.01, 0.03, 0.82))
	var board := Rect2(LEFT - 70, 40, 84 * ZOOM + 140, 640)
	_canvas.draw_rect(board, GOLD)
	_canvas.draw_rect(board.grow(-4), Color(0.07, 0.045, 0.08))
	_text(Relics.BANNER, 82, 24, GOLD)
	if not done:
		for slot in 3:
			if slot != _drag:
				_draw_piece(slot, _slot_center(slot))
		if _drag >= 0:
			_draw_piece(_drag, _slot_center(_drag) + _mouse - _drag_from)
		_text("ARRIBA / ABAJO  elegir      ESPACIO / X  %s" % ("soltar" if held else "coger"), 632, 16, CREAM)
		_text("F / A  girar      ESC / B  dejarlo", 656, 16, CREAM)
		return
	for slot in 3:
		_draw_piece(slot, _slot_center(slot))
	var cloth := Relics.STITCHES_TEX.get_size()
	var shown := Vector2(roundf(cloth.x * _sewn), cloth.y)
	_canvas.draw_texture_rect_region(Relics.STITCHES_TEX, Rect2(Vector2(LEFT, TOP + GAP), shown * ZOOM), Rect2(Vector2.ZERO, shown))


func _draw_piece(slot: int, center: Vector2) -> void:
	var piece: int = order[slot]
	var chosen := slot == cursor and not done
	if chosen and held:
		center.y -= 6.0
	var size: Vector2 = Relics.PIECE * ZOOM
	_canvas.draw_set_transform(center.round(), PI if turned[piece] else 0.0)
	var source := Rect2(Vector2(piece * Relics.PIECE.x, 0), Relics.PIECE)
	var tint := Color.WHITE if chosen or done else Color(0.72, 0.68, 0.72)
	_canvas.draw_texture_rect_region(Relics.PIECES_TEX, Rect2(-size * 0.5, size), source, tint)
	_canvas.draw_set_transform(Vector2.ZERO)
	if chosen:
		# Dos puntas a los lados: juntas cuando el trozo esta cogido.
		var away := 42 * ZOOM + (12.0 if held else 20.0 + 3.0 * sin(_time * 6.0))
		for side in [-1.0, 1.0]:
			var tip := (center + Vector2(side * away, 0)).round()
			_canvas.draw_colored_polygon(PackedVector2Array([tip, tip + Vector2(side * 16, -12), tip + Vector2(side * 16, 12)]), GOLD)


func _text(text: String, y: float, font_size: int, color: Color) -> void:
	_canvas.draw_string(THEME.default_font, Vector2(0, y), text, HORIZONTAL_ALIGNMENT_CENTER, 1280, font_size, color)
