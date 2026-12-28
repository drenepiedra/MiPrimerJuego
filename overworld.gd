extends "res://main.gd"

# El mundo fuera de la torre: salas conectadas (rooms.gd) con camara, santuarios,
# vecinos, secretos, el Garfio y el Portaestandarte. Aprovecha de main.gd la
# tienda, las monedas, el marcador de objetivo y los textos.
#
# Lo que se lleva hecho va en "world_data", dentro de la partida guardada:
#   shrine: sala donde se reaparece   visited: salas del mapa
#   flags: puertas, jefes y secretos  lost: monedas que se cayeron al morir
#   cleared: salas ya limpiadas, que no se vuelven a cerrar

const Rooms := preload("res://rooms.gd")
const Texts := preload("res://world_texts.gd")
const FIELD_ENEMY := preload("res://field_enemy.tscn")
const ZONE_ENEMY := preload("res://zone_enemy.tscn")
const ZoneTexts := preload("res://zone_texts.gd")
const Scenery := preload("res://zone_scenery.gd")
const Web := preload("res://web.gd")
const FireVent := preload("res://fire_vent.gd")
const SpearTrap := preload("res://spear_trap.gd")
const CrackedWall := preload("res://cracked_wall.gd")
const Relics := preload("res://relics.gd")
const BannerPuzzle := preload("res://banner_puzzle.gd")
const Dialogue := preload("res://dialogue.gd")
const MapScreen := preload("res://map_screen.gd")
const CircleButton := preload("res://circle_button.gd")
const GroundPlan := preload("res://ground_plan.gd")
const GROUND_PATH := "res://assets/world/grounds/%s.png"  # uno por sala (tools/make_room_grounds.gd)
const BANKS := {"field": preload("res://assets/world/bank.png"), "village": preload("res://assets/world/bank_village.png")}
const RIMS := {"field": preload("res://assets/world/rim.png"), "village": preload("res://assets/world/rim_village.png")}
const ABYSS_TEX := preload("res://assets/world/abyss.png")
const PIT_RIM_TEX := preload("res://assets/world/rim_pit.png")
const WISP_TEX := preload("res://assets/world/wisp.png")
const CHAIN_TEX := preload("res://assets/world/chain.png")
const NPC_TEX := {
	"hana": preload("res://assets/characters/aldea/hana.png"),
	"tobei": preload("res://assets/characters/aldea/tobei.png"),
}
const NPC_FRAMES := 12
# Jefes del mundo, uno por zona. "gives" es la marca que deja lo que enseña:
# el Garfio, o una de las habilidades de player.gd. "seen": ya dijo su frase.
const DEFAULT_BOSS := "portaestandarte"
const BOSSES := {
	"portaestandarte": {"scene": preload("res://portaestandarte.tscn"), "gives": "garfio", "seen": "jefe_visto",
		"intro": Texts.BOSS_INTRO, "memory": Texts.MEMORY, "rage": "¡LA BANDERA NO CAE!", "rage_color": Color(1.0, 0.62, 0.35), "fallen": "EL PORTAESTANDARTE DESCANSA"},
	"madre_seda": {"scene": preload("res://madre_seda.tscn"), "gives": "paso_sombra", "seen": "madre_vista",
		"intro": ZoneTexts.MOTHER_INTRO, "memory": ZoneTexts.MOTHER_MEMORY, "rage": "¡HIJOS MÍOS, DESPERTAD!", "rage_color": Color(1.0, 0.5, 0.5), "fallen": "LA MADRE DE SEDA SUELTA EL HILO"},
	"maestro_yunque": {"scene": preload("res://maestro_yunque.tscn"), "gives": "hoja_ardiente", "seen": "maestro_visto",
		"intro": ZoneTexts.MASTER_INTRO, "memory": ZoneTexts.MASTER_MEMORY, "rage": "¡EL HORNO RUGE!", "rage_color": Color(1.0, 0.62, 0.35), "fallen": "EL YUNQUE CALLA"},
	"dama_nieve": {"scene": preload("res://dama_nieve.tscn"), "gives": "aliento_helado", "seen": "dama_vista",
		"intro": ZoneTexts.LADY_INTRO, "memory": ZoneTexts.LADY_MEMORY, "rage": "¡LA VENTISCA DESPIERTA!", "rage_color": Color(0.6, 0.82, 1.0), "fallen": "LA NIEVE DEJA DE CAER"},
}
const SMOKE_TEX := preload("res://assets/world/smoke.png")
const PLANTS_TEX := preload("res://assets/world/plants.png")
# Filas de plants.png que crecen en cada suelo; repetida = mas frecuente.
const PLANTS := {"village": [0, 0, 0, 1, 1, 5], "field": [2, 2, 2, 3, 3, 4]}
# Escenario: hoja, fotogramas (y filas), si se anima, base solida (ancho y alto a la altura
# de los pies; cero = se pisa), si para disparos, color de su luz y de donde sale humo.
# Todos se aclaran cuando el jugador pasa por detras (see_through.gd).
const PROPS := {
	"house_a": {"tex": preload("res://assets/world/house_a.png"), "frames": 6, "fps": 5.0, "base": Vector2(216, 84), "cover": true, "glow": Color(1.0, 0.6, 0.28, 0.42), "glow_at": Vector2(0, -40), "glow_size": 7.0, "smoke": Vector2(78, -236)},
	"house_b": {"tex": preload("res://assets/world/house_b.png"), "frames": 6, "fps": 5.0, "base": Vector2(216, 84), "cover": true, "glow": Color(1.0, 0.6, 0.28, 0.42), "glow_at": Vector2(0, -40), "glow_size": 7.0},
	"house_c": {"tex": preload("res://assets/world/house_c.png"), "frames": 6, "fps": 5.0, "base": Vector2(216, 84), "cover": true, "glow": Color(1.0, 0.6, 0.28, 0.42), "glow_at": Vector2(0, -40), "glow_size": 7.0, "smoke": Vector2(-70, -236)},
	"well": {"tex": preload("res://assets/world/well.png"), "base": Vector2(80, 36), "cover": true},
	"lantern": {"tex": preload("res://assets/world/lantern.png"), "frames": 8, "fps": 9.0, "base": Vector2(38, 16), "glow": Color(1.0, 0.62, 0.28, 0.6), "glow_at": Vector2(0, -36), "glow_size": 4.0},
	"paper_lanterns": {"tex": preload("res://assets/world/paper_lanterns.png"), "frames": 8, "fps": 6.0, "glow": Color(1.0, 0.55, 0.26, 0.45), "glow_at": Vector2(0, -60), "glow_size": 5.0},
	"stall": {"tex": preload("res://assets/world/stall.png"), "frames": 6, "fps": 6.0, "base": Vector2(130, 34), "cover": true, "glow": Color(1.0, 0.55, 0.26, 0.45), "glow_at": Vector2(0, -44), "glow_size": 4.4},
	"maple": {"tex": preload("res://assets/world/maple.png"), "frames": 6, "fps": 5.0, "base": Vector2(34, 18)},
	"fence": {"tex": preload("res://assets/world/fence.png"), "base": Vector2(104, 14)},
	"cat": {"tex": preload("res://assets/characters/aldea/gata.png"), "frames": 12, "fps": 6.0},
	"campfire": {"tex": preload("res://assets/world/campfire.png"), "frames": 6, "fps": 11.0, "base": Vector2(44, 18), "glow": Color(1.0, 0.45, 0.18, 0.7), "glow_at": Vector2(0, -22), "glow_size": 4.6},
	"palisade": {"tex": preload("res://assets/world/palisade.png"), "base": Vector2(96, 24), "cover": true},
	"barricade": {"tex": preload("res://assets/world/barricade.png"), "base": Vector2(116, 28), "cover": true},
	"cart": {"tex": preload("res://assets/world/cart.png"), "base": Vector2(112, 40), "cover": true},
	"dead_tree": {"tex": preload("res://assets/world/dead_tree.png"), "base": Vector2(26, 16)},
	"banner_red": {"tex": preload("res://assets/world/banner_red.png"), "frames": 8, "fps": 8.0},
	"banner_white": {"tex": preload("res://assets/world/banner_white.png"), "frames": 8, "fps": 8.0},
	"banner_blue": {"tex": preload("res://assets/world/banner_blue.png"), "frames": 8, "fps": 8.0},
	"weapons": {"tex": preload("res://assets/world/weapons.png"), "frames": 4},
	"grave": {"tex": preload("res://assets/world/grave.png"), "frames": 2, "base": Vector2(32, 14)},
	"sign": {"tex": preload("res://assets/world/sign.png"), "base": Vector2(20, 12)},
	"chest": {"tex": preload("res://assets/world/chest.png"), "frames": 2, "base": Vector2(40, 18)},
	"shrine": {"tex": preload("res://assets/world/shrine.png"), "frames": 8, "rows": 2, "fps": 8.0, "base": Vector2(120, 34), "glow": Color(0.3, 0.65, 1.0, 0.6), "glow_at": Vector2(0, -50), "glow_size": 5.4},
	"tower_gate": {"tex": preload("res://assets/world/tower_gate.png"), "frames": 8, "fps": 7.0, "base": Vector2(212, 70), "cover": true, "glow": Color(0.5, 0.28, 1.0, 0.6), "glow_at": Vector2(0, -60), "glow_size": 5.0},
	"mast": {"tex": preload("res://assets/relics/mastil.png")},
	"rag": {"tex": preload("res://assets/relics/jiron.png"), "frames": 6, "fps": 8.0, "glow": Color(1.0, 0.66, 0.3, 0.55), "glow_at": Vector2(0, -20), "glow_size": 3.4},
	"hook_post": {"tex": preload("res://assets/world/hook_post.png"), "base": Vector2(20, 12)},
}
const FEET := 24.0  # los pies quedan por debajo del origen de los personajes
const BANK := 48.0
const BELOW := 72.0  # tierra de mas por abajo, para que la barra del jefe no tape la pelea
const USE_RANGE := 90.0
const HOOK_MIN := 110.0
const HOOK_RANGE := 500.0
const Ambiente := preload("res://trincheras/ambiente.tscn")
const WATER_SHADER := preload("res://trincheras/agua.gdshader")
const Impacto := preload("res://trincheras/impacto.gd")
const HOOK_LAND := 52.0  # a que distancia del poste se queda
const COVERS := ["crate", "crate", "barricade", "cart"]

