extends Node2D

# Zonas de peligro y efectos de los jefes:
#  - "vortex": charco tóxico que telegrafía y luego daña por ticks (Luna Maldita).
#  - "eruption": grieta que telegrafía y erupciona:
#        variant "crystal" -> cristales rosas (Gólem Cristalino)
#        variant "fire"    -> llamarada y grieta de lava (Bestia Voraz)
#        variant "ice"     -> puas de hielo (Cumbres Blancas)
#  - "portal": efecto visual de portal violeta (Espectro Arcano).
#  - "sword": espada de luz con pasillo telegrafiado y tajo (Ángel Celestial).
#  - "strike": diana roja en el piso y algo que cae encima (tools/make_ground_strike.gd):
#        variant "rock" (Gólem), "arcane" (Espectro) o "moon" (Luna)
#  - "slash": efecto visual de tajos/giros de guadaña (Esqueleto Espectral).
#  - "bones": huesos que brotan del piso tras una grieta roja (Esqueleto Espectral).
#    Las hojas de estos dos salen de tools/make_skeleton_fx.gd.
#  - "leap": diana donde va a caer el salto del Esqueleto; el golpe lo da al aterrizar.

const Fx := preload("res://efectos/fx.gd")  # hojas de tools/export_fx.mjs
const VORTEX_RADIUS := 57.0  # radio de cada hoja a tamaño natural
const CRYSTAL_RING_RADIUS := 104.0
const CRYSTAL_TIME := 0.8
const ICE_TIME := 1.1
const PORTAL_BIG_FROM := 50.0  # a partir de este radio, la hoja grande
# Espada de luz del Ángel: hoja creada con tools/make_light_sword.gd.
const SWORD_TEX := preload("res://assets/projectiles/light_sword.png")
const SWORD_CELL := Vector2(128, 40)
const SWORD_FRAMES := 4
const SWORD_CUT_LENGTH := 150.0
const SWORD_TIME := 0.4
const GLOW_TEX := preload("res://assets/environment/glow.png")
# Fuego de la Bestia: hojas creadas con tools/make_beast_fire.gd.
const FLAME_TEX := preload("res://assets/environment/fire_eruption.png")
const FLAME_CELL := Vector2(112, 112)
const FLAME_COLS := 7
const FLAME_FRAMES := 14
const FLAME_GROUND := 88.0
const FLAME_TIME := 0.62
const CRACK_TEX := preload("res://assets/environment/lava_crack.png")
const CRACK_CELL := Vector2(104, 62)
const CRACK_FRAMES := 8
const CRACK_RADIUS := 49.0
# Ataques que caen al piso: hojas creadas con tools/make_ground_strike.gd.
const STRIKE_KINDS := ["rock", "arcane", "moon"]  # filas de las hojas
const STRIKE_MARK_TEX := preload("res://assets/environment/strike_mark.png")
const STRIKE_MARK_CELL := Vector2(72, 44)
const STRIKE_MARK_OPEN := 6  # fotogramas en los que se abre; luego parpadea entre 2
const STRIKE_MARK_RADIUS := 28.0
const STRIKE_SQUASH := 0.58
const STRIKE_FALL_TEX := preload("res://assets/projectiles/strike_fall.png")
const STRIKE_FALL_CELL := Vector2(28, 56)
const STRIKE_FALL_HEAD := Vector2(14, 50)  # punto que toca el piso
const STRIKE_FALL_FRAMES := 4
const STRIKE_FALL_TIME := 0.42
const STRIKE_FALL_HEIGHT := 460.0
const STRIKE_BURST_TEX := preload("res://assets/environment/strike_burst.png")
const STRIKE_BURST_CELL := Vector2(88, 72)
const STRIKE_BURST_GROUND := Vector2(44, 46)
const STRIKE_BURST_FRAMES := 10
const STRIKE_BURST_TIME := 0.55
const SLASH_TEX := preload("res://assets/environment/scythe_slash.png")
const SLASH_CELL := Vector2(164, 128)
const SLASH_FRAMES := 11  # 8 del giro y 3 en las que se deshace
const SLASH_LOOP := 8
const SLASH_RADIUS := 76.0
const SLASH_FPS := 26.0
const BONES_TEX := preload("res://assets/environment/bone_spikes.png")
const BONES_CELL := Vector2(96, 104)
const BONES_GROUND := Vector2(48, 82)
const BONES_WARN := 4  # fotogramas de grieta antes de brotar
const BONES_FRAMES := 11
const BONES_TIME := 0.55
const BONES_RADIUS := 40.0
const STRIKE_FEET := Vector2(0, 10)  # los pies quedan por debajo del origen

