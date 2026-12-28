extends Node2D

const Arena := preload("res://torre/arena.gd")
const ENEMY_SCENE := preload("res://enemigos/enemy.tscn")
const PICKUP_SCENE := preload("res://mundo/objetos/pickup.tscn")
const Projectile := preload("res://efectos/projectile.gd")
const SHOP_SCENE := preload("res://interfaz/shop.tscn")
const CRATES_TEX := preload("res://assets/environment/crates.png")
const GLOW_TEX := preload("res://assets/environment/glow.png")
const VIGNETTE_TEX := preload("res://assets/ui/vignette.png")
const Impacto := preload("res://efectos/impacto.gd")
const Estilos := preload("res://mundo/ambiente/estilos.gd")
const Scenery := preload("res://mundo/datos/zone_scenery.gd")
const AMBIENTE := preload("res://mundo/ambiente/ambiente.tscn")
const PALETTE := preload("res://torre/paleta.gdshader")
const THEME := preload("res://assets/ui/pixel_theme.tres")

const BOSS_EVERY := 5
const MAX_FLOOR_ENEMIES := 9
const BOSS_ORDER := ["espectro", "bestia", "luna", "esqueleto", "angel", "golem"]
const PLAY_RECT := Rect2(48, 48, 1184, 624)
const SPAWN := Vector2(640, 600)
const SAVE_POS := Vector2(88, 640)
# Salida de vuelta a la aldea: abajo, detras de donde se empieza.
const EXIT_POS := Vector2(640, 664)
const EXIT_REACH := 46.0
# Cajas: cada una mide lo mismo que su dibujo, y la colision usa ese tamano.
const CRATE_SIZE := 60.0
const CRATE_VARIANTS := 3
# A los lados deja 132 px hasta el muro: el jefe mas ancho (120) y su rodeo.
const CRATE_AREA := Rect2(180, 165, 920, 420)
# Hueco minimo entre grupos: cabe hasta el jefe mas ancho (120 px).
const CRATE_GAP := 124.0
const MIN_CRATE_GROUPS := 4
const MAX_CRATE_GROUPS := 6
# Zonas siempre despejadas: puerta y jefe, inicio del jugador, y tienda.
const CRATE_FREE_ZONES := [
	Rect2(540, 48, 200, 230), Rect2(520, 500, 240, 172), Rect2(48, 440, 240, 232),
]
# Colores de cada tramo de cinco pisos, en el orden de BOSS_ORDER (ver estilos.gd).
const FLOOR_LOOKS := ["village", "lily", "snow", "silk", "dusk", "forge"]

@onready var player = $Player
@onready var hud = $HUD
@onready var world = $World

var floor_number := 1
var coins := 0
var door_open := false
var transitioning := false
var boss_enemy = null
var boss_key := "slime_king"
var shop_open := false
var world_data := {}  # lo que se lleva hecho fuera de la torre (ver overworld.gd)

var camera: Camera2D
var impact: Impacto

var _look := ""          # colores del tramo de la torre
var _ambience: Node2D
var _floor_rect: TextureRect
var _moss_rect: TextureRect
var _door_panel: Node2D
var _door_glow: ColorRect
var _door_blocker: StaticBody2D
var _door_area: Area2D
var _save_gem: Polygon2D
var _target_marker: Node2D
var _door_beam: Sprite2D
var _obstacles: Array[Rect2] = []
var _crates: Node2D
var _door_tween: Tween
var _save_tween: Tween


func _ready() -> void:
	Arena.size = Arena.TOWER_SIZE
	_apply_start_data()
	_build_arena()
	_add_vignette(0.4)
	camera = Camera2D.new()
	camera.position = Arena.TOWER_SIZE * 0.5
	add_child(camera)
	camera.make_current()
	_build_feedback()
	_door_area.body_entered.connect(_on_door_body_entered)
	_build_floor()
	hud.fade_in(0.4)
	Audio.play_music()


