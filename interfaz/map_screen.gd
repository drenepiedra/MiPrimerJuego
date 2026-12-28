extends CanvasLayer

# Mapa del mundo (M o Back/Select): un pergamino pintado, con un dibujo de cada
# lugar en su sitio. Lo que no se ha pisado sigue tapado por las nubes; de los
# secretos no se ve nada hasta encontrarlos.
# Hay un pergamino por zona: se pasa de uno a otro con las flechas o LB/RB.
# R (o Y) pasa a los Recuerdos: los objetos de la historia (relics.gd).
# Los dibujos salen de tools/make_world_map.gd y tools/make_zone_maps.gd
# (640x360, a 2x en pantalla).

signal zone_picked(zone: String)  # modo de prueba, ver try_zone en overworld.gd

const Rooms := preload("res://mundo/datos/rooms.gd")
const Relics := preload("res://mundo/datos/relics.gd")
const MEMORIES := preload("res://assets/map/scroll_recuerdos.png")
const THEME := preload("res://assets/ui/pixel_theme.tres")
const ZONES := Rooms.ZoneRooms.ZONES
const SCROLLS := {
	"campo": preload("res://assets/map/scroll.png"),
	"bosque": preload("res://assets/map/scroll_bosque.png"),
	"forjas": preload("res://assets/map/scroll_forjas.png"),
	"cumbres": preload("res://assets/map/scroll_cumbres.png"),
}
const SECRET := preload("res://assets/map/secret.png")
const FLAG := preload("res://assets/map/flag.png")
const FIRE := preload("res://assets/map/fire.png")
const SPIRIT := preload("res://assets/map/spirit.png")
const CROW := preload("res://assets/map/crow.png")
const SMOKE := preload("res://assets/map/smoke.png")
const MARKER := preload("res://assets/map/marker.png")
const PUFF := preload("res://assets/map/puff.png")
const PURSE := preload("res://assets/map/purse.png")

const PAPER := Rect2(120, 70, 1040, 580)
const CELL := 12.0
const ORIGIN := Vector2(184, 146)  # esquina de la casilla 0,0 del mapa
const INK := Color(0.15, 0.09, 0.12)
const CREAM := Color(0.99, 0.94, 0.85)
const GOLD := Color(0.91, 0.7, 0.29)
const CLOUD_INK := Color(0.42, 0.27, 0.2)
const CLOUD_LINE := Color(0.7, 0.55, 0.4)
const CLOUD_LIGHT := Color(0.95, 0.87, 0.71)
const CLOUD := Color(0.86, 0.75, 0.59)
const PUFF_STEP := Vector2(30, 24)
const PUFF_RADIUS := 38.0
# Lo que sobresale del sitio de la sala y tambien se destapa con ella.
const TALL := {
	"aldea": Rect2(1000, 130, 160, 210),
	"colina": Rect2(580, 180, 90, 60),
	"puerta": Rect2(765, 325, 90, 60),
	"estandarte": Rect2(215, 400, 80, 60),
}
# La cordillera del norte y los pinares del sur asoman siempre entre las nubes.
const HORIZON := [Rect2(120, 70, 1040, 62), Rect2(120, 602, 1040, 56)]
# Lo que se mueve: [dibujo, sala, x, y de los pies (de 0 a 1)].
const MOVING := [
	["fire", "carros", 0.12, 0.36], ["fire", "carros", 0.35, 0.42], ["fire", "carros", 0.84, 0.82],
	["smoke", "carros", 0.78, 0.55], ["smoke", "aldea", 0.52, 0.02], ["smoke", "aldea", 0.09, 0.04],
	["spirit", "santuario", 0.41, 0.66], ["spirit", "santuario", 0.59, 0.66],
	["spirit", "aldea", 0.52, 0.86], ["spirit", "aldea", 0.6, 0.86],
	["spirit", "hilandera", 0.5, 0.66], ["spirit", "fuelles", 0.5, 0.66], ["spirit", "campana", 0.5, 0.7],
	["fire", "escoria", 0.3, 0.5], ["fire", "fundicion", 0.24, 0.5], ["fire", "fundicion", 0.76, 0.5], ["fire", "yunque", 0.5, 0.74],
	["smoke", "escoria", 0.62, 0.1], ["smoke", "fundicion", 0.28, 0.08], ["smoke", "yunque", 0.3, 0.02], ["smoke", "yunque", 0.7, 0.02],
]
const SHEETS := {"fire": [FIRE, 6], "spirit": [SPIRIT, 6], "smoke": [SMOKE, 8]}