var room_id := ""
var room: Dictionary
var camera: Camera2D
var impact: Impacto

var _room_root: Node2D
var _animated: Array = []      # [sprite, fotogramas, por segundo, desfase, primer fotograma]
var _flames: Array = []        # [luz, opacidad, desfase]: parpadean
var _facing: Array[Sprite2D] = []  # vecinos que miran al jugador
var _usables: Array = []       # {at, label, action}
var _hooks: Array[Vector2] = []
var _killed := {}              # sala -> enemigos vencidos desde el ultimo descanso
var _seals: Dictionary = {}    # lado -> nodo que cierra esa salida
var _entry := ""               # lado por el que se entro: no se cierra al pelear
var _pointer: Control          # flechas hacia los ultimos enemigos
var _boss_fight := false
var _boss_id := ""
var _leaving_from := ""        # salida por la que se acaba de probar una puerta cerrada
var _prompt: Label
var _hook_mark: Sprite2D
var _chain: Node2D
var _hook_btn: CircleButton
var _column: Control
var _vignette: TextureRect
var _time := 0.0


func _ready() -> void:
	var arrive := str(GameState.travel.get("arrive", ""))
	_apply_start_data()
	var is_new := world_data.is_empty()
	var fresh := {"shrine": Rooms.START, "visited": [], "flags": {}, "lost": {}}
	for key in fresh:
		if not world_data.has(key):
			world_data[key] = fresh[key]
	if not world_data.has("cleared"):
		_credit_old_save()

	# Jugador, enemigos y escenario se tapan segun lo abajo que esten.
	world.y_sort_enabled = true
	player.reparent(world)
	camera = Camera2D.new()
	camera.position_smoothing_enabled = true
	camera.position_smoothing_speed = 7.0
	player.add_child(camera)
	camera.make_current()
	impact = Impacto.new()
	impact.camera = camera
	impact.player = player
	add_child(impact)

	_vignette = _add_vignette(0.6)
	_build_target_marker()
	_build_world_ui()
	player.health_changed.connect(hud.set_health)
	player.died.connect(_on_player_died)
	player.phoenix_used.connect(_on_phoenix_used)
	player.weapon_changed.connect(hud.set_weapon)
	hud.set_weapon(player.weapon)
	hud.add_action_bar(self, player)
	hud.set_coins(coins)

	var shrine := str(world_data["shrine"])
	if not Rooms.ROOMS.has(shrine):
		shrine = Rooms.START
	if arrive == "tower":
		_enter_room(Rooms.START, Rooms.ROOMS[Rooms.START]["tower"] + Vector2(0, 40))
	else:
		_enter_room(shrine, _shrine_spot(shrine))
	hud.fade_in(0.5)
	Audio.play_music()
	if is_new:
		_talk(Texts.INTRO)  # sobre negro: el fundido espera en pausa a que se cierre


func _shrine_spot(id: String) -> Vector2:
	return Rooms.ROOMS[id]["shrine"] + Vector2(0, 40)


func has_flag(flag: String) -> bool:
	return world_data["flags"].has(flag)


func set_flag(flag: String) -> void:
	world_data["flags"][flag] = true


# Partidas de antes de que las salas se cerraran: las zonas con el jefe vencido
# cuentan como limpias, y la del Portaestandarte, con su bandera ya cosida.
func _credit_old_save() -> void:
	world_data["cleared"] = []
	for id in Rooms.ROOMS:
		var home: Dictionary = Rooms.ROOMS[id]
		if home.has("boss") and has_flag(home.get("boss_id", DEFAULT_BOSS)):
			world_data["cleared"].append_array(_rooms_of(Rooms.ZoneRooms.zone_of(home)))
	if has_flag(DEFAULT_BOSS):
		for piece in Relics.PIECES:
			set_flag(piece)
		set_flag("bandera")


# Salas con enemigos de una zona.
func _rooms_of(zone: String) -> Array:
	return Rooms.ROOMS.keys().filter(func(id: String) -> bool:
		return Rooms.ROOMS[id].has("enemies") and Rooms.ZoneRooms.zone_of(Rooms.ROOMS[id]) == zone)


func save_data() -> Dictionary:
	var data := super()
	data["place"] = "world"
	return data


# ------------------------------------------------------------------ INTERFAZ
func _build_world_ui() -> void:
	_prompt = Label.new()
	_prompt.theme = THEME
	_prompt.z_index = 30
	_prompt.size = Vector2(320, 22)
	_prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_prompt.add_theme_font_size_override("font_size", 16)
	_prompt.add_theme_color_override("font_color", Color(1.0, 0.88, 0.6))
	_prompt.add_theme_color_override("font_outline_color", Color(0.05, 0.03, 0.06))
	_prompt.add_theme_constant_override("outline_size", 6)
	world.add_child(_prompt)

	_hook_mark = Sprite2D.new()
	_hook_mark.texture = preload("res://assets/world/hook.png")
	_hook_mark.scale = Vector2(2, 2)
	_hook_mark.rotation = PI * 0.5
	_hook_mark.z_index = 20
	world.add_child(_hook_mark)

	_chain = Node2D.new()
	_chain.z_index = 6
	_chain.draw.connect(_draw_chain)
	world.add_child(_chain)

	_pointer = Control.new()
	_pointer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_pointer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_pointer.draw.connect(_draw_pointer)
	hud.get_node("Root").add_child(_pointer)
	hud.get_node("Root").move_child(_pointer, hud.fade.get_index())

	# Los botones del mundo van a la izquierda, bajo la vida: a la derecha no caben mas.
	var column := HBoxContainer.new()
	_column = column
	column.position = Vector2(22, 144)
	column.add_theme_constant_override("separation", 6)
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.get_node("Root").add_child(column)
	hud.get_node("Root").move_child(column, hud.fade.get_index())
	column.add_child(_round_button("map", "M", "Mapa", open_map))
	_hook_btn = _round_button("hook", "", "Garfio: Espacio o RB", use_hook)
	column.add_child(_hook_btn)
	hud.controls_label.text = "WASD/stick mover  ·  Clic/A atacar  ·  Q/X arma  ·  Shift/L3 dash  ·  F/B hablar y usar  ·  M/Back mapa  ·  Espacio/RB garfio  ·  R/R3 poción  ·  T/Y tienda"