var mode := "vortex"
var variant := "crystal"
var radius := 80.0
var delay := 0.6
var duration := 1.6
var tick := 0.45
var damage := 8
var color := Color(0.35, 1.0, 0.45)
var angle := 0.0
var length := 200.0
var width := 42.0
var spin_dir := 1.0
var follow: Node2D = null  # el tajo acompaña a quien lo da

var _age := 0.0
var _tick_t := 0.0
var _erupted := false
var _phase := 0.0
var _seed := 0
var _glow: Sprite2D
var _air: Node2D  # lo que va por encima de los personajes


func _ready() -> void:
	add_to_group("hazards")
	z_index = 0
	_phase = randf() * TAU
	_seed = int(absf(global_position.x) * 13.0 + absf(global_position.y) * 7.0) + 11
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_glow = Sprite2D.new()
	_glow.texture = GLOW_TEX
	_glow.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_glow.z_index = -1
	var mat := CanvasItemMaterial.new()
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_glow.material = mat
	add_child(_glow)
	match mode:
		"vortex":
			_glow.position = Vector2(0, 10)
			_glow.scale = Vector2.ONE * (radius / 20.0)
			_glow.modulate = Color(color.r, color.g, color.b, 0.45)
		"eruption":
			_glow.position = Vector2(0, 8)
			_glow.scale = Vector2.ONE * (radius / 19.0)
			_glow.modulate = Color(color.r, color.g, color.b, 0.45)
		"portal":
			_glow.position = Vector2(0, 6)
			_glow.scale = Vector2.ONE * (radius / 22.0)
			_glow.modulate = Color(color.r, color.g, color.b, 0.55)
		"sword":
			_glow.position = Vector2.ZERO
			_glow.scale = Vector2.ONE * (length / 48.0)
			_glow.modulate = Color(color.r, color.g, color.b, 0.35)
		"strike":
			_glow.position = STRIKE_FEET
			_glow.scale = Vector2(1.0, STRIKE_SQUASH) * (radius / 16.0)
			_glow.modulate = Color(1.0, 0.3, 0.18, 0.0)
			_air = Node2D.new()
			_air.z_index = 5
			_air.draw.connect(_draw_strike_air)
			add_child(_air)
		"slash":
			_glow.position = Vector2(0, 6)
			_glow.scale = Vector2.ONE * (radius / 24.0)
			_glow.modulate = Color(color.r, color.g, color.b, 0.35)
		"bones":
			_glow.position = STRIKE_FEET
			_glow.scale = Vector2(1.0, STRIKE_SQUASH) * (radius / 14.0)
			_glow.modulate = Color(color, 0.0)
		"leap":
			_glow.position = STRIKE_FEET
			_glow.scale = Vector2(1.0, STRIKE_SQUASH) * (radius / 16.0)
			_glow.modulate = Color(1.0, 0.3, 0.18, 0.0)