var _world: Dictionary
var _room := ""
var _page := "campo"
var _memories := false  # se ven los Recuerdos en vez del mapa
var _scroll: Control
var _at := Vector2.ZERO
var _land: Control
var _canvas: Control
var _banks: Array = []  # bancos de nubes, de atras a delante; cada bola: [centro, desfase, voluta]
var _time := 0.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 19
	_scroll = Control.new()
	_scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_scroll.draw.connect(func() -> void:
		_scroll.draw_rect(Rect2(0, 0, 1280, 720), Color(0.02, 0.01, 0.03, 0.78))
		_scroll.draw_texture_rect(MEMORIES if _memories else SCROLLS[_page], Rect2(0, 0, 1280, 720), false))
	add_child(_scroll)
	# Las nubes y lo que se mueve se cortan en el borde del papel.
	_land = Control.new()
	_land.position = PAPER.position
	_land.size = PAPER.size
	_land.clip_contents = true
	_land.draw.connect(_draw_land)
	add_child(_land)
	_canvas = Control.new()
	_canvas.theme = THEME
	_canvas.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_canvas.draw.connect(func() -> void:
		if _memories:
			_draw_memories()
		else:
			_draw_signs())
	add_child(_canvas)


# at: donde esta el jugador, de 0 a 1 dentro de la sala.
func open(world_data: Dictionary, room: String, at: Vector2) -> void:
	_world = world_data
	_room = room
	_at = at
	_show_page(Rooms.ZoneRooms.zone_of(Rooms.ROOMS[room]))
	get_tree().paused = true


func _show_page(zone: String) -> void:
	_page = zone
	_scroll.queue_redraw()
	_place_clouds()


func toggle_memories() -> void:
	_memories = not _memories
	_land.visible = not _memories
	_scroll.queue_redraw()
	Audio.play_sfx("save", 1.6)


# Zonas con alguna sala pisada, que son las que tienen pergamino que enseñar.
func _pages() -> Array:
	return ZONES.keys().filter(func(zone: String) -> bool:
		return Rooms.ROOMS.keys().any(func(id: String) -> bool: return _seen(id) and _zone(id) == zone))


func _turn_page(step: int) -> void:
	var pages := _pages()
	if pages.size() > 1:
		_show_page(pages[posmod(pages.find(_page) + step, pages.size())])
		Audio.play_sfx("save", 1.6)


func _zone(id: String) -> String:
	return Rooms.ZoneRooms.zone_of(Rooms.ROOMS[id])


# Salas del pergamino que se esta viendo.
func _ids() -> Array:
	return Rooms.ROOMS.keys().filter(func(id: String) -> bool: return _zone(id) == _page)


func close() -> void:
	get_tree().paused = false
	queue_free()


func _process(delta: float) -> void:
	# El paisaje se anima a 15 fotogramas: es pixel art y asi pesa menos.
	if int((_time + delta) * 15.0) != int(_time * 15.0):
		_land.queue_redraw()
	_time += delta
	_canvas.queue_redraw()


func _input(event: InputEvent) -> void:
	var pressed := false
	var step := 0
	var flip := false
	if event is InputEventKey:
		pressed = event.pressed and not event.echo and event.keycode in [KEY_M, KEY_ESCAPE, KEY_F, KEY_SPACE]
		if event.pressed and not event.echo:
			flip = event.keycode == KEY_R
			step = int(event.keycode in [KEY_RIGHT, KEY_D]) - int(event.keycode in [KEY_LEFT, KEY_A])
			if OS.is_debug_build() and event.keycode >= KEY_1 and event.keycode < KEY_1 + ZONES.size():
				get_viewport().set_input_as_handled()
				var zone: String = ZONES.keys()[event.keycode - KEY_1]
				close()
				zone_picked.emit(zone)
				return
	elif event is InputEventMouseButton:
		pressed = event.pressed
	elif event is InputEventJoypadButton:
		pressed = event.pressed and event.button_index in [JOY_BUTTON_BACK, JOY_BUTTON_B, JOY_BUTTON_A]
		if event.pressed:
			flip = event.button_index == JOY_BUTTON_Y
			step = int(event.button_index == JOY_BUTTON_RIGHT_SHOULDER) - int(event.button_index == JOY_BUTTON_LEFT_SHOULDER)
	if event is InputEventKey or event is InputEventMouseButton or event is InputEventJoypadButton:
		get_viewport().set_input_as_handled()
	if pressed:
		close()
	elif flip:
		toggle_memories()
	elif step != 0 and not _memories:
		_turn_page(step)