func _round_button(icon: String, key: String, hint: String, action: Callable) -> CircleButton:
	var btn := CircleButton.new()
	btn.icon_name = icon
	btn.key_hint = key
	btn.tooltip_text = hint
	btn.focus_mode = Control.FOCUS_NONE
	btn.pressed.connect(action)
	return btn


func _goal() -> String:
	if not has_flag("portaestandarte"):
		if has_flag("bandera"):
			return "Busca al Portaestandarte, al oeste del pozo de las lanzas"
		var found := Relics.found(world_data["flags"])
		if found == Relics.PIECES.size():
			return "Cose la Primera Bandera en el Santuario del Juramento"
		return "Busca los trozos de la Primera Bandera (%d de %d)" % [found, Relics.PIECES.size()]
	var zone := Rooms.ZoneRooms.zone_of(room)
	if zone == "bosque" and not has_flag("madre_seda"):
		return "Sigue el hilo hasta la Madre de Seda"
	if zone == "forjas" and not has_flag("maestro_yunque"):
		return "Busca al Maestro del Yunque"
	if zone == "cumbres" and not has_flag("dama_nieve"):
		return "Sube hasta la Dama de Nieve"
	if not has_flag("madre_seda"):
		return "Cruza el barranco, al este del Campo"
	if not has_flag("maestro_yunque"):
		return "Baja a las Forjas, al este de la aldea"
	if not has_flag("dama_nieve"):
		return "Derrite el hielo negro, al norte del Bosque"
	return "Sube a la torre"


# ------------------------------------------------------------------ SALAS
func _enter_room(id: String, at: Vector2) -> void:
	room_id = id
	room = Rooms.ROOMS[id]
	Arena.size = room["size"]
	_boss_fight = false
	_boss_id = room.get("boss_id", DEFAULT_BOSS) if room.has("boss") else ""
	_leaving_from = ""
	_entry = _nearest_side(at)
	boss_enemy = null
	hud.hide_boss()
	hud.hide_message()
	for group in ["enemies", "pickups", "projectiles", "hazards", "dash_ghosts", "fx"]:
		for node in get_tree().get_nodes_in_group(group):
			node.queue_free()
	if _room_root:
		_room_root.queue_free()
	_animated.clear()
	_flames.clear()
	_facing.clear()
	_usables.clear()
	_hooks.clear()
	_seals.clear()
	_obstacles.clear()

	_room_root = Node2D.new()
	_room_root.y_sort_enabled = true
	world.add_child(_room_root)
	_build_ground()
	_build_exits()
	_build_scenery()
	_place_cover()
	if _ground() == "lily":
		_build_ambience()
	else:
		_plant()
	_spawn_room_enemies()
	_build_lost_coins()
	if _is_village():
		_build_village_air()
	elif Scenery.AIR.has(_ground()):
		_build_zone_air()
	else:
		_build_embers()

	player.reset_for_floor(at)
	camera.limit_left = 0
	camera.limit_top = 0
	camera.limit_right = int(Arena.size.x)
	camera.limit_bottom = int(Arena.size.y + BELOW)
	camera.reset_smoothing()

	# Sala de muestra del estilo nuevo: golpes con peso y marcador recogido.
	impact.enabled = _ground() == "lily"
	hud.set_compact(impact.enabled)
	_column.visible = not impact.enabled
	_vignette.modulate.a = 0.3 if impact.enabled else 0.6

	hud.floor_label.text = room["title"]
	hud.set_health(player.health, player.max_health)
	_check_floor_clear()
	_hook_btn.visible = has_flag("garfio")
	if not id in world_data["visited"]:
		world_data["visited"].append(id)
		hud.show_message(room["title"].to_upper(), Color(1.0, 0.88, 0.66), 2.0)
	# Se guarda sin aviso; al cargar se vuelve al ultimo santuario.
	GameState.write_save(save_data())


func travel_through(exit: Dictionary) -> void:
	if transitioning:
		return
	transitioning = true
	player._invuln = 1.0  # que nada lo alcance durante el fundido
	var to: String = exit["to"]
	# Salir por el otro lado de un muro secreto tambien lo descubre.
	var back := Rooms.exit_of(to, room_id)
	if back.get("secret", false):
		set_flag(back["needs"])
	await hud.fade_out(0.18)
	_enter_room(to, Rooms.exit_point(to, back) + Rooms.inward(back["side"]) * 112.0)
	await hud.fade_in(0.22)
	transitioning = false


# --- Suelo, bordes y barrancos
func _tiled(tex: Texture2D, rect: Rect2, z: int, zoom := 2.0) -> TextureRect:
	var t := TextureRect.new()
	t.texture = tex
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE  # si no, no baja del tamaño del dibujo
	t.stretch_mode = TextureRect.STRETCH_TILE
	t.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	t.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	t.scale = Vector2(zoom, zoom)
	t.position = rect.position
	t.size = rect.size / zoom
	t.z_index = z
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_room_root.add_child(t)
	return t


# Canto roto a lo largo de un lado; "out" es hacia donde se deshace.
func _rim(from: Vector2, length: float, out: Vector2, z: int, tex: Texture2D) -> void:
	if length <= 0.0:
		return
	var t := _tiled(tex, Rect2(from, Vector2(length, 28)), z)
	t.rotation = out.angle() - PI * 0.5
	# Al girar, el origen pasa a otra esquina.
	match out:
		Vector2.UP:
			t.position.x += length
		Vector2.RIGHT:
			t.position.y += length


func _rim_around(rect: Rect2, z: int, tex: Texture2D) -> void:
	_rim(rect.position, rect.size.x, Vector2.UP, z, tex)
	_rim(Vector2(rect.position.x, rect.end.y), rect.size.x, Vector2.DOWN, z, tex)
	_rim(rect.position, rect.size.y, Vector2.LEFT, z, tex)
	_rim(Vector2(rect.end.x, rect.position.y), rect.size.y, Vector2.RIGHT, z, tex)


func _ground() -> String:
	return room.get("ground", "field")


func _is_village() -> bool:
	return _ground() == "village"


func _bank_tex() -> Texture2D:
	return Scenery.BANKS.get(_ground(), BANKS.get(_ground()))


func _rim_tex() -> Texture2D:
	return Scenery.RIMS.get(_ground(), RIMS.get(_ground()))