# Golpes con peso, marcador y avisos: iguales en la torre y en el mundo.
func _build_feedback() -> void:
	impact = Impacto.new()
	impact.camera = camera
	impact.player = player
	add_child(impact)
	player.died.connect(_on_player_died)
	player.phoenix_used.connect(_on_phoenix_used)
	hud.setup(self, player)
	hud.racha.paid.connect(func(amount: int) -> void:
		coins += amount
		play_coin_sfx()
		_float_text("RACHA  +%d" % amount, player.global_position + Vector2(-30, -84), Color(1.0, 0.86, 0.42)))


func _apply_start_data() -> void:
	var data := GameState.take_start_data()
	if data.is_empty():
		return
	floor_number = maxi(1, int(data.get("floor", 1)))
	coins = maxi(0, int(data.get("coins", 0)))
	if data.get("world") is Dictionary:
		world_data = data["world"].duplicate(true)
		player.learn(world_data.get("flags", {}))
	var levels = data.get("upgrades", {})
	if levels is Dictionary:
		player.apply_upgrades(levels)
	else:
		player.apply_upgrades({})
	player.set_weapon(str(data.get("weapon", "sword")))
	player.load_items(data.get("items", {}))
	player.health = clampi(int(data.get("health", player.max_health)), 1, player.max_health)


# ------------------------------------------------------------------ ARENA
# Suelo, muros, puerta, antorchas y salidas: torre/arena.tscn.
func _build_arena() -> void:
	var arena: Node2D = $World/Arena
	_floor_rect = arena.get_node("Suelo/Piedra")
	_moss_rect = arena.get_node("Suelo/Musgo")
	_crates = arena.get_node("Cajas")  # se colocan al azar en cada piso (ver _place_crates)
	_door_panel = arena.get_node("Puerta/Reja")
	_door_glow = arena.get_node("Puerta/Luz")
	_door_beam = arena.get_node("Puerta/Brillo")
	_door_blocker = arena.get_node("Puerta/Cierre")
	_door_area = arena.get_node("Puerta/Entrada")
	_save_gem = arena.get_node("Guardado/Gema/Piedra")
	_build_target_marker()


func _add_glow(pos: Vector2, color: Color, glow_scale: float, z: int = 1) -> Sprite2D:
	var gl := Sprite2D.new()
	gl.texture = GLOW_TEX
	gl.position = pos
	gl.scale = Vector2(glow_scale, glow_scale)
	gl.modulate = color
	var mat := CanvasItemMaterial.new()
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	gl.material = mat
	gl.z_index = z
	gl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	world.add_child(gl)
	return gl


func _add_vignette(strength := 1.0) -> TextureRect:
	var layer := CanvasLayer.new()
	layer.layer = 5
	add_child(layer)
	var tr := TextureRect.new()
	tr.texture = VIGNETTE_TEX
	tr.modulate.a = strength
	tr.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	tr.stretch_mode = TextureRect.STRETCH_SCALE
	tr.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(tr)
	return tr


func _collider(rect: Rect2, parent: Node = world) -> StaticBody2D:
	var body := StaticBody2D.new()
	body.position = rect.position + rect.size * 0.5
	var cs := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = rect.size
	cs.shape = shape
	body.add_child(cs)
	# Capa 3 (valor 4): solo el mundo. Jugador y enemigos no chocan entre si.
	body.collision_layer = 4
	body.collision_mask = 4
	parent.add_child(body)
	return body


func _build_target_marker() -> void:
	_target_marker = Node2D.new()
	_target_marker.z_index = 20
	_target_marker.visible = false
	world.add_child(_target_marker)
	var outline := Polygon2D.new()
	outline.color = Color(0.03, 0.04, 0.08)
	outline.polygon = PackedVector2Array([Vector2(-14, -15), Vector2(14, -15), Vector2(0, 7)])
	_target_marker.add_child(outline)
	var arrow := Polygon2D.new()
	arrow.color = Color(0.45, 1.0, 0.92)
	arrow.polygon = PackedVector2Array([Vector2(-11, -13), Vector2(11, -13), Vector2(0, 4)])
	_target_marker.add_child(arrow)


# ------------------------------------------------------------------ CAJAS
func _clear_crates() -> void:
	_obstacles.clear()
	for node in _crates.get_children():
		_crates.remove_child(node)
		node.queue_free()


func _place_crates() -> void:
	_clear_crates()
	for rect in _random_crate_layout():
		_add_crate_group(rect)


