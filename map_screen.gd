extends CanvasLayer

# Mapa del mundo (M o Back/Select). Solo dibuja las salas que ya se han pisado;
# de las vecinas que faltan se ve el contorno, y de los secretos, nada.

const Rooms := preload("res://rooms.gd")
const Catalog := preload("res://catalog.gd")
const THEME := preload("res://assets/ui/pixel_theme.tres")
const PAPER := Rect2(120, 70, 1040, 580)
const CELL := 12.0
const ORIGIN := Vector2(184, 146)  # esquina de la casilla 0,0 del mapa
const INK := Color(0.2, 0.12, 0.13)
const SEEN := Color(0.6, 0.42, 0.33)
const SAFE := Color(0.86, 0.6, 0.3)
const HERE := Color(0.72, 0.2, 0.2)

var _world: Dictionary
var _room := ""
var _at := Vector2.ZERO
var _canvas: Control
var _time := 0.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 19
	_canvas = Control.new()
	_canvas.theme = THEME
	_canvas.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_canvas.draw.connect(_draw_map)
	add_child(_canvas)


# at: donde esta el jugador, de 0 a 1 dentro de la sala.
func open(world_data: Dictionary, room: String, at: Vector2) -> void:
	_world = world_data
	_room = room
	_at = at
	get_tree().paused = true


func close() -> void:
	get_tree().paused = false
	queue_free()


func _process(delta: float) -> void:
	_time += delta
	_canvas.queue_redraw()


func _input(event: InputEvent) -> void:
	var pressed := false
	if event is InputEventKey:
		pressed = event.pressed and not event.echo and event.keycode in [KEY_M, KEY_ESCAPE, KEY_F, KEY_SPACE]
	elif event is InputEventMouseButton:
		pressed = event.pressed
	elif event is InputEventJoypadButton:
		pressed = event.pressed and event.button_index in [JOY_BUTTON_BACK, JOY_BUTTON_B, JOY_BUTTON_A]
	if event is InputEventKey or event is InputEventMouseButton or event is InputEventJoypadButton:
		get_viewport().set_input_as_handled()
	if pressed:
		close()


static func room_rect(id: String) -> Rect2:
	var cells: Rect2 = Rooms.ROOMS[id]["map"]
	return Rect2(ORIGIN + cells.position * CELL, cells.size * CELL)


func _draw_map() -> void:
	_canvas.draw_rect(Rect2(0, 0, 1280, 720), Color(0.02, 0.01, 0.03, 0.7))
	# Pergamino con el borde gastado, a saltos de 4 px.
	_canvas.draw_rect(PAPER.grow(4), INK)
	_canvas.draw_rect(PAPER, Color(0.8, 0.69, 0.53))
	for i in 130:
		var bite := 4.0 * (1 + int(3.0 * absf(sin(i * 12.9))))
		var x := PAPER.position.x + i * 8.0
		_canvas.draw_rect(Rect2(x, PAPER.position.y, 8, bite), Color(0.68, 0.55, 0.41))
		_canvas.draw_rect(Rect2(x, PAPER.end.y - bite, 8, bite), Color(0.64, 0.51, 0.38))
	_text("EL CAMPO DE LAS BANDERAS ROTAS", Vector2(160, 112), 24, INK)
	_text("CERRAR  [M/B]", Vector2(1010, 634), 14, INK)

	var visited: Array = _world.get("visited", [])
	var flags: Dictionary = _world.get("flags", {})
	for id in Rooms.ROOMS:
		if id in visited:
			for exit in Rooms.ROOMS[id]["exits"]:
				if exit["to"] != "" and (not exit.get("secret", false) or flags.has(exit["needs"])):
					_draw_path(id, exit)
	for id in Rooms.ROOMS:
		if id in visited:
			_draw_room(id)
	var here := room_rect(_room)
	var spot := (here.position + here.size * _at.clamp(Vector2(0.1, 0.15), Vector2(0.9, 0.85))).snapped(Vector2(2, 2))
	if fmod(_time, 0.8) < 0.55:
		_canvas.draw_rect(Rect2(spot - Vector2(7, 7), Vector2(14, 14)), Color(0.98, 0.94, 0.84))
		_canvas.draw_rect(Rect2(spot - Vector2(5, 5), Vector2(10, 10)), HERE)
	var lost: Dictionary = _world.get("lost", {})
	if not lost.is_empty() and lost["room"] in visited:
		_icon("magnet", room_rect(lost["room"]).get_center() + Vector2(24, 14))


