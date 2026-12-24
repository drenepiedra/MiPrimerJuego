extends Node2D

# Zonas de peligro y efectos de los jefes:
#  - "vortex": charco tóxico que telegrafía y luego daña por ticks (Luna Maldita).
#  - "eruption": grieta que telegrafía y erupciona:
#        variant "crystal" -> cristales rosas (Gólem Cristalino)
#        variant "fire"    -> llamarada y grieta de lava (Bestia Voraz)
#  - "portal": efecto visual de portal violeta (Espectro Arcano).
#  - "sword": espada de luz con pasillo telegrafiado y tajo (Ángel Celestial).
#  - "strike": diana roja en el piso y algo que cae encima (tools/make_ground_strike.gd):
#        variant "rock" (Gólem), "arcane" (Espectro) o "moon" (Luna)
#  - "slash": efecto visual de tajos/giros de guadaña (Esqueleto Espectral).
#  - "bones": huesos que brotan del piso tras una grieta roja (Esqueleto Espectral).
#    Las hojas de estos dos salen de tools/make_skeleton_fx.gd.
#  - "leap": diana donde va a caer el salto del Esqueleto; el golpe lo da al aterrizar.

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
var _spikes: Array = []
var _glow: Sprite2D
var _air: Node2D  # lo que va por encima de los personajes


func _ready() -> void:
	add_to_group("hazards")
	z_index = 0
	_phase = randf() * TAU
	_seed = int(absf(global_position.x) * 13.0 + absf(global_position.y) * 7.0) + 11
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
			if variant == "crystal":
				_build_spikes()
			else:
				texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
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
			texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			_air = Node2D.new()
			_air.z_index = 5
			_air.draw.connect(_draw_strike_air)
			add_child(_air)
		"slash":
			_glow.position = Vector2(0, 6)
			_glow.scale = Vector2.ONE * (radius / 24.0)
			_glow.modulate = Color(color.r, color.g, color.b, 0.35)
			texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		"bones":
			_glow.position = STRIKE_FEET
			_glow.scale = Vector2(1.0, STRIKE_SQUASH) * (radius / 14.0)
			_glow.modulate = Color(color, 0.0)
			texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		"leap":
			_glow.position = STRIKE_FEET
			_glow.scale = Vector2(1.0, STRIKE_SQUASH) * (radius / 16.0)
			_glow.modulate = Color(1.0, 0.3, 0.18, 0.0)
			texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST


func _build_spikes() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = _seed
	for i in 9:
		var sp := {
			"pos": Vector2(rng.randf_range(-radius * 0.58, radius * 0.58), rng.randf_range(-radius * 0.22, radius * 0.28)),
			"h": rng.randf_range(radius * 0.62, radius * 1.25),
			"w": rng.randf_range(radius * 0.11, radius * 0.2),
			"lean": rng.randf_range(-0.32, 0.32),
		}
		_spikes.append(sp)
	_spikes.sort_custom(func(a, b): return float(a["pos"].y) > float(b["pos"].y))


func _process(delta: float) -> void:
	if is_instance_valid(follow) and follow.is_frozen():
		return  # el tajo se congela con su dueño
	_age += delta
	_phase += delta
	match mode:
		"eruption":
			var total := delay + (0.5 if variant == "crystal" else FLAME_TIME)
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
			var total := delay + 0.34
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
	var a := 1.0
	var prog := clampf(_age / maxf(delay, 0.01), 0.0, 1.0)
	var active := _age >= delay
	if not active:
		a = 0.4 + 0.6 * prog
	elif _age > total:
		a = clampf(1.0 - (_age - total) / 0.28, 0.0, 1.0)
	draw_set_transform(Vector2(0, 10), 0.0, Vector2(1.0, 0.58))
	var pulse := 1.0 + 0.03 * sin(_phase * 7.0)
	var rr := radius * pulse
	if not active:
		# Telegrafía: anillo de peligro + relleno que crece.
		draw_circle(Vector2.ZERO, radius, Color(color.r, color.g, color.b, 0.08 * a))
		draw_circle(Vector2.ZERO, radius * prog * 0.96, Color(color.r, color.g, color.b, 0.22 * a))
		draw_arc(Vector2.ZERO, radius, 0.0, TAU, 48, Color(color.r, color.g, color.b, 0.95 * a), 4.0, true)
		draw_arc(Vector2.ZERO, radius * 0.55, -PI * 0.5, -PI * 0.5 + TAU * prog, 32, Color(0.85, 1.0, 0.72, 0.9 * a), 3.0, true)
	else:
		draw_circle(Vector2.ZERO, rr, Color(color.r, color.g, color.b, 0.27 * a))
		draw_circle(Vector2.ZERO, rr * 0.66, Color(0.72, 1.0, 0.55, 0.18 * a))
		draw_arc(Vector2.ZERO, rr, 0.0, TAU, 48, Color(0.62, 1.0, 0.55, 0.95 * a), 5.0, true)
		draw_arc(Vector2.ZERO, rr * 0.84, _phase * 2.2, _phase * 2.2 + 2.0, 20, Color(0.85, 1.0, 0.7, 0.85 * a), 3.0, true)
		draw_arc(Vector2.ZERO, rr * 0.84, _phase * 2.2 + PI, _phase * 2.2 + PI + 2.0, 20, Color(0.85, 1.0, 0.7, 0.85 * a), 3.0, true)
		for i in 3:
			var start := _phase * (2.4 + float(i) * 0.5) + float(i) * TAU / 3.0
			draw_arc(Vector2.ZERO, rr * (0.66 - float(i) * 0.16), start, start + 1.7, 16, Color(0.82, 1.0, 0.66, 0.9 * a), 3.0, true)
		for i in 6:
			var ang := -_phase * 1.8 + float(i) * TAU / 6.0
			var rd := rr * (0.42 + 0.14 * float(i % 3))
			var p := Vector2(cos(ang), sin(ang)) * rd
			draw_circle(p, 3.0 + 0.8 * sin(_phase * 6.0 + float(i)), Color(0.88, 1.0, 0.75, 0.9 * a))
		draw_circle(Vector2.ZERO, rr * 0.16, Color(0.92, 1.0, 0.82, 0.55 * a))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