func _build_ground() -> void:
	var size := Arena.size
	_tiled(load(GROUND_PATH % room_id), Rect2(Vector2.ZERO, size + Vector2(0, BELOW)), -20)
	# Bordes de tierra, abiertos en cada salida.
	for side in ["n", "s", "w", "e"]:
		var across: bool = side in ["n", "s"]
		var total := size.x if across else size.y
		var gaps: Array = []
		for exit in room["exits"]:
			if exit["side"] == side and not _is_hidden(exit):
				gaps.append(exit["at"])
		var start := 0.0
		for gap in gaps + [INF]:
			var end: float = minf(total, gap - Rooms.EXIT_WIDTH * 0.5)
			_bank_piece(side, start, end)
			start = gap + Rooms.EXIT_WIDTH * 0.5
	for pit: Rect2 in room.get("pits", []):
		var area := pit.intersection(Rect2(Vector2.ZERO, size))
		if Scenery.PITS.has(_ground()):  # el hueco ya viene recortado en el suelo
			_open_pit(area.grow(18.0).intersection(Rect2(Vector2.ZERO, size)))
			_collider(pit, _room_root)
			_obstacles.append(pit)
			continue
		var dark := ColorRect.new()
		dark.color = Color8(7, 5, 12)
		dark.position = area.position - Vector2(8, 8)  # tapa las esquinas del canto
		dark.size = area.size + Vector2(16, 16)
		dark.z_index = -13
		_room_root.add_child(dark)
		_tiled(ABYSS_TEX, Rect2(area.position, Vector2(area.size.x, minf(area.size.y, 320.0))), -12)
		_rim_around(area, -14, PIT_RIM_TEX)
		_collider(pit, _room_root)
		_obstacles.append(pit)
	for wall: Rect2 in room.get("walls", []):
		_tiled(_bank_tex(), wall.grow(8), -10)
		_rim_around(wall, -10, _rim_tex())
		_solid(wall, true)


# Lo que se ve por el hueco que make_room_grounds.gd deja en el suelo.
func _open_pit(area: Rect2) -> void:
	var look: Array = Scenery.PITS[_ground()]
	var dark := ColorRect.new()
	dark.color = look[0]
	dark.position = area.position
	dark.size = area.size
	dark.z_index = -23
	_room_root.add_child(dark)
	if _ground() == "forge":
		_pour_lava(area)
	elif _ground() == "lily":
		dark.material = ShaderMaterial.new()
		dark.material.shader = WATER_SHADER
		dark.material.set_shader_parameter("size", area.size)
		_add_glow(area.get_center(), Color(0.2, 0.9, 0.85, 0.16), maxf(area.size.x, area.size.y) / 26.0, 1).reparent(_room_root, false)
	else:
		_tiled(ABYSS_TEX, Rect2(area.position, Vector2(area.size.x, minf(area.size.y, 320.0))), -22).modulate = look[1]


# Lava que corre, con luz en los bordes.
func _pour_lava(area: Rect2) -> void:
	var lava := _tiled(Scenery.LAVA_TEX, area, -22)
	lava.material = ShaderMaterial.new()
	lava.material.shader = Scenery.LAVA_SHADER
	var steps := maxi(1, int(maxf(area.size.x, area.size.y) / 190.0))
	for i in steps:
		var k := (i + 0.5) / steps
		var at := Vector2(lerpf(area.position.x, area.end.x, k), area.get_center().y) if area.size.x > area.size.y else Vector2(area.get_center().x, lerpf(area.position.y, area.end.y, k))
		var glow := _add_glow(at, Color(1.0, 0.42, 0.12, 0.32), minf(area.size.x, area.size.y) / 20.0 + 3.0, 1)
		glow.reparent(_room_root, false)
		_flames.append([glow, glow.modulate.a, at.x * 0.02 + at.y * 0.05])


# Flores, luna y siluetas de la sala de los lirios (trincheras/ambiente.tscn).
func _build_ambience() -> void:
	var ambience := Ambiente.instantiate()
	ambience.sala = room_id
	ambience.obstacles = _obstacles.duplicate()
	for usable in _usables:
		ambience.obstacles.append(Rect2(usable["at"], Vector2.ZERO).grow(30.0))
	_room_root.add_child(ambience)


func _bank_piece(side: String, start: float, end: float) -> void:
	var size := Arena.size
	var length := end - start
	match side:
		"n":
			_tiled(_bank_tex(), Rect2(start, 0, length, BANK), -10)
			_rim(Vector2(start, BANK), length, Vector2.DOWN, -10, _rim_tex())
		"s":
			_tiled(_bank_tex(), Rect2(start, size.y - BANK, length, BANK + BELOW), -10)
			_rim(Vector2(start, size.y - BANK), length, Vector2.UP, -10, _rim_tex())
		"w":
			_tiled(_bank_tex(), Rect2(0, start, BANK, length), -10)
			_rim(Vector2(BANK, start), length, Vector2.RIGHT, -10, _rim_tex())
		"e":
			_tiled(_bank_tex(), Rect2(size.x - BANK, start, BANK, length), -10)
			_rim(Vector2(size.x - BANK, start), length, Vector2.LEFT, -10, _rim_tex())


func _solid(rect: Rect2, cover: bool) -> void:
	var body := _collider(rect, _room_root)
	if cover:
		body.collision_layer |= Projectile.CRATE_LAYER
	_obstacles.append(rect)


# --- Salidas
func _is_hidden(exit: Dictionary) -> bool:
	return exit.get("secret", false) and not has_flag(exit["needs"])


func _is_open(exit: Dictionary) -> bool:
	if _boss_fight or (is_locked() and exit["side"] != _entry):
		return false
	return not exit.has("needs") or has_flag(exit["needs"])


# Con enemigos y sin limpiar: solo se sale por donde se entro.
func is_locked() -> bool:
	return room.has("enemies") and not room_id in world_data["cleared"]


func _nearest_side(at: Vector2) -> String:
	var best := ""
	var best_dist := INF
	for exit in room["exits"]:
		var dist := at.distance_to(Rooms.exit_point(room_id, exit))
		if dist < best_dist:
			best_dist = dist
			best = exit["side"]
	return best


func _build_exits() -> void:
	for exit in room["exits"]:
		if _is_hidden(exit):
			var wall := CrackedWall.new()
			wall.position = Rooms.exit_point(room_id, exit) + Rooms.inward(exit["side"]) * 34.0
			_room_root.add_child(wall)
			wall.broken.connect(_on_wall_broken.bind(exit))
		elif not _is_open(exit):
			_seal(exit)


# Fuego azul de lado a lado: por ahi no se pasa.
func _seal(exit: Dictionary) -> void:
	if _seals.has(exit["side"]):
		return
	var root := Node2D.new()
	root.y_sort_enabled = true
	_room_root.add_child(root)
	_seals[exit["side"]] = root
	var inward := Rooms.inward(exit["side"])
	var center := Rooms.exit_point(room_id, exit) + inward * 30.0
	for i in 5:
		var flame := Sprite2D.new()
		flame.texture = WISP_TEX
		flame.hframes = 6
		flame.scale = Vector2(1.5, 1.5)
		flame.position = center + inward.orthogonal() * (i - 2) * 32.0
		root.add_child(flame)
		_animate(flame, 6, 11.0, i * 0.17)


func _open_seals() -> void:
	for exit in room["exits"]:
		if _seals.has(exit["side"]) and _is_open(exit):
			_seals[exit["side"]].queue_free()
			_seals.erase(exit["side"])


func _on_wall_broken(exit: Dictionary) -> void:
	set_flag(exit["needs"])
	hud.show_message("UN PASO OCULTO", Color(0.7, 0.88, 1.0), 1.6)
	# El hueco se ve ya, sin salir de la sala.
	var at := Rooms.exit_point(room_id, exit) + Vector2(0, -Rooms.EXIT_WIDTH * 0.5)
	var gap := AtlasTexture.new()
	gap.atlas = load(GROUND_PATH % room_id)
	gap.region = Rect2(at * 0.5, Vector2(BANK + 28, Rooms.EXIT_WIDTH) * 0.5)
	_tiled(gap, Rect2(at, Vector2(BANK + 28, Rooms.EXIT_WIDTH)), -9)
	if not _is_open(exit):
		_seal(exit)
	GameState.write_save(save_data())


func _check_exits() -> void:
	var near := ""
	for exit in room["exits"]:
		if _is_hidden(exit):
			continue
		var off: Vector2 = player.global_position - Rooms.exit_point(room_id, exit)
		var inward := Rooms.inward(exit["side"])
		if off.dot(inward) > 66.0 or absf(off.dot(inward.orthogonal())) > Rooms.EXIT_WIDTH * 0.5:
			continue
		if _is_open(exit):
			travel_through(exit)
			return
		near = exit["side"]
		if _leaving_from != near and not _boss_fight:
			hud.show_message("VENCE A TODOS PARA SEGUIR" if is_locked() else exit["shut"], Color(0.7, 0.88, 1.0), 1.8)
	_leaving_from = near


