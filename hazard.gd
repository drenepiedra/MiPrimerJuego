extends Node2D

# Zonas de peligro y efectos de los jefes:
#  - "vortex": charco tóxico que telegrafía y luego daña por ticks (Luna Maldita).
#  - "eruption": grieta que telegrafía y erupciona:
#        variant "crystal" -> cristales rosas (Gólem Cristalino)
#        variant "fire"    -> llamarada y grieta de lava (Bestia Voraz)
#  - "portal": efecto visual de portal violeta (Espectro Arcano).
#  - "sword": espada de luz con pasillo telegrafiado y tajo (Ángel Celestial).
#  - "slash": efecto visual de tajos/giros de guadaña (Esqueleto Espectral).

const GLOW_TEX := preload("res://assets/environment/glow.png")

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

var _age := 0.0
var _tick_t := 0.0
var _erupted := false
var _phase := 0.0
var _seed := 0
var _spikes: Array = []
var _glow: Sprite2D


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
		"portal":
			_glow.position = Vector2(0, 6)
			_glow.scale = Vector2.ONE * (radius / 22.0)
			_glow.modulate = Color(color.r, color.g, color.b, 0.55)
		"sword":
			_glow.position = Vector2.ZERO
			_glow.scale = Vector2.ONE * (length / 48.0)
			_glow.modulate = Color(color.r, color.g, color.b, 0.35)
		"slash":
			_glow.position = Vector2(0, 6)
			_glow.scale = Vector2.ONE * (radius / 24.0)
			_glow.modulate = Color(color.r, color.g, color.b, 0.35)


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
	_age += delta
	_phase += delta
	match mode:
		"eruption":
			var total := delay + 0.5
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
		"slash":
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
	if t < 0.0:
		var prog := clampf(_age / maxf(delay, 0.01), 0.0, 1.0)
		var pulse := 0.5 + 0.5 * sin(_age * 24.0)
		draw_set_transform(Vector2(0, 10), 0.0, Vector2(1.0, 0.58))
		draw_circle(Vector2.ZERO, radius, Color(1.0, 0.42, 0.12, 0.14 + 0.1 * prog))
		draw_circle(Vector2.ZERO, radius * prog, Color(1.0, 0.5, 0.15, 0.18))
		draw_arc(Vector2.ZERO, radius, 0.0, TAU, 48, Color(1.0, 0.62, 0.22, 0.8 + 0.2 * pulse), 4.0, true)
		draw_arc(Vector2.ZERO, radius * (0.25 + 0.7 * prog), 0.0, TAU, 36, Color(1.0, 0.85, 0.45, 0.75), 2.0, true)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		# Grietas del suelo.
		for i in 5:
			var ang := float(i) * TAU / 5.0 + 0.4
			var dirv := Vector2(cos(ang), sin(ang) * 0.6)
			var p0 := dirv * radius * 0.15
			var p1 := dirv * radius * 0.55 + dirv.orthogonal() * 8.0
			var p2 := dirv * radius * (0.82 + 0.1 * prog)
			draw_line(p0, p1, Color(0.1, 0.05, 0.04, 0.85), 4.0, true)
			draw_line(p1, p2, Color(1.0, 0.55, 0.2, 0.85), 2.5, true)
		return
	var fade := clampf(1.0 - (t - 0.26) / 0.24, 0.0, 1.0)
	var rise := clampf(t / 0.1, 0.0, 1.0)
	if fade <= 0.0 or rise <= 0.05:
		return
	# Onda de choque y suelo agrietado.
	draw_set_transform(Vector2(0, 10), 0.0, Vector2(1.0, 0.58))
	draw_circle(Vector2.ZERO, radius * (0.6 + 0.4 * rise), Color(1.0, 0.5, 0.15, 0.32 * fade))
	draw_arc(Vector2.ZERO, radius * (0.82 + 0.2 * rise), 0.0, TAU, 48, Color(1.0, 0.7, 0.3, 0.9 * fade), 4.0, true)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	# Lenguas de fuego (triángulos encadenados).
	var rng := RandomNumberGenerator.new()
	rng.seed = _seed
	for i in 7:
		var bx := rng.randf_range(-radius * 0.55, radius * 0.55)
		var by := rng.randf_range(-radius * 0.14, radius * 0.2)
		var fh := rng.randf_range(radius * 0.55, radius * 1.05) * rise
		var fw := rng.randf_range(radius * 0.12, radius * 0.2)
		var sway := sin(_phase * 17.0 + float(i) * 1.7) * fw * 0.45
		var tip := Vector2(bx + sway, by - fh)
		# Llama exterior naranja-roja.
		var o_col := Color(1.0, 0.38, 0.08, 0.92 * fade)
		draw_colored_polygon(PackedVector2Array([Vector2(bx - fw, by), Vector2(bx + sway * 0.4 - fw * 0.28, by - fh * 0.55), tip]), o_col)
		draw_colored_polygon(PackedVector2Array([Vector2(bx + fw, by), tip, Vector2(bx + sway * 0.4 + fw * 0.28, by - fh * 0.55)]), o_col)
		draw_colored_polygon(PackedVector2Array([Vector2(bx - fw, by), Vector2(bx + fw, by), tip]), o_col)
		# Núcleo amarillo.
		var m_col := Color(1.0, 0.82, 0.28, 0.95 * fade)
		draw_colored_polygon(PackedVector2Array([Vector2(bx - fw * 0.58, by - fh * 0.06), Vector2(bx + sway * 0.55, by - fh * 0.8), Vector2(bx + fw * 0.58, by - fh * 0.06)]), m_col)
		# Brillo blanco.
		draw_colored_polygon(PackedVector2Array([Vector2(bx - fw * 0.25, by - fh * 0.08), Vector2(bx + sway * 0.65, by - fh * 0.48), Vector2(bx + fw * 0.25, by - fh * 0.08)]), Color(1.0, 1.0, 0.86, 0.95 * fade))
	# Chispas ascendentes.
	for i in 10:
		var ang := rng.randf_range(0.0, TAU)
		var rd := rng.randf_range(radius * 0.3, radius * 1.1) * (0.6 + 0.4 * rise)
		var sp := Vector2(cos(ang), sin(ang) * 0.75) * rd + Vector2(0, -t * 40.0)
		draw_circle(sp, rng.randf_range(1.8, 3.4), Color(1.0, 0.85, 0.4, 0.9 * fade))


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
	var t := clampf(_age / maxf(duration, 0.01), 0.0, 1.0)
	var fade := 1.0 - t
	var rr := radius * (0.72 + 0.32 * t)
	draw_set_transform(Vector2(0, 4), 0.0, Vector2(1.0, 0.78))
	draw_arc(Vector2.ZERO, rr * 0.94, 0.0, TAU, 40, Color(color.r, color.g, color.b, 0.28 * fade), 4.0, true)
	for i in 3:
		var base := spin_dir * _phase * 7.0 + float(i) * TAU / 3.0
		draw_arc(Vector2.ZERO, rr * 0.86, base, base + 1.15, 16, Color(1.0, 0.28, 0.24, 0.9 * fade), 2.0 + 7.0 * fade, true)
		draw_arc(Vector2.ZERO, rr * 0.8, base + 0.08, base + 1.02, 14, Color(1.0, 0.72, 0.62, 0.95 * fade), 1.0 + 3.0 * fade, true)
		var tip_a := base + 1.15
		var tip_p := Vector2(cos(tip_a), sin(tip_a)) * rr * 0.86
		draw_circle(tip_p, 1.0 + 4.5 * fade, Color(1.0, 0.85, 0.8, 0.9 * fade))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