# ---------------------------------------------------------------- ERUPCIÓN DE CRISTAL
func _draw_crystal_eruption() -> void:
	var t := _age - delay
	if t < 0.0:
		var prog := clampf(_age / maxf(delay, 0.01), 0.0, 1.0)
		var pulse := 0.5 + 0.5 * sin(_age * 22.0)
		draw_set_transform(Vector2(0, 10), 0.0, Vector2(1.0, 0.56))
		draw_circle(Vector2.ZERO, radius, Color(color.r, color.g, color.b, 0.12 + 0.12 * prog))
		draw_circle(Vector2.ZERO, radius * prog, Color(color.r, color.g, color.b, 0.2))
		draw_arc(Vector2.ZERO, radius, 0.0, TAU, 56, Color(color.r, color.g, color.b, 0.75 + 0.25 * pulse), 4.0, true)
		draw_arc(Vector2.ZERO, radius * (0.3 + 0.7 * prog), 0.0, TAU, 40, Color(1.0, 0.85, 1.0, 0.6), 2.0, true)
		for i in 4:
			var ang := _age * 3.0 + float(i) * TAU / 4.0
			var p0 := Vector2(cos(ang), sin(ang)) * radius
			draw_line(p0 * 0.78, p0, Color(1.0, 0.8, 0.98, 0.8), 3.0, true)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		return
	var fade := clampf(1.0 - (t - 0.24) / 0.26, 0.0, 1.0)
	var rise := clampf(t / 0.09, 0.0, 1.0)
	draw_set_transform(Vector2(0, 12), 0.0, Vector2(1.0, 0.56))
	draw_circle(Vector2.ZERO, radius * (0.55 + 0.45 * rise), Color(1.0, 0.62, 0.95, 0.34 * fade))
	draw_arc(Vector2.ZERO, radius * (0.8 + 0.25 * rise), 0.0, TAU, 56, Color(1.0, 0.72, 0.98, 0.9 * fade), 5.0, true)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	if fade <= 0.0 or rise <= 0.08:
		return
	for sp in _spikes:
		var base: Vector2 = sp["pos"]
		var h: float = float(sp["h"]) * rise
		var w: float = float(sp["w"])
		var lean: float = float(sp["lean"])
		var tip := base + Vector2(lean * h, -h)
		var mid_l := base + Vector2(-w * 0.55 + lean * h * 0.45, -h * 0.55)
		var mid_r := base + Vector2(w * 0.55 + lean * h * 0.45, -h * 0.5)
		var poly := PackedVector2Array([
			base + Vector2(-w, 0), mid_l, tip, mid_r, base + Vector2(w, 0),
		])
		draw_colored_polygon(poly, Color(1.0, 0.42, 0.88, fade))
		draw_polyline(PackedVector2Array([poly[0], poly[1], poly[2], poly[3], poly[4]]), Color(0.42, 0.08, 0.42, fade), 2.0, true)
		var inner := PackedVector2Array([
			base + Vector2(-w * 0.3, -h * 0.05), base + Vector2(-w * 0.05, -h * 0.68), tip,
		])
		draw_colored_polygon(inner, Color(1.0, 0.86, 1.0, 0.9 * fade))
		draw_circle(base + Vector2(0, 2), w * 0.9, Color(0.95, 0.55, 1.0, 0.55 * fade))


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
	var fade := clampf((duration - _age) / 0.26, 0.0, 1.0)
	var a := grow * fade
	var sc := 0.35 + 0.65 * grow
	draw_set_transform(Vector2(0, 6), 0.0, Vector2(sc, sc * 0.74))
	# Fondo oscuro del portal.
	draw_circle(Vector2.ZERO, radius * 0.8, Color(0.06, 0.02, 0.12, 0.92 * a))
	draw_arc(Vector2.ZERO, radius * 0.86, 0.0, TAU, 44, Color(color.r, color.g, color.b, 0.95 * a), 6.0, true)
	draw_arc(Vector2.ZERO, radius * 1.0, _phase * 2.6, _phase * 2.6 + 2.0, 22, Color(0.86, 0.72, 1.0, 0.9 * a), 4.0, true)
	draw_arc(Vector2.ZERO, radius * 1.0, _phase * 2.6 + PI, _phase * 2.6 + PI + 2.0, 22, Color(0.86, 0.72, 1.0, 0.9 * a), 4.0, true)
	for i in 3:
		var st := -_phase * (2.2 + float(i) * 0.6) + float(i) * TAU / 3.0
		draw_arc(Vector2.ZERO, radius * (0.56 - float(i) * 0.13), st, st + 1.9, 16, Color(0.78, 0.55, 1.0, 0.85 * a), 3.0, true)
	draw_circle(Vector2.ZERO, radius * 0.2, Color(0.93, 0.84, 1.0, 0.85 * a))
	for i in 5:
		var ang := _phase * 2.2 + float(i) * TAU / 5.0
		var p := Vector2(cos(ang), sin(ang)) * radius * 0.94
		draw_circle(p, 3.2, Color(0.9, 0.78, 1.0, 0.9 * a))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