func _process(delta: float) -> void:
	if is_instance_valid(follow) and follow.is_frozen():
		return  # el tajo se congela con su dueño
	_age += delta
	_phase += delta
	match mode:
		"eruption":
			var total := delay + float({"crystal": CRYSTAL_TIME, "ice": ICE_TIME}.get(variant, FLAME_TIME))
			if _age < delay:
				_glow.modulate.a = 0.22 + 0.22 * (0.5 + 0.5 * sin(_age * 20.0))
			else:
				_glow.modulate.a = maxf(0.0, 1.0 - (_age - delay) * 1.9)
			if not _erupted and _age >= delay:
				_erupted = true
				_damage_player(radius)
			if _age >= total:
				queue_free()
				return
		"vortex":
			var total := delay + duration
			if _age < delay:
				_glow.modulate.a = 0.16 + 0.34 * (_age / maxf(delay, 0.01))
			elif _age <= total:
				_glow.modulate.a = 0.42 + 0.1 * sin(_age * 9.0)
				_tick_t -= delta
				if _tick_t <= 0.0 and tick > 0.0:
					_tick_t = tick
					_damage_player(radius)
			else:
				_glow.modulate.a = maxf(0.0, 0.45 - (_age - total) * 1.8)
			if _age >= total + 0.28:
				queue_free()
				return
		"portal":
			var grow := clampf(_age / 0.16, 0.0, 1.0)
			var fade := clampf((duration - _age) / 0.26, 0.0, 1.0)
			_glow.modulate.a = 0.55 * grow * fade
			if _age >= duration:
				queue_free()
				return
		"sword":
			var total := delay + SWORD_TIME
			if _age < delay:
				_glow.modulate.a = 0.28 + 0.22 * (0.5 + 0.5 * sin(_age * 22.0))
			else:
				_glow.modulate.a = maxf(0.0, 0.95 - (_age - delay) * 3.2)
			if not _erupted and _age >= delay:
				_erupted = true
				_damage_rect()
			if _age >= total:
				queue_free()
				return
		"strike":
			if _age < delay:
				_glow.modulate.a = 0.3 * (_age / maxf(delay, 0.01))
			else:
				_glow.modulate = Color(color, maxf(0.0, 0.9 - (_age - delay) * 2.4))
			if not _erupted and _age >= delay:
				_erupted = true
				_damage_ellipse()
			if _age >= delay + STRIKE_BURST_TIME:
				queue_free()
				return
			_air.queue_redraw()
		"bones":
			if _age < delay:
				_glow.modulate.a = 0.5 * (_age / maxf(delay, 0.01))
			else:
				_glow.modulate.a = maxf(0.0, 0.8 - (_age - delay) * 1.8)
			if not _erupted and _age >= delay:
				_erupted = true
				z_index = 1  # los huesos tapan a quien esta detras
				_damage_ellipse()
			if _age >= delay + BONES_TIME:
				queue_free()
				return
		"leap":
			_glow.modulate.a = 0.35 * (_age / maxf(delay, 0.01))
			if _age >= delay:
				if not _erupted:
					_erupted = true
					_damage_ellipse()
				queue_free()
				return
		"slash":
			if is_instance_valid(follow):
				position = follow.position
			_glow.modulate.a = maxf(0.0, 0.4 * (1.0 - _age / maxf(duration, 0.01)))
			if _age >= duration:
				queue_free()
				return
	queue_redraw()


func _damage_player(r: float) -> void:
	if damage <= 0:
		return
	var pl = get_tree().get_first_node_in_group("player")
	if is_instance_valid(pl) and not pl.dead:
		if global_position.distance_to(pl.global_position) < r + 14.0:
			pl.take_damage(damage, global_position)


# Golpea solo si los pies pisan la diana dibujada.
func _damage_ellipse() -> void:
	if damage <= 0:
		return
	var pl = get_tree().get_first_node_in_group("player")
	if is_instance_valid(pl) and not pl.dead:
		var off: Vector2 = pl.global_position - global_position
		off.y /= STRIKE_SQUASH
		if off.length() < radius + 6.0:
			pl.take_damage(damage, global_position)


func _damage_rect() -> void:
	if damage <= 0:
		return
	var pl = get_tree().get_first_node_in_group("player")
	if is_instance_valid(pl) and not pl.dead:
		var local: Vector2 = (pl.global_position - global_position).rotated(-angle)
		if absf(local.x) < length * 0.5 + 12.0 and absf(local.y) < width * 0.5 + 12.0:
			pl.take_damage(damage, global_position)