# Reparte grupos de 1 o 2 cajas sin tapar zonas clave ni cerrar el paso.
func _random_crate_layout() -> Array[Rect2]:
	var best: Array[Rect2] = []
	var wanted := randi_range(MIN_CRATE_GROUPS, MAX_CRATE_GROUPS)
	for layout_try in 20:
		var layout: Array[Rect2] = []
		for attempt in 80:
			if layout.size() >= wanted:
				break
			var cells: Vector2 = [Vector2(1, 1), Vector2(2, 1), Vector2(1, 2)].pick_random()
			var size := cells * CRATE_SIZE
			var limit := CRATE_AREA.end - size
			var pos := Vector2(
				randf_range(CRATE_AREA.position.x, limit.x),
				randf_range(CRATE_AREA.position.y, limit.y)).round()
			var rect := Rect2(pos, size)
			if _crate_fits(rect, layout):
				layout.append(rect)
		if layout.size() > best.size():
			best = layout
		if best.size() >= wanted:
			break
	return best


func _crate_fits(rect: Rect2, layout: Array[Rect2]) -> bool:
	for zone in CRATE_FREE_ZONES:
		if rect.intersects(zone):
			return false
	for other in layout:
		if rect.intersects(other.grow(CRATE_GAP)):
			return false
	return true


func _add_crate_group(rect: Rect2) -> void:
	var shadow := ColorRect.new()
	shadow.color = Color(0.02, 0.01, 0.04, 0.5)
	shadow.position = rect.position + Vector2(-3, 8)
	shadow.size = rect.size + Vector2(6, -2)
	shadow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_crates.add_child(shadow)
	for row in int(rect.size.y / CRATE_SIZE):
		for col in int(rect.size.x / CRATE_SIZE):
			var crate := Sprite2D.new()
			crate.texture = CRATES_TEX
			crate.region_enabled = true
			crate.region_rect = Rect2(randi() % CRATE_VARIANTS * CRATE_SIZE, 0, CRATE_SIZE, CRATE_SIZE)
			crate.centered = false
			crate.position = rect.position + Vector2(col, row) * CRATE_SIZE
			crate.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			_crates.add_child(crate)
	# Un solo cuerpo por grupo: sin juntas en las que engancharse.
	var body := _collider(rect, _crates)
	body.collision_layer |= Projectile.CRATE_LAYER
	_obstacles.append(rect)


# Saca un punto de dentro de las cajas (para que los drops se puedan recoger).
func _outside_crates(pos: Vector2) -> Vector2:
	for r in _obstacles:
		var area := r.grow(10.0)
		if not area.has_point(pos):
			continue
		var left := pos.x - area.position.x
		var right := area.end.x - pos.x
		var up := pos.y - area.position.y
		var down := area.end.y - pos.y
		var nearest: float = min(left, right, up, down)
		if nearest == left:
			pos.x = area.position.x
		elif nearest == right:
			pos.x = area.end.x
		elif nearest == up:
			pos.y = area.position.y
		else:
			pos.y = area.end.y
		break
	return pos


# ------------------------------------------------------------------ PISOS
func _build_floor() -> void:
	door_open = false
	boss_enemy = null
	hud.hide_boss()
	hud.hide_message()
	for enemy in get_tree().get_nodes_in_group("enemies"):
		enemy.queue_free()
	for pickup in get_tree().get_nodes_in_group("pickups"):
		pickup.queue_free()
	for proj in get_tree().get_nodes_in_group("projectiles"):
		proj.queue_free()
	for hz in get_tree().get_nodes_in_group("hazards"):
		hz.queue_free()
	if _door_tween:
		_door_tween.kill()
	_door_blocker.collision_layer = 4
	_door_panel.position = Vector2(640, 28)
	_door_panel.modulate = Color.WHITE
	_door_glow.visible = false
	if _door_beam:
		_door_beam.visible = false
	impact.reset()
	hud.racha.cash()
	_paint_tower(FLOOR_LOOKS[floori((floor_number - 1) / float(BOSS_EVERY)) % FLOOR_LOOKS.size()])
	# Voltear cada capa por su lado da cuatro suelos distintos.
	_floor_rect.flip_h = floor_number % 2 == 0
	_moss_rect.flip_h = floori(floor_number / 2.0) % 2 == 1
	player.reset_for_floor(SPAWN)
	_place_crates()
	var boss_floor := floor_number % BOSS_EVERY == 0
	hud.set_floor(floor_number, boss_floor)
	_spawn_wave(boss_floor)
	_save_checkpoint()
	if boss_floor and boss_enemy:
		hud.show_message("¡%s, GUARDIÁN DEL PISO %d!" % [boss_enemy.display_name, floor_number],
			Color(0.92, 0.96, 1.0), 2.0)


