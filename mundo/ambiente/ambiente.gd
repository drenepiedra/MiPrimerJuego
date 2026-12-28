@tool
extends Node2D

# Lo que da color y profundidad a una sala: arbustos que la enmarcan, campos de
# flores, plumeros, rayos de luz y siluetas por delante de la camara. Los colores y
# las plantas salen del suelo de la sala (estilos.gd). Cada sala lleva uno para verlo
# en la vista 2D; en la partida lo crea overworld.gd, y en la torre, torre/main.gd.
# Dibujos: tools/make_ambience_props.gd.

const Rooms := preload("res://mundo/datos/rooms.gd")
const GroundPlan := preload("res://mundo/datos/ground_plan.gd")
const Estilos := preload("res://mundo/ambiente/estilos.gd")
const WATER := preload("res://mundo/ambiente/agua.gdshader")
const FEET := 24.0
const BELOW := 72.0
const FRONT := 9        # por delante de los personajes
const PARALLAX := 0.12  # las siluetas corren un poco mas que el suelo
const TOWER := "torre"
# La torre no tiene ficha de sala: solo se visten sus muros.
const TOWER_ROOM := {"size": Vector2(1280, 720), "exits": [{"side": "n", "at": 640.0}, {"side": "s", "at": 640.0}]}

@export var sala := "trincheras":
	set(value):
		sala = value
		if is_inside_tree():
			_build()

var suelo := ""  # vacio: el de la sala
var obstacles: Array = []

var _room: Dictionary
var _look: Dictionary
var _bushes: Texture2D
var _flowers: Texture2D
var _plumes: Texture2D
var _swaying: Array = []  # [sprite, fotogramas, por segundo, desfase, primero]
var _beams: Array = []
var _shades: Node2D
var _time := 0.0
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	_build()


func _build() -> void:
	for child in get_children():
		child.queue_free()
	_swaying.clear()
	_beams.clear()
	if sala != TOWER and not Rooms.ROOMS.has(sala):
		return
	_room = TOWER_ROOM if sala == TOWER else Rooms.ROOMS[sala]
	var ground: String = suelo if suelo != "" else _room.get("ground", Estilos.DEFAULT)
	_look = Estilos.of(ground)
	_bushes = Estilos.sheet(ground, "arbustos")
	_flowers = Estilos.sheet(ground, "flores")
	_plumes = Estilos.sheet(ground, "plumeros")
	_rng.seed = sala.hash()
	y_sort_enabled = true
	if Engine.is_editor_hint() and sala != TOWER:
		_preview_ground(ground)
	_frame_room()
	if sala != TOWER:
		_grow_fields()
	_light_beams()
	_foreground(Estilos.sheet(ground, "siluetas"))


# En el juego el suelo y el agua los pone overworld.gd; en el editor, esto.
func _preview_ground(style: String) -> void:
	for pit: Rect2 in _room.get("pits", []):
		var pool := water(pit.grow(18.0), style)
		pool.z_index = -23
		add_child(pool)
	var ground := Sprite2D.new()
	ground.texture = load("res://assets/world/grounds/%s.png" % sala)
	ground.centered = false
	ground.scale = Vector2(2, 2)
	ground.z_index = -20
	add_child(ground)


# Agua (o lava, en el editor) del color de ese suelo.
static func water(area: Rect2, style: String) -> ColorRect:
	var pool := ColorRect.new()
	pool.position = area.position
	pool.size = area.size
	pool.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pool.material = ShaderMaterial.new()
	pool.material.shader = WATER
	pool.material.set_shader_parameter("size", area.size)
	var tones: Array = Estilos.of(style)["water"]
	for i in 4:
		pool.material.set_shader_parameter(["deep", "mid", "light", "spark"][i], tones[i])
	return pool


func _piece(tex: Texture2D, cols: int, rows: int, row: int, at: Vector2, fps: float, z := 0) -> void:
	var s := Sprite2D.new()
	s.texture = tex
	s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	s.hframes = cols
	s.vframes = rows
	s.frame = row * cols
	s.flip_h = _rng.randf() < 0.5
	s.position = at.round() - Vector2(0, FEET)
	s.offset = Vector2(0, FEET - tex.get_height() * 0.5 / rows + 4.0)
	s.z_index = z
	add_child(s)
	_swaying.append([s, cols, fps, at.x * 0.006 + at.y * 0.003, row * cols])


func _bush(at: Vector2, z := 0) -> void:
	if not _in_hole(at):
		_piece(_bushes, 2, 3, _rng.randi() % 3, at + Vector2(_rng.randf_range(-9, 9), _rng.randf_range(-7, 7)), 1.6, z)


# Los barrancos que llegan al borde se quedan abiertos.
func _in_hole(at: Vector2) -> bool:
	var inside := at.clamp(Vector2.ZERO, _room["size"])
	return _room.get("pits", []).any(func(r: Rect2) -> bool: return r.grow(20.0).has_point(inside))


func _open_at(side: String, along: float) -> bool:
	return _room["exits"].any(func(exit: Dictionary) -> bool:
		return exit["side"] == side and absf(exit["at"] - along) < Rooms.EXIT_WIDTH * 0.5 + 52.0)