func _draw() -> void:
	match mode:
		"vortex":
			_draw_vortex()
		"eruption":
			if variant == "crystal":
				_draw_crystal_eruption()
			elif variant == "ice":
				_draw_ice_eruption()
			else:
				_draw_fire_eruption()
		"portal":
			_draw_portal()
		"sword":
			_draw_sword()
		"strike", "leap":
			_draw_strike_mark()
		"bones":
			_draw_bones()
		"slash":
			_draw_slash()


# ---------------------------------------------------------------- VÓRTICE TÓXICO
func _draw_vortex() -> void:
	var total := delay + duration
	var prog := clampf(_age / maxf(delay, 0.01), 0.0, 1.0)
	var a := clampf(1.0 - (_age - total) / 0.28, 0.0, 1.0)
	var sc := radius / VORTEX_RADIUS
	if _age < delay:
		# El remolino asoma en el centro y crece hasta el borde marcado.
		a = 0.35 + 0.3 * prog
		sc *= 0.25 + 0.75 * prog
		_draw_warning(prog, 0.58)
	draw_set_transform(Vector2(0, 10), 0.0, Vector2(sc, sc))
	Fx.draw_frame(self, "vortex", Fx.frame_at("vortex", _phase), Color(1, 1, 1, a))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


# Borde de la zona de peligro a puntos gruesos, que giran y se cierran.
func _draw_warning(prog: float, squash: float) -> void:
	var center := Vector2(0, 10)
	var blink := 0.65 + 0.35 * sin(_age * lerpf(10.0, 26.0, prog))
	var dots := int(radius * 0.8)
	for i in dots:
		if i % 6 > 3 and prog < 0.75:
			continue
		var spoke := Vector2.from_angle(TAU * i / dots + _age * 1.2) * Vector2(1.0, squash)
		_draw_dot(center + spoke * radius, 4.0, Color(color, blink))
		if i % 2 == 0:
			_draw_dot(center + spoke * radius * prog, 2.0, Color(color.lightened(0.6), 0.8))


func _draw_dot(at: Vector2, side: float, tint: Color) -> void:
	draw_rect(Rect2((at - Vector2(side, side) * 0.5).snapped(Vector2(2, 2)), Vector2(side, side)), tint)


# ---------------------------------------------------------------- ERUPCIÓN DE CRISTAL
func _draw_crystal_eruption() -> void:
	var t := _age - delay
	if t < 0.0:
		_draw_warning(_age / maxf(delay, 0.01), 0.42)
		return
	var sc := radius / CRYSTAL_RING_RADIUS
	draw_set_transform(Vector2(0, 10), 0.0, Vector2(sc, sc * 1.25))
	Fx.draw_frame(self, "crystal_ring", Fx.frame_at("crystal_ring", t))
	draw_set_transform(Vector2(0, 16), 0.0, Vector2(sc, sc) * 1.35)
	Fx.draw_frame(self, "crystal", Fx.frame_at("crystal", t))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


# ---------------------------------------------------------------- PÚAS DE HIELO
func _draw_ice_eruption() -> void:
	var t := _age - delay
	if t < 0.0:
		_draw_warning(_age / maxf(delay, 0.01), 0.42)
		return
	var sc := radius / 34.0
	draw_set_transform(Vector2(0, 18), 0.0, Vector2(sc * (-1.0 if _seed % 2 == 0 else 1.0), sc))
	Fx.draw_frame(self, "ice_spike", Fx.frame_at("ice_spike", t))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