func _draw_path(id: String, exit: Dictionary) -> void:
	var to: String = exit["to"]
	var from := _door(id, exit)
	var end := _door(to, Rooms.exit_of(to, id))
	var out := -Rooms.inward(exit["side"])
	# Puertas enfrentadas pero desalineadas: el codo va a mitad de camino.
	var half := from.lerp(end, 0.5)
	var points := [from, Vector2(half.x, from.y), Vector2(half.x, end.y), end] if out.x != 0.0 \
		else [from, Vector2(from.x, half.y), Vector2(end.x, half.y), end]
	for i in points.size() - 1:
		_canvas.draw_line(points[i], points[i + 1], INK, 8.0)
	if not to in _world.get("visited", []):
		var r := room_rect(to)
		for side in [[r.position, Vector2(r.end.x, r.position.y)], [Vector2(r.position.x, r.end.y), r.end],
				[r.position, Vector2(r.position.x, r.end.y)], [Vector2(r.end.x, r.position.y), r.end]]:
			_canvas.draw_dashed_line(side[0], side[1], Color(INK, 0.55), 2.0, 8.0)
		_text("?", r.get_center() + Vector2(-6, 9), 24, Color(INK, 0.6))


func _door(id: String, exit: Dictionary) -> Vector2:
	var rect := room_rect(id)
	return (rect.position + rect.size * Rooms.exit_point(id, exit) / Rooms.ROOMS[id]["size"]).round()


func _draw_room(id: String) -> void:
	var rect := room_rect(id)
	var data: Dictionary = Rooms.ROOMS[id]
	_canvas.draw_rect(rect.grow(4), INK)
	_canvas.draw_rect(rect, SAFE if data.has("shrine") else SEEN)
	_canvas.draw_rect(Rect2(rect.position, Vector2(rect.size.x, 4)), Color(1, 1, 1, 0.16))
	var font := THEME.default_font
	var words: PackedStringArray = data["title"].split(" ")
	var lines := [""]
	for word in words:
		var tried: String = (lines[-1] + " " + word).strip_edges()
		if font.get_string_size(tried, HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x > rect.size.x - 10 and lines[-1] != "":
			lines.append(word)
		else:
			lines[-1] = tried
	var y := rect.position.y + 20
	for text in lines:
		var w := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x
		_text(text, Vector2(rect.get_center().x - w * 0.5, y).round(), 13, Color(0.99, 0.94, 0.85))
		y += 15
	if data.has("shrine"):
		_icon("nova", Vector2(rect.end.x - 18, rect.end.y - 18))
	if data.has("tower"):
		_text("TORRE", Vector2(rect.position.x + 10, rect.end.y - 12), 13, HERE.darkened(0.3))
	if data.has("boss") and _world.get("flags", {}).has("portaestandarte"):
		_icon("sword", Vector2(rect.end.x - 18, rect.end.y - 18))


func _icon(icon_name: String, center: Vector2) -> void:
	_canvas.draw_texture_rect_region(Catalog.ICON_SHEET, Rect2((center - Vector2(12, 12)).round(), Vector2(24, 24)), Catalog.icon_rect(icon_name))


func _text(text: String, at: Vector2, font_size: int, color: Color) -> void:
	_canvas.draw_string(THEME.default_font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, color)