# --- Escenario
func _animate(s: Sprite2D, frames: int, fps: float, phase := 0.0, first := 0) -> void:
	_animated.append([s, frames, fps, phase, first])


static func prop_def(prop: String) -> Dictionary:
	return PROPS[prop] if PROPS.has(prop) else Scenery.PROPS[prop]


# at son los pies. Todo se ordena por la misma altura que los personajes.
func _prop(prop: String, at: Vector2, frame := 0, flip := false, solid := true) -> Sprite2D:
	var def: Dictionary = prop_def(prop)
	var s := Sprite2D.new()
	s.texture = def["tex"]
	s.hframes = def.get("frames", 1)
	s.vframes = def.get("rows", 1)
	s.frame = frame
	s.flip_h = flip
	s.position = at - Vector2(0, FEET)
	s.offset = Vector2(0, FEET - s.texture.get_height() * 0.5 / s.vframes + 4.0)
	_room_root.add_child(s)
	if def.has("fps"):
		_animate(s, s.hframes, def["fps"], fmod(at.x * 0.013, 1.0), frame)
	if def.has("glow"):
		var glow := _add_glow(def["glow_at"], def["glow"], def["glow_size"], 1)
		glow.reparent(s, false)
		_flames.append([glow, glow.modulate.a, at.x * 0.37])
	SeeThrough.attach(s)
	if def.has("smoke"):
		var smoke := Sprite2D.new()
		smoke.texture = SMOKE_TEX
		smoke.hframes = 8
		smoke.position = def["smoke"] * Vector2(-1.0 if flip else 1.0, 1.0)
		s.add_child(smoke)
		_animate(smoke, 8, 6.0, fmod(at.x * 0.021, 1.0))
	if solid and def.has("base"):
		var base: Vector2 = def["base"]
		# La colision de los personajes es mas alta que sus pies: se sube la base.
		_solid(Rect2(at - Vector2(base.x * 0.5, base.y), base), def.get("cover", false))
	return s


func _use(at: Vector2, label: String, action: Callable) -> void:
	_usables.append({"at": at, "label": label, "action": action})


func _build_scenery() -> void:
	for p in room.get("props", []):
		_prop(p[0], Vector2(p[1], p[2]), p[3] if p.size() > 3 else 0, p.size() > 4)
	for i in room.get("traps", []).size():
		var trap := SpearTrap.new()
		trap.position = room["traps"][i] - Vector2(0, FEET)
		# Cada columna sale a la vez; la siguiente, a destiempo.
		trap.offset = fmod(room["traps"][i].x * 0.0031, SpearTrap.PERIOD)
		_room_root.add_child(trap)
	for at: Vector2 in room.get("webs", []):
		var web := Web.new()
		web.position = at - Vector2(0, FEET)
		_room_root.add_child(web)
	for i in room.get("vents", []).size():
		var vent := FireVent.new()
		vent.position = room["vents"][i] - Vector2(0, FEET)
		vent.offset = fmod(i * 1.3, FireVent.PERIOD)
		_room_root.add_child(vent)
	for at: Vector2 in room.get("hooks", []):
		_prop("hook_post", at)
		_hooks.append(at - Vector2(0, FEET))
	if room.has("shrine"):
		var shrine := _prop("shrine", room["shrine"])
		if world_data["shrine"] == room_id:
			_light_shrine(shrine)
		else:
			shrine.get_child(0).visible = false
		_use(room["shrine"], "DESCANSAR", _rest.bind(shrine))
	if room.has("tower"):
		_prop("tower_gate", room["tower"])
		_use(room["tower"], "ENTRAR EN LA TORRE  (PISO %d)" % floor_number, _enter_tower)
	for npc in room.get("npcs", []):
		_build_npc(npc)
	for lore in room.get("lore", []):
		_prop(lore["prop"], lore["at"])
		_use(lore["at"], "LEER", _talk.bind(lore["text"]))
	for chest in room.get("chests", []):
		_build_chest(chest)
	for relic in room.get("relics", []):
		if not has_flag(relic["id"]) and (not relic.has("after") or has_flag(relic["after"])):
			_build_relic(relic["id"], relic["at"])
	if room.has("mast"):
		_build_mast(room["mast"])


func _build_npc(npc: Dictionary) -> void:
	var s := Sprite2D.new()
	s.texture = NPC_TEX[npc["id"]]
	s.hframes = NPC_FRAMES
	s.position = npc["at"] - Vector2(0, FEET)
	s.flip_h = npc.get("flip", false)
	_room_root.add_child(s)
	_animate(s, NPC_FRAMES, 8.0)
	var half: float = npc.get("half", 14.0)
	_solid(Rect2(npc["at"] - Vector2(half, 12), Vector2(half * 2.0, 12)), false)
	if not npc.get("seated", false):
		_facing.append(s)
	_use(npc["at"], "HABLAR", func() -> void:
		var pages := Texts.hana(world_data["flags"]) if npc["id"] == "hana" else Texts.tobei(world_data["flags"])
		_talk(pages)
		set_flag(npc["id"]))


func _build_chest(chest: Dictionary) -> void:
	var flag := "cofre_%s" % chest["id"]
	var is_chest := not chest.has("prop")
	var frame: int = chest.get("frame", 1 if has_flag(flag) else 0)
	var s := _prop(chest.get("prop", "chest"), chest["at"], frame)
	_use(chest["at"], "MIRAR", func() -> void:
		var pages: Array = chest["text"]
		if has_flag(flag):
			_talk([pages[-1]])
			return
		set_flag(flag)
		if is_chest:
			s.frame = 1
		_talk(pages, func() -> void: _give(chest["coins"], chest["item"])))


# Objeto de la historia: se coge cuando ya nadie lo defiende.
func _build_relic(id: String, at: Vector2) -> void:
	var s := _prop("rag", at)
	_use(at, "COGER", func() -> void:
		if is_locked():
			hud.show_message("AÚN LO DEFIENDEN: VENCE A TODOS", Color(0.7, 0.88, 1.0), 1.8)
			return
		set_flag(id)
		_usables = _usables.filter(func(u: Dictionary) -> bool: return u["at"] != at)
		_drop_prop(s)
		Audio.play_sfx("save", 1.2)
		_show_objective()
		GameState.write_save(save_data())
		_talk(Relics.piece_text(id, world_data["flags"])))


func _drop_prop(s: Sprite2D) -> void:
	_flames = _flames.filter(func(flame: Array) -> bool: return not s.is_ancestor_of(flame[0]))
	s.queue_free()


# Mastil del Santuario del Juramento: vacio hasta que se arma la bandera.
func _build_mast(at: Vector2) -> void:
	var bare := _prop("banner_red" if has_flag("bandera") else "mast", at)
	_use(at, "MIRAR", func() -> void:
		var flags: Dictionary = world_data["flags"]
		if has_flag("bandera"):
			_talk(Relics.ORDER)
		elif Relics.found(flags) < Relics.PIECES.size():
			_talk(Relics.mast_text(flags))
		else:
			var puzzle := BannerPuzzle.new()
			add_child(puzzle)
			puzzle.solved.connect(func() -> void:
				set_flag("bandera")
				_drop_prop(bare)
				_prop("banner_red", at, 0, false, false)
				_show_objective()
				GameState.write_save(save_data())
				hud.show_message("LA PRIMERA BANDERA VUELVE A ONDEAR", Color(1.0, 0.8, 0.5), 2.4)
				_talk(Relics.ORDER)))


func _give(amount: int, item: String) -> void:
	coins += amount
	hud.set_coins(coins)
	play_coin_sfx()
	_float_text("+%d" % amount, player.global_position + Vector2(-20, -58), Color(1.0, 0.9, 0.35))
	if item != "":
		player.add_item(item)
		_float_text("+1 %s" % ("POCIÓN" if item == "potion" else "PLUMA DE FÉNIX"),
			player.global_position + Vector2(-40, -86), Color(1.0, 0.75, 0.45))
	GameState.write_save(save_data())