# Cada tramo de la torre tiene los colores y las plantas de una zona.
func _paint_tower(look: String) -> void:
	if look == _look:
		return
	_look = look
	var style := Estilos.of(look)
	impact.colors = style["burst"]
	var stone := _palette(style["floor"], 0.06, 0.40)
	_floor_rect.material = stone
	_moss_rect.material = _palette(style.get("moss", style["leaves"]), 0.05, 0.55)
	for wall in $World/Arena/Muros.get_children():
		if wall is TextureRect:
			wall.material = stone
			wall.modulate = Color.WHITE
		elif wall is ColorRect:
			wall.color = Color(style["floor"][4], 0.9)
	if _ambience:
		_ambience.queue_free()
	_ambience = Node2D.new()
	world.add_child(_ambience)
	world.move_child(_ambience, 1)  # sobre el suelo y por debajo de los personajes
	var plants := AMBIENTE.instantiate()
	plants.sala = plants.TOWER
	plants.suelo = look
	_ambience.add_child(plants)
	for a in Scenery.AIR[look]:
		_ambience.add_child(Scenery.air(a, Arena.size))


func _palette(tones: Array, low: float, high: float) -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = PALETTE
	mat.set_shader_parameter("tones", PackedColorArray(tones))
	mat.set_shader_parameter("low", low)
	mat.set_shader_parameter("high", high)
	return mat


func _spawn_wave(boss_floor: bool) -> void:
	if boss_floor:
		boss_key = _boss_key_for_floor(floor_number)
		var tier := _boss_tier_for_floor(floor_number)
		boss_enemy = _spawn_enemy("boss", Vector2(640, 190), boss_key, tier)
		boss_enemy.health_changed.connect(hud.update_boss)
		hud.set_boss("%s · PISO %d" % [boss_enemy.display_name, floor_number], boss_enemy.max_health)
		hud.set_objective("Derrota a %s" % boss_enemy.display_name, Color(0.95, 0.9, 0.75))
		# Los jefes se enfrentan en solitario, sin esbirros.
		Audio.play_sfx("boss")
		return

	var count := mini(3 + floor_number, MAX_FLOOR_ENEMIES)
	for i in count:
		var kind := "goblin"
		var roll := randf()
		if roll < 0.3:
			kind = "slime"
		elif roll < 0.62:
			kind = "goblin"
		elif roll < 0.82:
			kind = "bat"
		else:
			kind = "mage"
		_spawn_enemy(kind, _random_spawn_pos())
	hud.set_objective("Enemigos: %d" % count, Color(0.85, 0.9, 1.0))


func _random_spawn_pos() -> Vector2:
	for attempt in 40:
		var pos := Vector2(randf_range(110.0, 1170.0), randf_range(130.0, 630.0))
		if pos.distance_to(player.global_position) < 260.0:
			continue
		if pos.distance_to(SAVE_POS) < 110.0:
			continue
		var blocked := false
		for r in _obstacles:
			if r.grow(44.0).has_point(pos):
				blocked = true
				break
		if blocked:
			continue
		return pos
	return Vector2(640, 200)


func _boss_key_for_floor(floor_num: int) -> String:
	var index := floori(float(floor_num) / float(BOSS_EVERY)) - 1
	return BOSS_ORDER[posmod(index, BOSS_ORDER.size())]


func _boss_tier_for_floor(floor_num: int) -> int:
	var index := floori(float(floor_num) / float(BOSS_EVERY)) - 1
	return maxi(0, floori(float(index) / float(BOSS_ORDER.size())))