static func room_rect(id: String) -> Rect2:
	var cells: Rect2 = Rooms.ROOMS[id]["map"]
	return Rect2(ORIGIN + cells.position * CELL, cells.size * CELL)


func _seen(id: String) -> bool:
	return id in _world.get("visited", [])


# Una salida secreta no cuenta hasta que se abre.
func _known(exit: Dictionary) -> bool:
	return not exit.get("secret", false) or _world.get("flags", {}).has(exit["needs"])


func _door(id: String, exit: Dictionary) -> Vector2:
	var rect := room_rect(id)
	return rect.position + rect.size * Rooms.exit_point(id, exit) / Rooms.ROOMS[id]["size"]


# -------------------------------------------------------------------- nubes
# Reparte bolas de nube por todo el papel menos por donde ya se ha estado.
func _place_clouds() -> void:
	var open_rects: Array[Rect2] = []
	open_rects.assign(HORIZON)
	var signs: Array[Vector2] = []
	var open_roads: Array = []
	for id in _ids():
		if not _seen(id):
			continue
		open_rects.append(room_rect(id).grow_individual(4, 22, 4, 8))
		if TALL.has(id):
			open_rects.append(TALL[id])
		for exit in Rooms.ROOMS[id]["exits"]:
			if not _known(exit):
				continue
			var from := _door(id, exit)
			var out := -Rooms.inward(exit["side"])
			if exit["to"] == "" or _zone(exit["to"]) != _page:
				open_roads.append([from, from + out * 40.0, 14.0])
			elif _seen(exit["to"]):
				open_roads.append([from, _door(exit["to"], Rooms.exit_of(exit["to"], id)), 0.0])
			else:
				open_roads.append([from, from + out * 14.0, 14.0])
				signs.append(room_rect(exit["to"]).get_center())
	_banks.clear()
	var rows := int(PAPER.size.y / PUFF_STEP.y) + 3
	var columns := int(PAPER.size.x / PUFF_STEP.x) + 3
	for k in rows / 3 + 3:
		_banks.append([])
	for j in rows:
		for i in columns:
			var n := absi(hash(Vector2i(i, j)))
			var jitter := Vector2(n % 17 - 8, (n / 17) % 13 - 6)
			var c := PAPER.position + Vector2(i - 1 + 0.5 * (j % 2), j - 1) * PUFF_STEP + jitter
			var gap := INF
			for r in open_rects:
				gap = minf(gap, c.distance_to(c.clamp(r.position, r.end)))
			for road in open_roads:
				gap = minf(gap, c.distance_to(Geometry2D.get_closest_point_to_segment(c, road[0], road[1])) + road[2])
			if gap > PUFF_RADIUS:
				# Lejos de los claros alguna voluta adorna la nube.
				var curl := 1 + n % 2 if gap > PUFF_RADIUS + 26.0 and n % 11 == 0 else 0
				for sign_ in signs:
					if c.distance_to(sign_) < 60.0:
						curl = 0
				var bank := int((j + 1.6 + 1.6 * sin(i * 0.55 + j * 0.2)) / 3.0)
				_banks[bank].append([(c - PAPER.position).snapped(Vector2(2, 2)), (n % 628) / 100.0, curl])


func _draw_land() -> void:
	var offset := -PAPER.position
	for id in _ids():
		if not _seen(id):
			continue
		for exit in Rooms.ROOMS[id]["exits"]:
			if exit.get("secret", false) and _known(exit):
				_land.draw_texture_rect(SECRET, Rect2(offset, Vector2(1280, 720)), false)
	for i in MOVING.size():
		var m: Array = MOVING[i]
		if _seen(m[1]) and _zone(m[1]) == _page:
			var sheet: Array = SHEETS[m[0]]
			_sprite(sheet[0], sheet[1], int(_time * 8.0 + i * 2.6), _spot(m[1], Vector2(m[2], m[3])) + offset)
	if _page == "campo" and _seen("estandarte"):
		var fallen: bool = _world.get("flags", {}).has("portaestandarte")
		_sprite(FLAG, 7, 6 if fallen else int(_time * 6.0) % 6, _spot("estandarte", Vector2(0.62, 0.52)) + offset)
	# Contorno de tinta de toda la nube y encima cada banco, con su filo de luz.
	for bank in _banks:
		for p in bank:
			_puff(p, 0, Vector2(0, 2), 4.0, CLOUD_INK)
	for bank in _banks:
		for p in bank:
			_puff(p, 0, Vector2(0, -2), 0.0, CLOUD_LINE)
		for p in bank:
			_puff(p, 0, Vector2.ZERO, 0.0, CLOUD_LIGHT)
		for p in bank:
			_puff(p, 0, Vector2(0, 6), 0.0, CLOUD)
		for p in bank:
			if p[2] > 0:
				_puff(p, p[2], Vector2.ZERO, 0.0, Color.WHITE)
	if _page == "campo" and _seen("colina"):
		for i in 5:
			var a := _time * (0.5 + i * 0.07) + i * 1.9
			var at := _spot("colina", Vector2(0.5, -0.2)) + Vector2(cos(a) * (50.0 + i * 13.0), sin(a) * 18.0 - i * 5.0)
			_sprite(CROW, 4, int(_time * 7.0) + i, at + offset, sin(a) > 0.0)