# ---------------------------------------------------------------- ERUPCIÓN DE FUEGO
func _draw_fire_eruption() -> void:
	var t := _age - delay
	var mirror := -1.0 if _seed % 2 == 0 else 1.0
	# Grieta de lava: se abre durante el aviso y se enfría tras la llamarada.
	var open := clampf(_age / maxf(delay, 0.01), 0.0, 1.0)
	var crack := mini(int(open * CRACK_FRAMES), CRACK_FRAMES - 1)
	var heat := 1.0 + 0.18 * sin(_age * 24.0)
	var fade := clampf((FLAME_TIME - t) / 0.3, 0.0, 1.0)
	var sc := radius / CRACK_RADIUS
	draw_set_transform(Vector2(0, 10), 0.0, Vector2(sc * mirror, sc))
	draw_texture_rect_region(CRACK_TEX, Rect2(-CRACK_CELL * 0.5, CRACK_CELL),
		Rect2(Vector2(crack * CRACK_CELL.x, 0), CRACK_CELL), Color(heat, heat, heat, fade))
	if t >= 0.0:
		var frame := mini(int(t / FLAME_TIME * FLAME_FRAMES), FLAME_FRAMES - 1)
		var cell := Vector2(frame % FLAME_COLS, floorf(float(frame) / FLAME_COLS))
		draw_texture_rect_region(FLAME_TEX, Rect2(Vector2(-FLAME_CELL.x * 0.5, -FLAME_GROUND), FLAME_CELL),
			Rect2(cell * FLAME_CELL, FLAME_CELL))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


# ---------------------------------------------------------------- GOLPE AL PISO
func _draw_strike_mark() -> void:
	if _age >= delay:
		return
	var frame := int(_age / 0.04)
	if frame >= STRIKE_MARK_OPEN:
		# Parpadea mas deprisa cuando esta a punto de caer.
		var rate := 9.0 if delay - _age > STRIKE_FALL_TIME else 20.0
		frame = STRIKE_MARK_OPEN + int(_age * rate) % 2
	var sc := radius / STRIKE_MARK_RADIUS
	draw_set_transform(STRIKE_FEET, 0.0, Vector2(sc, sc))
	draw_texture_rect_region(STRIKE_MARK_TEX, Rect2(-STRIKE_MARK_CELL * 0.5, STRIKE_MARK_CELL),
		Rect2(Vector2(frame * STRIKE_MARK_CELL.x, 0), STRIKE_MARK_CELL))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw_strike_air() -> void:
	var row := STRIKE_KINDS.find(variant)
	var sc := radius / STRIKE_MARK_RADIUS
	var left := delay - _age
	if left > STRIKE_FALL_TIME:
		return
	if left > 0.0:
		var k := left / STRIKE_FALL_TIME
		var frame := int(_age * 14.0) % STRIKE_FALL_FRAMES
		_air.draw_set_transform(STRIKE_FEET - Vector2(0, STRIKE_FALL_HEIGHT * k), 0.0, Vector2(sc, sc))
		_air.draw_texture_rect_region(STRIKE_FALL_TEX, Rect2(-STRIKE_FALL_HEAD, STRIKE_FALL_CELL),
			Rect2(Vector2(frame, row) * STRIKE_FALL_CELL, STRIKE_FALL_CELL))
	else:
		var frame := mini(int(-left / STRIKE_BURST_TIME * STRIKE_BURST_FRAMES), STRIKE_BURST_FRAMES - 1)
		_air.draw_set_transform(STRIKE_FEET, 0.0, Vector2(sc, sc))
		_air.draw_texture_rect_region(STRIKE_BURST_TEX, Rect2(-STRIKE_BURST_GROUND, STRIKE_BURST_CELL),
			Rect2(Vector2(frame, row) * STRIKE_BURST_CELL, STRIKE_BURST_CELL))


# ---------------------------------------------------------------- PORTAL
func _draw_portal() -> void:
	var grow := clampf(_age / 0.16, 0.0, 1.0)
	var fade := clampf((duration - _age) / 0.2, 0.0, 1.0)
	var big := radius > PORTAL_BIG_FROM
	# Se abre a lo ancho y se cierra igual, siempre apoyado en el piso.
	draw_set_transform(Vector2(0, 58 if big else 26), 0.0, Vector2(minf(grow, fade), 0.4 + 0.6 * minf(grow, fade)))
	var sheet := "portal_big" if big else "portal"
	Fx.draw_frame(self, sheet, Fx.frame_at(sheet, _phase))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