# Matas y flores en corros, siempre en los mismos sitios, fuera de los caminos.
func _plant() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = room_id.hash()
	var ours := Scenery.PLANTS.has(_ground())  # las zonas nuevas traen su propia hoja
	var kinds: Array = Scenery.PLANTS[_ground()] if ours else PLANTS[_ground()]
	var area := Arena.inner(BANK + 34, BANK + 34, BANK + 44, BANK + 14)
	for clump in int(Arena.size.x * Arena.size.y / 42000.0):
		var mid := Vector2(rng.randf_range(area.position.x, area.end.x), rng.randf_range(area.position.y, area.end.y))
		var kind: int = kinds[rng.randi() % kinds.size()]
		for i in rng.randi_range(2, 5):
			var at := (mid + Vector2.from_angle(rng.randf() * TAU) * Vector2(46, 26) * sqrt(rng.randf())).round()
			var flip := rng.randf() < 0.5
			if not area.has_point(at) or GroundPlan.path_distance(room_id, at) < 14.0 or GroundPlan.hole_distance(room_id, at) < 26.0 or Rooms.ZoneRooms.on_ice(room, at) \
					or _obstacles.any(func(r: Rect2) -> bool: return r.grow(12.0).has_point(at)):
				continue
			var s := Sprite2D.new()
			s.texture = Scenery.PLANTS_TEX if ours else PLANTS_TEX
			s.hframes = 4
			s.vframes = Scenery.PLANT_ROWS if ours else 6
			s.flip_h = flip
			s.position = at - Vector2(0, FEET)
			s.offset = Vector2(0, FEET - 19.0)
			_room_root.add_child(s)
			_animate(s, 4, 3.5, at.x * 0.004, kind * 4)


# Cajas, carros y barricadas sueltos, en sitios distintos cada vez.
func _place_cover() -> void:
	var area := Arena.inner(190, 190, 190, 130)
	var free: Array[Rect2] = []
	for exit in room["exits"]:
		var door := Rooms.exit_point(room_id, exit) + Rooms.inward(exit["side"]) * 110.0
		free.append(Rect2(door, Vector2.ZERO).grow(120.0))
	for trap in room.get("traps", []) + room.get("webs", []) + room.get("vents", []):
		free.append(Rect2(trap, Vector2.ZERO).grow(60.0))
	if room.has("boss"):
		free.append(Rect2(room["boss"], Vector2.ZERO).grow(130.0))
	for foe in room.get("enemies", []):
		free.append(Rect2(foe[1], foe[2], 0, 0).grow(50.0))
	for usable in _usables:
		free.append(Rect2(usable["at"], Vector2.ZERO).grow(80.0))
	var left: int = room.get("cover", 0)
	for attempt in 200:
		if left == 0:
			return
		var type: String = Scenery.COVERS.get(_ground(), COVERS).pick_random()
		var size := Vector2(CRATE_SIZE, CRATE_SIZE)
		if type == "crate":
			size *= [Vector2(1, 1), Vector2(2, 1), Vector2(1, 2)].pick_random()
		else:
			size = prop_def(type)["base"]
		var pos := Vector2(randf_range(area.position.x, area.end.x - size.x), randf_range(area.position.y, area.end.y - size.y)).round()
		var rect := Rect2(pos, size)
		if free.any(func(r: Rect2) -> bool: return r.intersects(rect)) \
				or _obstacles.any(func(r: Rect2) -> bool: return r.grow(CRATE_GAP).intersects(rect)):
			continue
		left -= 1
		if type == "crate":
			_add_world_crates(rect)
		else:
			_prop(type, Vector2(rect.get_center().x, rect.end.y), 0, randf() < 0.5)


func _add_world_crates(rect: Rect2) -> void:
	for row in int(rect.size.y / CRATE_SIZE):
		for col in int(rect.size.x / CRATE_SIZE):
			var crate := Sprite2D.new()
			crate.texture = CRATES_TEX
			crate.region_enabled = true
			crate.region_rect = Rect2(randi() % CRATE_VARIANTS * CRATE_SIZE, 0, CRATE_SIZE, CRATE_SIZE)
			crate.position = rect.position + Vector2((col + 0.5) * CRATE_SIZE, (row + 1) * CRATE_SIZE - FEET)
			crate.offset = Vector2(0, FEET - CRATE_SIZE * 0.5)
			_room_root.add_child(crate)
	_solid(rect, true)


# Hojas de arce que caen y luciernagas.
func _build_village_air() -> void:
	var leaves := _air(int(Arena.size.x * Arena.size.y / 50000.0), 9.0, Vector2(-0.5, 1.0), 16.0, 34.0)
	leaves.angular_velocity_min = -90.0
	leaves.angular_velocity_max = 90.0
	leaves.scale_amount_min = 3.0
	leaves.scale_amount_max = 4.0
	leaves.color_ramp = _fade_ramp(Color(0.86, 0.36, 0.2), 0.9)
	var flies := _air(int(Arena.size.x * Arena.size.y / 34000.0), 5.0, Vector2(1.0, -0.2), 4.0, 16.0)
	flies.spread = 180.0
	flies.scale_amount_min = 2.0
	flies.scale_amount_max = 3.0
	flies.color_ramp = _fade_ramp(Color(0.86, 1.0, 0.5), 0.95)


func _air(amount: int, lifetime: float, direction: Vector2, slow: float, fast: float) -> CPUParticles2D:
	var air := CPUParticles2D.new()
	air.position = Arena.size * 0.5
	air.z_index = 8
	air.amount = amount
	air.lifetime = lifetime
	air.preprocess = lifetime
	air.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	air.emission_rect_extents = Arena.size * 0.5
	air.direction = direction
	air.spread = 25.0
	air.gravity = Vector2.ZERO
	air.initial_velocity_min = slow
	air.initial_velocity_max = fast
	_room_root.add_child(air)
	return air


# Aparece y se apaga.
func _fade_ramp(color: Color, alpha: float) -> Gradient:
	var fade := Gradient.new()
	fade.set_color(0, Color(color, 0.0))
	fade.set_color(1, Color(color, 0.0))
	fade.add_point(0.3, Color(color, alpha))
	fade.add_point(0.7, Color(color, alpha * 0.8))
	return fade


func _build_zone_air() -> void:
	for a in Scenery.AIR[_ground()]:
		var air := _air(maxi(8, int(Arena.size.x * Arena.size.y / a[0])), a[1], a[2], a[3], a[4])
		air.scale_amount_min = a[5]
		air.scale_amount_max = a[6]
		air.color_ramp = _fade_ramp(a[7], a[8])


func _build_embers() -> void:
	var embers := CPUParticles2D.new()
	embers.position = Arena.size * 0.5
	embers.z_index = 8
	embers.amount = int(Arena.size.x * Arena.size.y / 36000.0)
	embers.lifetime = 6.0
	embers.preprocess = 6.0
	embers.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	embers.emission_rect_extents = Arena.size * 0.5
	embers.direction = Vector2(0.6, -1.0)
	embers.spread = 20.0
	embers.gravity = Vector2(4, -2)
	embers.initial_velocity_min = 12.0
	embers.initial_velocity_max = 42.0
	embers.scale_amount_min = 2.0
	embers.scale_amount_max = 3.0
	var fade := Gradient.new()
	fade.set_color(0, Color(1.0, 0.72, 0.36, 0.0))
	fade.set_color(1, Color(0.75, 0.2, 0.16, 0.0))
	fade.add_point(0.25, Color(1.0, 0.72, 0.36, 0.8))
	embers.color_ramp = fade
	_room_root.add_child(embers)