func _puff(p: Array, frame: int, offset: Vector2, grow: float, tint: Color) -> void:
	var drift := Vector2(sin(_time * 0.5 + p[1]) * 3.0, cos(_time * 0.4 + p[1]) * 2.0).snapped(Vector2(2, 2))
	var box := Rect2(p[0] + drift + offset - Vector2(44, 44), Vector2(88, 88)).grow(grow)
	_land.draw_texture_rect_region(PUFF, box, Rect2(frame * 44, 0, 44, 44), tint)


func _spot(id: String, at: Vector2) -> Vector2:
	var rect := room_rect(id)
	return (rect.position + rect.size * at).snapped(Vector2(2, 2))


# Fotograma de una tira, con los pies en `foot`.
func _sprite(sheet: Texture2D, frames: int, frame: int, foot: Vector2, flip := false) -> void:
	var size := Vector2(sheet.get_width() / float(frames), sheet.get_height())
	var box := Rect2((foot - Vector2(size.x, size.y * 2.0)).snapped(Vector2(2, 2)), size * 2.0)
	if flip:
		box.size.x = -box.size.x
	_land.draw_texture_rect_region(sheet, box, Rect2(Vector2(posmod(frame, frames) * size.x, 0), size))


# ------------------------------------------------------------------- letreros
func _draw_signs() -> void:
	var many := _pages().size() > 1
	_plaque(("◄  %s  ►" if many else "%s") % ZONES[_page]["title"].to_upper(), Vector2(640, 62), 24, GOLD)
	if many:
		_plaque("OTRA ZONA  [FLECHAS / LB RB]", Vector2(640, 666), 16, CREAM)
	if OS.is_debug_build():
		_plaque("PRUEBA: 1 Campo  2 Bosque  3 Forjas  4 Cumbres", Vector2(300, 666), 16, CLOUD_LIGHT)
	_plaque("RECUERDOS  [R/Y]", Vector2(880, 666), 16, GOLD)
	_plaque("CERRAR  [M/B]", Vector2(1060, 666), 16, CREAM)
	for id in _ids():
		if not _seen(id):
			continue
		for exit in Rooms.ROOMS[id]["exits"]:
			var to: String = exit["to"]
			if to != "" and _zone(to) != _page:
				_way_out(id, exit)
			elif to != "" and not _seen(to) and _known(exit):
				var at := room_rect(to).get_center() + Vector2(-8, 14)
				_text("?", at, 40, CLOUD_INK)
	for id in _ids():
		if _seen(id):
			var rect := room_rect(id)
			_plaque(Rooms.ROOMS[id]["title"], Vector2(rect.get_center().x, rect.end.y + 12), 16, GOLD if id == _room else CREAM)
	if _page == "campo" and _seen(Rooms.START):
		_plaque("La Torre", _spot(Rooms.START, Vector2(0.8, 0.02)), 16, CREAM)
	var lost: Dictionary = _world.get("lost", {})
	if not lost.is_empty() and _seen(lost["room"]) and _zone(lost["room"]) == _page:
		var bob := 2.0 * roundf(sin(_time * 4.0))
		var at := _spot(lost["room"], Vector2(0.82, 0.62)) + Vector2(0, bob)
		_canvas.draw_texture_rect(PURSE, Rect2(at - Vector2(18, 36), Vector2(36, 36)), false)
	if _zone(_room) == _page:
		_draw_player()