func _boss_minion(key: String) -> String:
	match key:
		"goblin_king":
			return "goblin"
		"bee":
			return "bee"
		"archmage", "specter":
			return "mage"
		_:
			return "slime"


func _spawn_enemy(kind: String, pos: Vector2, boss_variant := "cranial", tier := 0):
	var enemy = ENEMY_SCENE.instantiate()
	world.add_child(enemy)
	enemy.global_position = pos
	enemy.obstacles = _obstacles
	enemy.setup(kind, floor_number, boss_variant, tier)
	enemy.died.connect(_on_enemy_died)
	return enemy


# ------------------------------------------------------------------ BUCLE
func _process(_delta: float) -> void:
	var locked = player.target
	if is_instance_valid(locked) and locked.alive:
		_target_marker.visible = true
		var offset := -62.0 if locked.is_boss else -42.0
		_target_marker.global_position = locked.global_position + Vector2(0, offset)
		var pulse := 1.0 + sin(Time.get_ticks_msec() * 0.01) * 0.15
		_target_marker.scale = Vector2(pulse, pulse)
	else:
		_target_marker.visible = false


func is_use_pressed(event: InputEvent) -> bool:
	if event is InputEventKey:
		return event.pressed and not event.echo and event.keycode == KEY_F
	return event is InputEventJoypadButton and event.pressed and event.button_index == JOY_BUTTON_B


# Va antes que el jugador: junto a la salida, B la usa en vez de lanzar.
func _input(event: InputEvent) -> void:
	if is_use_pressed(event) and not transitioning and not shop_open and not player.dead \
			and player.global_position.distance_to(EXIT_POS) < EXIT_REACH:
		get_viewport().set_input_as_handled()
		_leave_tower()


func _leave_tower() -> void:
	transitioning = true
	player._invuln = 1.0  # que nada lo mate durante el fundido
	Audio.play_sfx("door")
	await hud.fade_out(0.3)
	var data := save_data()
	data["place"] = "world"
	data["arrive"] = "tower"
	GameState.travel_to(GameState.WORLD_SCENE, data)


func _unhandled_input(event: InputEvent) -> void:
	var open_pressed := false
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_T:
		open_pressed = true
	elif event is InputEventJoypadButton and event.pressed and (event.button_index == JOY_BUTTON_Y or event.button_index == JOY_BUTTON_START):
		open_pressed = true
	if open_pressed and not shop_open:
		open_shop()
		if shop_open:
			get_viewport().set_input_as_handled()


func open_shop(focus_id := "") -> void:
	if shop_open or transitioning or player.dead:
		return
	shop_open = true
	var shop = SHOP_SCENE.instantiate()
	add_child(shop)
	shop.tree_exited.connect(func() -> void: shop_open = false)
	shop.open(player, self, focus_id)


func save_data() -> Dictionary:
	return {
		"place": "tower",
		"world": world_data.duplicate(true),
		"floor": floor_number,
		"coins": coins,
		"health": player.health,
		"max_health": player.max_health,
		"upgrades": player.upgrade_levels.duplicate(),
		"weapon": player.weapon,
		"items": player.items.duplicate(),
	}


func _save_checkpoint() -> void:
	GameState.write_save(save_data())
	hud.show_save()
	Audio.play_sfx("save")
	if _save_gem:
		if _save_tween:
			_save_tween.kill()
		_save_gem.scale = Vector2.ONE
		_save_tween = create_tween()
		_save_tween.tween_property(_save_gem, "scale", Vector2(1.7, 1.7), 0.18)
		_save_tween.tween_property(_save_gem, "scale", Vector2.ONE, 0.28)