# ---------------------------------------------------------------- ESPADA DE LUZ
func _draw_sword() -> void:
	var t := _age - delay
	draw_set_transform(Vector2.ZERO, angle, Vector2.ONE)
	var hl := length * 0.5
	var hw := width * 0.5
	if t < 0.0:
		var prog := clampf(_age / maxf(delay, 0.01), 0.0, 1.0)
		var pulse := 0.5 + 0.5 * sin(_age * 24.0)
		# Pasillo de advertencia.
		draw_rect(Rect2(-hl, -hw, length, width), Color(1.0, 0.82, 0.4, 0.08 + 0.1 * prog), true)
		draw_line(Vector2(-hl, -hw), Vector2(hl, -hw), Color(1.0, 0.86, 0.5, 0.75 + 0.25 * pulse), 2.0, true)
		draw_line(Vector2(-hl, hw), Vector2(hl, hw), Color(1.0, 0.86, 0.5, 0.75 + 0.25 * pulse), 2.0, true)
		draw_line(Vector2(-hl, 0), Vector2(hl, 0), Color(1.0, 0.95, 0.8, 0.3 + 0.3 * prog), 1.5, true)
		# La hoja se va formando a lo largo del pasillo.
		var sweep := -hl + length * prog
		draw_line(Vector2(-hl, 0), Vector2(sweep, 0), Color(1.0, 0.92, 0.65, 0.55), 3.0, true)
		draw_circle(Vector2(sweep, 0), 5.0 + 2.0 * pulse, Color(1.0, 0.97, 0.85, 0.95))
		draw_circle(Vector2(sweep, 0), 2.4, Color(1, 1, 1, 1))
		draw_circle(Vector2(-hl, 0), 3.5, Color(1.0, 0.86, 0.5, 0.9))
		draw_circle(Vector2(hl, 0), 3.5, Color(1.0, 0.86, 0.5, 0.9))
	else:
		var fade := clampf(1.0 - t / 0.34, 0.0, 1.0)
		# Destello de impacto.
		draw_circle(Vector2.ZERO, width * (1.4 + t * 5.0), Color(1.0, 0.88, 0.55, 0.22 * fade))
		# Hoja de luz (lente convexa).
		var blade := PackedVector2Array([
			Vector2(hl, 0), Vector2(hl - 30.0, hw * 0.95), Vector2(0, hw * 1.15),
			Vector2(-hl + 30.0, hw * 0.95), Vector2(-hl, 0), Vector2(-hl + 30.0, -hw * 0.95),
			Vector2(0, -hw * 1.15), Vector2(hl - 30.0, -hw * 0.95),
		])
		draw_colored_polygon(blade, Color(1.0, 0.82, 0.38, 0.95 * fade))
		var core := PackedVector2Array([
			Vector2(hl * 0.86, 0), Vector2(0, hw * 0.52), Vector2(-hl * 0.86, 0), Vector2(0, -hw * 0.52),
		])
		draw_colored_polygon(core, Color(1.0, 0.97, 0.82, 0.98 * fade))
		draw_line(Vector2(-hl * 0.7, 0), Vector2(hl * 0.7, 0), Color(1, 1, 1, 0.95 * fade), 3.0, true)
		# Destello perpendicular.
		draw_line(Vector2(0, -hw * 2.6), Vector2(0, hw * 2.6), Color(1.0, 0.95, 0.75, 0.8 * fade), 2.0, true)
		draw_circle(Vector2.ZERO, hw * 0.45, Color(1, 1, 1, 0.95 * fade))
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