# ------------------------------------------------------------------ recuerdos
func _draw_memories() -> void:
	var flags: Dictionary = _world.get("flags", {})
	_plaque("RECUERDOS", Vector2(640, 62), 24, GOLD)
	_plaque("MAPA  [R/Y]", Vector2(900, 666), 16, GOLD)
	_plaque("CERRAR  [M/B]", Vector2(1060, 666), 16, CREAM)
	Relics.draw_banner(_canvas, Vector2(190, 128), 3.0, flags)
	var found := Relics.found(flags)
	_text(Relics.BANNER, Vector2(490, 156), 24, INK)
	var lines := "Rasgada en tres. Tobei dice que nadie llega hasta el Portaestandarte sin ella."
	var state := "%d de %d trozos" % [found, Relics.PIECES.size()]
	if flags.has("bandera"):
		lines = "%s %s\n\n%s" % [Relics.ORDER[0][1], Relics.ORDER[1][1], Relics.ORDER[2][1]]
		state = "Cosida en el Santuario del Juramento"
	elif found == Relics.PIECES.size():
		lines = "Los tres trozos están juntos. Falta armarla en el mástil del Santuario del Juramento."
	_text(state, Vector2(490, 184), 16, Color(0.55, 0.16, 0.14))
	_canvas.draw_multiline_string(THEME.default_font, Vector2(490, 226), lines, HORIZONTAL_ALIGNMENT_LEFT, 580, 20, -1, INK)
	# Huecos de los objetos de las demas zonas.
	for i in Relics.TO_COME.size():
		var box := Rect2(190 + i * 310, 470, 280, 110)
		_canvas.draw_rect(box, Color(INK, 0.12))
		_canvas.draw_rect(box, CLOUD_INK, false, 2.0)
		_text("?", box.position + Vector2(28, 74), 48, CLOUD_INK)
		_canvas.draw_multiline_string(THEME.default_font, box.position + Vector2(80, 50), ZONES[Relics.TO_COME[i]]["title"], HORIZONTAL_ALIGNMENT_LEFT, 190, 16, -1, INK)


# Camino que se sale del pergamino hacia otra zona.
func _way_out(id: String, exit: Dictionary) -> void:
	var out := -Rooms.inward(exit["side"])
	var to: String = ZONES[_zone(exit["to"])]["title"] if _seen(exit["to"]) else "???"
	var w := THEME.default_font.get_string_size(to, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x
	var at := _door(id, exit) + out * (30.0 + absf(out.x) * w * 0.5)
	_plaque(to, at.clamp(PAPER.position + Vector2(w * 0.5 + 20, 20), PAPER.end - Vector2(w * 0.5 + 20, 20)), 16, CLOUD_LIGHT)


func _draw_player() -> void:
	var foot := _spot(_room, _at.clamp(Vector2(0.1, 0.3), Vector2(0.9, 0.9)))
	# Aro a los pies que late, para encontrarse de un vistazo.
	var beat := fmod(_time, 1.2) / 1.2
	var ring := PackedVector2Array()
	for i in 25:
		ring.append((foot + Vector2.from_angle(i * TAU / 24.0) * Vector2(18, 8) * (0.7 + beat)).snapped(Vector2(2, 2)))
	_canvas.draw_polyline(ring, Color(1.0, 0.9, 0.55, 1.0 - beat), 2.0)
	var frame := int(_time * 2.5) % 2
	_canvas.draw_texture_rect_region(MARKER, Rect2(foot - Vector2(26, 58), Vector2(52, 64)), Rect2(frame * 26, 0, 26, 32))


# Tablilla oscura con remates dorados, centrada en `center`.
func _plaque(text: String, center: Vector2, font_size: int, color: Color) -> void:
	var font := THEME.default_font
	var w := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	var box := Rect2((center - Vector2(w * 0.5 + 10, font_size * 0.5 + 3)).snapped(Vector2(2, 2)), Vector2(snappedf(w + 20, 2.0), font_size + 6))
	_canvas.draw_rect(box.grow_individual(2, -2, 2, -2), INK)
	_canvas.draw_rect(box, INK)
	_canvas.draw_rect(Rect2(box.position + Vector2(2, 2), Vector2(box.size.x - 4, 2)), Color(0.36, 0.22, 0.22))
	for x in [box.position.x - 2, box.end.x - 2]:
		_canvas.draw_rect(Rect2(x, box.get_center().y - 4, 4, 8), GOLD)
	_text(text, Vector2(box.get_center().x - w * 0.5, box.end.y - font_size * 0.32).round(), font_size, color)


func _text(text: String, at: Vector2, font_size: int, color: Color) -> void:
	_canvas.draw_string(THEME.default_font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, color)