func _on_enemy_died(reward: int, pos: Vector2, was_boss: bool) -> void:
	hud.racha.add()
	if was_boss:
		var pile := maxi(1, int(reward / 5.0))
		for i in 5:
			_spawn_pickup("coin", pile, pos + Vector2(randf_range(-42.0, 42.0), randf_range(-30.0, 30.0)))
		_spawn_pickup("potion", 40, pos)
		boss_enemy = null
		hud.hide_boss()
		for hz in get_tree().get_nodes_in_group("hazards"):
			hz.queue_free()
		for proj in get_tree().get_nodes_in_group("projectiles"):
			if not proj.friendly:
				proj.queue_free()
		hud.show_message("¡GUARDIÁN DERROTADO!", Color(0.5, 1.0, 0.6), 1.5)
	else:
		if randf() < 0.7:
			_spawn_pickup("coin", randi_range(1, 3), pos + Vector2(randf_range(-12.0, 12.0), randf_range(-12.0, 12.0)))
		var potion_chance := 0.22
		if player.health < player.max_health * 0.4:
			potion_chance = 0.45
		if randf() < potion_chance:
			_spawn_pickup("potion", 25, pos)
	call_deferred("_check_floor_clear")


func _spawn_pickup(pickup_kind: String, amount: int, pos: Vector2) -> void:
	var pickup = PICKUP_SCENE.instantiate()
	pickup.kind = pickup_kind
	pickup.amount = amount
	pickup.position = _outside_crates(pos)
	world.add_child(pickup)
	pickup.collected.connect(_on_pickup_collected)


func _on_pickup_collected(pickup_kind: String, amount: int) -> void:
	if pickup_kind == "coin":
		coins += amount
		play_coin_sfx()
		_float_text("+%d" % amount, player.global_position + Vector2(0, -58), Color(1.0, 0.9, 0.35))
	else:
		var before: int = player.health
		player.heal(amount)
		var gained: int = player.health - before
		Audio.play_sfx("save", 1.15)
		_float_text("+%d VIDA" % gained, player.global_position + Vector2(0, -70), Color(0.5, 1.0, 0.6))


func play_coin_sfx() -> void:
	Audio.play_sfx("coin", randf_range(0.95, 1.1))


func _check_floor_clear() -> void:
	if transitioning:
		return
	var living := 0
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if enemy.alive:
			living += 1
	if living == 0:
		if not door_open:
			impact.finish()
		_open_door()
	else:
		hud.set_objective("Enemigos restantes: %d" % living, Color(0.85, 0.9, 1.0))


func _open_door() -> void:
	if door_open:
		return
	door_open = true
	_door_blocker.collision_layer = 0
	_door_glow.visible = true
	Audio.play_sfx("door")
	if _door_beam:
		_door_beam.visible = true
	if _door_panel:
		_door_tween = create_tween()
		_door_tween.set_parallel(true)
		_door_tween.tween_property(_door_panel, "position:y", -32.0, 0.35)
		_door_tween.tween_property(_door_panel, "modulate:a", 0.0, 0.35)
	hud.set_objective("¡SALIDA ABIERTA! Sube a la puerta de arriba", Color(0.45, 1.0, 0.6))
	hud.show_message("PISO %d COMPLETADO" % floor_number, Color(0.5, 1.0, 0.7), 1.5)


func _on_door_body_entered(body: Node2D) -> void:
	if door_open and not transitioning and body.is_in_group("player"):
		_ascend()


func _ascend() -> void:
	if not door_open or transitioning:
		return
	transitioning = true
	Audio.play_sfx("door")
	await hud.fade_out(0.3)
	floor_number += 1
	player.heal(20)
	_build_floor()
	await hud.fade_in(0.3)
	transitioning = false


func _on_phoenix_used() -> void:
	Audio.play_sfx("door", 1.4)
	hud.show_message("¡LA PLUMA DE FÉNIX TE REVIVE!", Color(1.0, 0.75, 0.3), 1.5)


func _on_player_died() -> void:
	if transitioning:
		return
	transitioning = true
	hud.show_message("HAS CAÍDO", Color(1.0, 0.35, 0.35))
	await get_tree().create_timer(1.6).timeout
	hud.hide_message()
	coins = maxi(0, coins - 5)
	player.revive(SPAWN)
	_build_floor()
	transitioning = false


func _float_text(text: String, pos: Vector2, color: Color) -> void:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", 22)
	label.add_theme_color_override("font_color", color)
	label.z_index = 30
	label.position = pos
	world.add_child(label)
	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(label, "position:y", pos.y - 46.0, 0.6)
	tween.tween_property(label, "modulate:a", 0.0, 0.6)
	tween.finished.connect(label.queue_free)