# Muro de plantas por los cuatro lados, abierto en cada salida.
func _frame_room() -> void:
	var size: Vector2 = _room["size"]
	# En la torre no hay tierra de mas por abajo: las de delante se asoman menos.
	var low := 36.0 if sala != TOWER else 14.0
	var x := -10.0
	while x < size.x + 40.0:
		if not _open_at("n", x):
			_bush(Vector2(x, 24))
			_bush(Vector2(x + 34, 58))
		if not _open_at("s", x):
			for row in [0.0, 42.0, 82.0]:
				_bush(Vector2(x + (34.0 if row == 42.0 else 0.0), size.y + low + row), FRONT)
		x += 72.0
	var y := 96.0
	while y < size.y + 20.0:
		if not _open_at("w", y - 30.0):
			_bush(Vector2(-4, y))
		if not _open_at("e", y - 30.0):
			_bush(Vector2(size.x + 4, y))
		y += 42.0


func _free(at: Vector2) -> bool:
	var size: Vector2 = _room["size"]
	if not Rect2(70, 84, size.x - 140, size.y - 130).has_point(at) or GroundPlan.path_distance(sala, at) < 16.0 \
			or GroundPlan.hole_distance(sala, at) < 30.0 or Rooms.ZoneRooms.on_ice(_room, at):
		return false
	for spot: Vector2 in _room.get("traps", []) + _room.get("webs", []) + _room.get("vents", []):
		if at.distance_to(spot) < 54.0:
			return false
	return not _room["props"].any(func(p: Array) -> bool: return p[0] == "campfire" and at.distance_to(Vector2(p[1], p[2])) < 92.0) \
			and not obstacles.any(func(r: Rect2) -> bool: return r.grow(16.0).has_point(at))


# Campos apretados en vez de matas sueltas: el color se ve como una mancha.
func _grow_fields() -> void:
	var size: Vector2 = _room["size"]
	var share := size.x * size.y / 1800000.0  # las cuentas de estilos.gd son para 2000x900
	var drifts := ceili(_look["drifts"] * share)
	for drift in drifts:
		var mid := Vector2((drift + 0.5) / drifts * size.x, _rng.randf_range(90, size.y - 60))
		# La mitad se pega a los muros, donde no estorban para pelear.
		if drift % 2 == 0:
			mid.y = 120.0 if drift % 4 == 0 else size.y - 80.0
		for i in _rng.randi_range(9, 15):
			var at := mid + Vector2.from_angle(_rng.randf() * TAU) * Vector2(120, 48) * sqrt(_rng.randf())
			if _free(at):
				_piece(_flowers, 4, 3, [0, 0, 1, 2][_rng.randi() % 4], at, 3.0)
	for i in ceili(_look["tufts"] * share):
		var at := Vector2(_rng.randf_range(80, size.x - 80), _rng.randf_range(100, size.y - 50))
		for k in 2:
			var spot := at + Vector2(k * 34, _rng.randf_range(-8, 8))
			if _free(spot):
				_piece(_plumes, 4, 3, _rng.randi() % 3, spot, 2.4)


func _light_beams() -> void:
	var size: Vector2 = _room["size"]
	var add := CanvasItemMaterial.new()
	add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	var count := ceili(size.x / 400.0)
	for i in count:
		var x := (i + 0.35) / count * size.x
		for band in 2:
			var wide := 170.0 - band * 90.0
			var beam := Polygon2D.new()
			beam.polygon = PackedVector2Array([Vector2(x + band * 30, -10), Vector2(x + band * 30 + wide, -10), Vector2(x + band * 30 + wide - 330, 640), Vector2(x + band * 30 - 330, 640)])
			var top: Color = _look["beam"]
			beam.vertex_colors = PackedColorArray([top, top, Color(top, 0.0), Color(top, 0.0)])
			beam.material = add
			beam.z_index = 7
			add_child(beam)
			_beams.append(beam)


func _foreground(tex: Texture2D) -> void:
	var size: Vector2 = _room["size"]
	_shades = Node2D.new()
	_shades.z_index = FRONT + 2
	add_child(_shades)
	var strip := TextureRect.new()
	strip.texture = tex
	strip.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	strip.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	strip.stretch_mode = TextureRect.STRETCH_TILE
	strip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	strip.position = Vector2(-300, size.y + (BELOW if sala != TOWER else 0.0) - 66)
	strip.size = Vector2(size.x + 600, tex.get_height())
	_shades.add_child(strip)


func _process(delta: float) -> void:
	_time += delta
	for s in _swaying:
		s[0].frame = s[4] + int((_time + s[3]) * s[2]) % s[1]
	for i in _beams.size():
		_beams[i].modulate.a = 0.8 + 0.2 * sin(_time * 0.7 + i * 1.3)
	if not Engine.is_editor_hint() and _shades:
		var size: Vector2 = _room["size"]
		var view := get_viewport().get_camera_2d()
		if view:
			_shades.position.x = roundf((size.x * 0.5 - view.get_screen_center_position().x) * PARALLAX)