# ------------------------------------------------------------------ ENEMIGOS
func _spawn_room_enemies() -> void:
	var gone: Array = _killed.get(room_id, [])
	var list: Array = room.get("enemies", [])
	for i in list.size():
		var kind: String = list[i][0]
		if i in gone or (kind == "capitan" and has_flag("capitan")):
			continue
		var enemy = _spawn_foe(ZONE_ENEMY if Rooms.ZoneRooms.zone_of(room) != "campo" else FIELD_ENEMY, kind, Vector2(list[i][1], list[i][2]))
		enemy.died.connect(_on_foe_died.bind(room_id, i, kind))
		enemy.died.connect(_on_enemy_died)
	if room.has("boss") and not has_flag(_boss_id):
		boss_enemy = _spawn_foe(BOSSES[_boss_id]["scene"], "boss", room["boss"])
		boss_enemy.set_physics_process(false)  # espera a que el jugador se acerque
		boss_enemy.health_changed.connect(hud.update_boss)
		boss_enemy.enraged.connect(func() -> void:
			hud.show_message(BOSSES[_boss_id]["rage"], BOSSES[_boss_id]["rage_color"], 1.4)
			Audio.play_sfx("boss", 0.8))
		boss_enemy.died.connect(_on_boss_died)


func _spawn_foe(scene: PackedScene, kind: String, pos: Vector2):
	var enemy = scene.instantiate()
	world.add_child(enemy)
	enemy.global_position = pos
	enemy.obstacles = _obstacles
	enemy.setup(kind, 1)
	return enemy


func _on_foe_died(_reward: int, pos: Vector2, _was_boss: bool, where: String, index: int, kind: String) -> void:
	if not _killed.has(where):
		_killed[where] = []
	_killed[where].append(index)
	if kind == "capitan":
		set_flag("capitan")
		_spawn_pickup("coin", 14, pos)
		_spawn_pickup("potion", 40, pos + Vector2(24, 10))
		hud.show_message("CAPITÁN DERROTADO", Color(1.0, 0.8, 0.5), 1.5)
		for relic in room.get("relics", []):
			if relic.get("after", "") == kind and not has_flag(relic["id"]):
				_build_relic(relic["id"], _outside_crates(pos) + Vector2(0, FEET))


# Se llama al caer cada enemigo: con el ultimo se abre la sala, para siempre.
func _check_floor_clear() -> void:
	if is_locked() and _foes_left() == 0:
		world_data["cleared"].append(room_id)
		_open_seals()
		Audio.play_sfx("door")
		hud.show_message("CAMINO ABIERTO", Color(0.5, 1.0, 0.7), 1.6)
		GameState.write_save(save_data())
	if not _boss_fight:
		_show_objective()


func _foes_left() -> int:
	var gone: Array = _killed.get(room_id, [])
	var left := 0
	for i in room.get("enemies", []).size():
		if not i in gone and not (room["enemies"][i][0] == "capitan" and has_flag("capitan")):
			left += 1
	return left


# Sin el Garfio no se llega a los enemigos del otro lado del Barranco.
func _can_clear() -> bool:
	return is_locked() and (not room.has("hooks") or has_flag("garfio"))


func _show_objective() -> void:
	if _can_clear():
		hud.set_objective("Enemigos restantes: %d" % _foes_left(), Color(0.85, 0.9, 1.0))
	else:
		hud.set_objective(_goal(), Color(0.95, 0.85, 0.68))


# Flecha hacia los dos ultimos: sobre ellos, o en el borde si no se ven.
func _draw_pointer() -> void:
	if not _can_clear() or _foes_left() > 2 or player.dead:
		return
	var view := Rect2(Vector2.ZERO, _pointer.size)
	for foe in get_tree().get_nodes_in_group("enemies"):
		if not foe.alive or foe == player.target:
			continue
		var at: Vector2 = get_viewport().get_canvas_transform() * (foe.global_position + Vector2(0, -44))
		var edge := at.clamp(view.position + Vector2(40, 110), view.end - Vector2(40, 90))
		var angle := PI * 0.5 if edge == at else edge.angle_to_point(at)
		edge -= Vector2.from_angle(angle) * (3.0 + 3.0 * sin(_time * 7.0))
		_pointer.draw_set_transform(edge, angle)
		_pointer.draw_colored_polygon(PackedVector2Array([Vector2(-18, -16), Vector2(12, 0), Vector2(-18, 16)]), Color(0.06, 0.03, 0.06))
		_pointer.draw_colored_polygon(PackedVector2Array([Vector2(-14, -10), Vector2(6, 0), Vector2(-14, 10)]), Color(1.0, 0.62, 0.3))


func _start_boss() -> void:
	_boss_fight = true
	for exit in room["exits"]:
		_seal(exit)
	var begin := func() -> void:
		if not is_instance_valid(boss_enemy):
			return
		boss_enemy.set_physics_process(true)
		hud.set_boss(boss_enemy.display_name, boss_enemy.max_health)
		Audio.play_sfx("boss")
	var boss: Dictionary = BOSSES[_boss_id]
	if has_flag(boss["seen"]):
		begin.call()
	else:
		set_flag(boss["seen"])
		_talk(boss["intro"], begin)


func _on_boss_died(reward: int, pos: Vector2, _was_boss: bool) -> void:
	_boss_fight = false
	boss_enemy = null
	var boss: Dictionary = BOSSES[_boss_id]
	var arena := room_id
	set_flag(_boss_id)
	set_flag(boss["gives"])
	player.learn(world_data["flags"])
	hud.hide_boss()
	for group in ["hazards", "projectiles"]:
		for node in get_tree().get_nodes_in_group(group):
			node.queue_free()
	for i in 5:
		_spawn_pickup("coin", int(reward / 5.0), pos + Vector2(randf_range(-60, 60), randf_range(-20, 40)))
	_spawn_pickup("potion", 40, pos + Vector2(0, 30))
	hud.show_message(boss["fallen"], Color(0.7, 0.88, 1.0), 2.4)
	GameState.write_save(save_data())
	await get_tree().create_timer(2.6, false).timeout
	if player.dead or room_id != arena:
		return
	_open_seals()
	_hook_btn.visible = has_flag("garfio")
	hud.set_objective(_goal(), Color(0.95, 0.85, 0.68))
	_talk(boss["memory"])


# ------------------------------------------------------------------ DESCANSO Y MUERTE
func _rest(shrine: Sprite2D) -> void:
	world_data["shrine"] = room_id
	player.heal(player.max_health)
	_killed.clear()
	_save_checkpoint()
	hud.show_message("DESCANSAS", Color(0.7, 0.88, 1.0), 1.2)
	_light_shrine(shrine)
	shrine.modulate = Color(1.8, 2.1, 2.6)
	create_tween().tween_property(shrine, "modulate", Color.WHITE, 0.6)


# Enciende el santuario: segunda fila de su hoja, con los estandartes azules.
func _light_shrine(shrine: Sprite2D) -> void:
	shrine.get_child(0).visible = true
	for anim in _animated:
		if anim[0] == shrine:
			anim[4] = shrine.hframes


# Media bolsa se queda donde caiste; si mueres otra vez antes de recogerla, se pierde.
func _on_player_died() -> void:
	if transitioning:
		return
	transitioning = true
	hud.show_message("HAS CAÍDO", Color(1.0, 0.35, 0.35))
	var dropped := ceili(coins * 0.5)
	coins -= dropped
	world_data["lost"] = {}
	if dropped > 0:
		var at: Vector2 = player.global_position
		world_data["lost"] = {"room": room_id, "x": at.x, "y": at.y, "coins": dropped}
	await get_tree().create_timer(1.6).timeout
	await hud.fade_out(0.3)
	_killed.clear()
	hud.set_coins(coins)
	var home := str(world_data["shrine"])
	player.revive(_shrine_spot(home))
	_enter_room(home, _shrine_spot(home))
	await hud.fade_in(0.4)
	transitioning = false


