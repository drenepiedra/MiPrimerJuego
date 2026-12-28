@tool
extends Node2D

# Lo que da color y profundidad a la sala de los lirios: arbustos que la enmarcan,
# campos de flores, plumeros, rayos de luna y siluetas por delante de la camara.
# Abre ambiente.tscn en el editor para verla. Dibujos: tools/make_lily_props.gd.

const Rooms := preload("res://mundo/datos/rooms.gd")
const GroundPlan := preload("res://mundo/datos/ground_plan.gd")
const BUSHES := preload("res://mundo/trincheras/dibujos/arbustos.png")
const LILIES := preload("res://mundo/trincheras/dibujos/lirios.png")
const PLUMES := preload("res://mundo/trincheras/dibujos/plumeros.png")
const SHADES := preload("res://mundo/trincheras/dibujos/siluetas.png")
const WATER := preload("res://mundo/trincheras/agua.gdshader")
const FEET := 24.0
const BELOW := 72.0
const FRONT := 9        # por delante de los personajes
const DRIFTS := 15      # campos de flores
const PARALLAX := 0.12  # las siluetas corren un poco mas que el suelo

@export var sala := "trincheras":
	set(value):
		sala = value
		if is_inside_tree():
			_build()

var obstacles: Array = []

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
	if not Rooms.ROOMS.has(sala):
		return
	_rng.seed = sala.hash()
	y_sort_enabled = true
	if Engine.is_editor_hint():
		_preview_ground()
	_frame_room()
	_grow_fields()
	_moonlight()
	_foreground()


# En el juego el suelo y el agua los pone overworld.gd; en el editor, esto.
func _preview_ground() -> void:
	for pit: Rect2 in Rooms.ROOMS[sala].get("pits", []):
		var water := ColorRect.new()
		water.position = pit.position - Vector2(18, 18)
		water.size = pit.size + Vector2(36, 36)
		water.z_index = -23
		water.material = ShaderMaterial.new()
		water.material.shader = WATER
		water.material.set_shader_parameter("size", water.size)
		add_child(water)
	var ground := Sprite2D.new()
	ground.texture = load("res://assets/world/grounds/%s.png" % sala)
	ground.centered = false
	ground.scale = Vector2(2, 2)
	ground.z_index = -20
	add_child(ground)


func _piece(tex: Texture2D, cols: int, rows: int, row: int, at: Vector2, fps: float, z := 0) -> Sprite2D:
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
	return s


func _bush(at: Vector2, z := 0) -> void:
	_piece(BUSHES, 2, 3, _rng.randi() % 3, at + Vector2(_rng.randf_range(-9, 9), _rng.randf_range(-7, 7)), 1.6, z)


func _open_at(side: String, along: float) -> bool:
	for exit in Rooms.ROOMS[sala]["exits"]:
		if exit["side"] == side and absf(exit["at"] - along) < Rooms.EXIT_WIDTH * 0.5 + 52.0:
			return true
	return false


# Muro de flores por los cuatro lados, abierto en cada salida.
func _frame_room() -> void:
	var size: Vector2 = Rooms.ROOMS[sala]["size"]
	var x := -10.0
	while x < size.x + 40.0:
		if not _open_at("n", x):
			_bush(Vector2(x, 24))
			_bush(Vector2(x + 34, 58))
		if not _open_at("s", x):
			_bush(Vector2(x, size.y + 36), FRONT)
			_bush(Vector2(x + 34, size.y + 78), FRONT)
			_bush(Vector2(x, size.y + 118), FRONT)
		x += 72.0
	var y := 96.0
	while y < size.y + 20.0:
		if not _open_at("w", y - 30.0):
			_bush(Vector2(-4, y))
		if not _open_at("e", y - 30.0):
			_bush(Vector2(size.x + 4, y))
		y += 42.0


func _free(at: Vector2) -> bool:
	var size: Vector2 = Rooms.ROOMS[sala]["size"]
	return Rect2(70, 84, size.x - 140, size.y - 130).has_point(at) \
			and GroundPlan.path_distance(sala, at) > 16.0 and GroundPlan.hole_distance(sala, at) > 30.0 \
			and not Rooms.ROOMS[sala]["props"].any(func(p: Array) -> bool: return p[0] == "campfire" and at.distance_to(Vector2(p[1], p[2])) < 92.0) \
			and not obstacles.any(func(r: Rect2) -> bool: return r.grow(16.0).has_point(at))


# Campos apretados en vez de matas sueltas: el rojo se ve como una mancha.
func _grow_fields() -> void:
	var size: Vector2 = Rooms.ROOMS[sala]["size"]
	for drift in DRIFTS:
		var mid := Vector2((drift + 0.5) / DRIFTS * size.x, _rng.randf_range(90, size.y - 60))
		# La mitad se pega a los muros, donde no estorban para pelear.
		if drift % 2 == 0:
			mid.y = 120.0 if drift % 4 == 0 else size.y - 80.0
		for i in _rng.randi_range(9, 15):
			var at := mid + Vector2.from_angle(_rng.randf() * TAU) * Vector2(120, 48) * sqrt(_rng.randf())
			if _free(at):
				_piece(LILIES, 4, 3, [0, 0, 1, 2][_rng.randi() % 4], at, 3.0)
	for i in 26:
		var at := Vector2(_rng.randf_range(80, size.x - 80), _rng.randf_range(100, size.y - 50))
		for k in 2:
			var spot := at + Vector2(k * 34, _rng.randf_range(-8, 8))
			if _free(spot):
				_piece(PLUMES, 4, 3, _rng.randi() % 3, spot, 2.4)


func _moonlight() -> void:
	var size: Vector2 = Rooms.ROOMS[sala]["size"]
	var add := CanvasItemMaterial.new()
	add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	for i in 5:
		var x := (i + 0.35) / 5.0 * size.x
		for band in 2:
			var wide := 170.0 - band * 90.0
			var beam := Polygon2D.new()
			beam.polygon = PackedVector2Array([Vector2(x + band * 30, -10), Vector2(x + band * 30 + wide, -10), Vector2(x + band * 30 + wide - 330, 640), Vector2(x + band * 30 - 330, 640)])
			var top := Color(0.42, 0.56, 1.0, 0.13)
			beam.vertex_colors = PackedColorArray([top, top, Color(top, 0.0), Color(top, 0.0)])
			beam.material = add
			beam.z_index = 7
			add_child(beam)
			_beams.append(beam)


func _foreground() -> void:
	var size: Vector2 = Rooms.ROOMS[sala]["size"]
	_shades = Node2D.new()
	_shades.z_index = FRONT + 2
	add_child(_shades)
	var strip := TextureRect.new()
	strip.texture = SHADES
	strip.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	strip.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	strip.stretch_mode = TextureRect.STRETCH_TILE
	strip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	strip.position = Vector2(-300, size.y + BELOW - 66)
	strip.size = Vector2(size.x + 600, SHADES.get_height())
	_shades.add_child(strip)


func _process(delta: float) -> void:
	_time += delta
	for s in _swaying:
		s[0].frame = s[4] + int((_time + s[3]) * s[2]) % s[1]
	for i in _beams.size():
		_beams[i].modulate.a = 0.8 + 0.2 * sin(_time * 0.7 + i * 1.3)
	if not Engine.is_editor_hint() and _shades:
		var size: Vector2 = Rooms.ROOMS[sala]["size"]
		var view := get_viewport().get_camera_2d()
		if view:
			_shades.position.x = roundf((size.x * 0.5 - view.get_screen_center_position().x) * PARALLAX)