# ---------------------------------------------------------------- ESPADA DE LUZ
func _draw_sword() -> void:
	var t := _age - delay
	var hl := length * 0.5
	var hw := width * 0.5
	var cell := Rect2(Vector2(int(_age * 14.0) % SWORD_FRAMES * SWORD_CELL.x, 0), SWORD_CELL)
	draw_set_transform(Vector2.ZERO, angle, Vector2.ONE)
	if t < 0.0:
		# Pasillo a trazos; la espada toma forma en un extremo y apunta.
		var prog := clampf(_age / maxf(delay, 0.01), 0.0, 1.0)
		var pulse := 0.6 + 0.4 * sin(_age * 24.0)
		draw_rect(Rect2(-hl, -hw, length, width), Color(1.0, 0.78, 0.3, 0.07 + 0.1 * prog))
		var x := -hl - 12.0 + fmod(_age * 60.0, 12.0)
		while x < hl:
			for side in [-hw, hw - 2.0]:
				var from := maxf(x, -hl)
				draw_rect(Rect2(from, side, minf(x + 8.0, hl) - from, 2.0) if x + 8.0 > -hl else Rect2(), Color(1.0, 0.86, 0.45, pulse))
			x += 12.0
		var shown := floorf(SWORD_CELL.x * minf(prog * 1.5, 1.0) / 2.0) * 2.0
		cell.size.x = shown
		draw_texture_rect_region(SWORD_TEX, Rect2(-hl - 34.0 - 10.0 * prog, -SWORD_CELL.y * 0.5, shown, SWORD_CELL.y), cell,
			Color(1, 1, 1, 0.55 + 0.45 * prog))
	else:
		# La espada cruza el pasillo de golpe y deja el destello del corte.
		var fade := clampf(1.0 - t / SWORD_TIME, 0.0, 1.0)
		var run := clampf(t / 0.09, 0.0, 1.0)
		draw_set_transform(Vector2(-hl, 0).rotated(angle), angle, Vector2(length / SWORD_CUT_LENGTH, width / 32.0))
		Fx.draw_frame(self, "light_cut", 1 + Fx.frame_at("light_cut", t))
		draw_set_transform(Vector2.ZERO, angle, Vector2.ONE)
		draw_texture_rect_region(SWORD_TEX, Rect2(lerpf(-hl - 44.0, hl - SWORD_CELL.x + 8.0, run), -SWORD_CELL.y * 0.5, SWORD_CELL.x, SWORD_CELL.y),
			cell, Color(1, 1, 1, minf(1.0, fade * 1.6)))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


# ---------------------------------------------------------------- TAJO / GIRO
func _draw_slash() -> void:
	var left := duration - _age
	var frame := int(_age * SLASH_FPS) % SLASH_LOOP
	var fading := SLASH_FRAMES - SLASH_LOOP
	if left < fading / SLASH_FPS:
		frame = SLASH_FRAMES - 1 - clampi(int(left * SLASH_FPS), 0, fading - 1)
	var sc := radius / SLASH_RADIUS
	draw_set_transform(Vector2(0, 4), 0.0, Vector2(sc * spin_dir, sc))
	draw_texture_rect_region(SLASH_TEX, Rect2(-SLASH_CELL * 0.5, SLASH_CELL),
		Rect2(Vector2(frame * SLASH_CELL.x, 0), SLASH_CELL))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


# ---------------------------------------------------------------- HUESOS
func _draw_bones() -> void:
	var t := _age - delay
	var frame := 0
	if t < 0.0:
		frame = mini(int(_age / maxf(delay, 0.01) * BONES_WARN), BONES_WARN - 1)
	else:
		var rise := BONES_FRAMES - BONES_WARN
		frame = BONES_WARN + mini(int(t / BONES_TIME * rise), rise - 1)
	var sc := radius / BONES_RADIUS
	draw_set_transform(STRIKE_FEET, 0.0, Vector2(sc * (-1.0 if _seed % 2 == 0 else 1.0), sc))
	draw_texture_rect_region(BONES_TEX, Rect2(-BONES_GROUND, BONES_CELL),
		Rect2(Vector2(frame * BONES_CELL.x, 0), BONES_CELL))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