func _build_lost_coins() -> void:
	var lost: Dictionary = world_data["lost"]
	if lost.is_empty() or lost["room"] != room_id:
		return
	var at := _outside_crates(Vector2(lost["x"], lost["y"]))
	var wisp := Sprite2D.new()
	wisp.texture = WISP_TEX
	wisp.hframes = 6
	wisp.position = at
	_room_root.add_child(wisp)
	_animate(wisp, 6, 11.0)
	_add_glow(Vector2.ZERO, Color(0.3, 0.65, 1.0, 0.7), 2.6, 1).reparent(wisp, false)
	_use(at + Vector2(0, FEET), "RECUPERAR %d MONEDAS" % int(lost["coins"]), func() -> void:
		world_data["lost"] = {}
		wisp.queue_free()
		_usables = _usables.filter(func(u: Dictionary) -> bool: return u["at"] != at + Vector2(0, FEET))
		_give(int(lost["coins"]), ""))


# ------------------------------------------------------------------ GARFIO
# El poste que mejor queda hacia donde se apunta.
func _best_hook() -> Vector2:
	var best := Vector2.INF
	var best_angle := deg_to_rad(55.0)
	var aim: Vector2 = player._aim_vector()
	for post in _hooks:
		var to: Vector2 = post - player.global_position
		if to.length() < HOOK_MIN or to.length() > HOOK_RANGE:
			continue
		var angle := absf(aim.angle_to(to))
		if angle < best_angle:
			best_angle = angle
			best = post
	return best


func use_hook() -> void:
	if not has_flag("garfio") or player.dead or player.is_hooked() or transitioning:
		return
	var post := _best_hook()
	if post == Vector2.INF:
		return
	Audio.play_sfx("attack", 1.3)
	_chain.set_meta("post", post)
	player.hook_to(post + (player.global_position - post).normalized() * HOOK_LAND)


func _draw_chain() -> void:
	if not player.is_hooked():
		return
	var from: Vector2 = player.global_position
	var to: Vector2 = _chain.get_meta("post") - Vector2(0, 52)
	_chain.draw_set_transform(from, from.angle_to_point(to))
	var length := from.distance_to(to)
	var x := 0.0
	while x < length:
		var w := minf(16.0, length - x)
		_chain.draw_texture_rect_region(CHAIN_TEX, Rect2(x, -4, w, 8), Rect2(0, 0, w, 8))
		x += 16.0


# ------------------------------------------------------------------ BUCLE
func _process(delta: float) -> void:
	super(delta)
	_time += delta
	player.on_ice = Rooms.ZoneRooms.on_ice(room, player.global_position + Vector2(0, FEET))
	for anim in _animated:
		if is_instance_valid(anim[0]):
			anim[0].frame = anim[4] + int((_time + anim[3]) * anim[2]) % anim[1]
	for flame in _flames:
		flame[0].modulate.a = flame[1] * (0.9 + 0.07 * sin(_time * 7.0 + flame[2]) + 0.05 * sin(_time * 17.0 + flame[2] * 3.0))
	for s in _facing:
		if absf(player.global_position.x - s.global_position.x) > 12.0:
			s.flip_h = player.global_position.x < s.global_position.x
	_chain.queue_redraw()
	_pointer.queue_redraw()

	var usable := _nearest_usable()
	_prompt.visible = not usable.is_empty() and not player.dead
	if _prompt.visible:
		_prompt.text = "%s  [F/B]" % usable["label"]
		_prompt.global_position = (player.global_position + Vector2(-160, -84)).round()
	var post := _best_hook() if has_flag("garfio") and not player.dead else Vector2.INF
	_hook_mark.visible = post != Vector2.INF and not player.is_hooked()
	if _hook_mark.visible:
		_hook_mark.global_position = post + Vector2(0, -96 + 4.0 * sin(_time * 6.0))

	if transitioning or player.dead or player.is_hooked():
		return
	if is_instance_valid(boss_enemy) and not _boss_fight and boss_enemy.alive \
			and player.global_position.distance_to(boss_enemy.global_position) < 560.0:
		_start_boss()
	_check_exits()


func _nearest_usable() -> Dictionary:
	var best := {}
	var best_dist := USE_RANGE
	if _boss_fight:
		return best
	for usable in _usables:
		var dist: float = (player.global_position + Vector2(0, FEET)).distance_to(usable["at"])
		if dist < best_dist:
			best_dist = dist
			best = usable
	return best


# Va antes que el jugador: junto a algo que se usa, B no lanza shuriken, y con
# el Garfio en la mochila RB engancha en vez de fijar objetivo (queda LB).
func _input(event: InputEvent) -> void:
	if transitioning or shop_open or player.dead:
		return
	if is_use_pressed(event):
		var usable := _nearest_usable()
		if not usable.is_empty():
			get_viewport().set_input_as_handled()
			usable["action"].call()
		return
	var key: int = event.keycode if event is InputEventKey and event.pressed and not event.echo else KEY_NONE
	var button: int = event.button_index if event is InputEventJoypadButton and event.pressed else JOY_BUTTON_INVALID
	if key == KEY_M or button == JOY_BUTTON_BACK:
		get_viewport().set_input_as_handled()
		open_map()
	elif key == KEY_SPACE or (button == JOY_BUTTON_RIGHT_SHOULDER and has_flag("garfio")):
		get_viewport().set_input_as_handled()
		use_hook()


func open_map() -> void:
	if transitioning or player.dead or shop_open:
		return
	var map := MapScreen.new()
	add_child(map)
	map.zone_picked.connect(try_zone)
	map.open(world_data, room_id, player.global_position / Arena.size)


# Modo de prueba (solo en el editor o en una version de depuracion): desde el mapa
# se salta a cualquier zona con el Garfio puesto. La partida guardada no se toca;
# se sale volviendo al menu o cerrando el juego.
func try_zone(zone: String) -> void:
	if not OS.is_debug_build() or transitioning:
		return
	GameState.trial = true
	transitioning = true
	player._invuln = 1.0
	await hud.fade_out(0.18)
	_forget_zone(zone)
	if zone != "campo":
		set_flag("portaestandarte")
		set_flag("garfio")
	var first: String = Rooms.ZoneRooms.ZONES[zone]["first"]
	for id in Rooms.ROOMS:
		if Rooms.ROOMS[id].has("shrine") and Rooms.ZoneRooms.zone_of(Rooms.ROOMS[id]) == zone:
			world_data["shrine"] = id
	var door: Dictionary = Rooms.ROOMS[first]["exits"][0]
	_enter_room(first, Rooms.exit_point(first, door) + Rooms.inward(door["side"]) * 112.0)
	player.heal(player.max_health)
	hud.show_message("MODO PRUEBA: AQUÍ NO SE GUARDA", Color(0.7, 0.88, 1.0), 2.4)
	await hud.fade_in(0.22)
	transitioning = false


# La zona que se prueba empieza de cero, con sus salas cerradas y su jefe en pie.
func _forget_zone(zone: String) -> void:
	var rooms := _rooms_of(zone)
	for id in rooms:
		_killed.erase(id)
	world_data["cleared"] = world_data["cleared"].filter(func(id: String) -> bool: return not id in rooms)
	var forget: Array = ["portaestandarte", "garfio", "capitan", "bandera"] + Relics.PIECES.keys() if zone == "campo" else []
	for id in Rooms.ROOMS:
		if Rooms.ROOMS[id].has("boss") and Rooms.ZoneRooms.zone_of(Rooms.ROOMS[id]) == zone:
			forget.append(Rooms.ROOMS[id].get("boss_id", DEFAULT_BOSS))
	for flag in forget:
		world_data["flags"].erase(flag)


func _talk(pages: Array, after := Callable()) -> void:
	var dialogue := Dialogue.new()
	add_child(dialogue)
	if after.is_valid():
		dialogue.closed.connect(after)
	dialogue.open(pages)


func _enter_tower() -> void:
	transitioning = true
	player._invuln = 1.0
	Audio.play_sfx("door")
	await hud.fade_out(0.3)
	var data := save_data()
	data["place"] = "tower"
	GameState.travel_to(GameState.TOWER_SCENE, data)
