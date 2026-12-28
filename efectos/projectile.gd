extends Node2D

# Proyectil generico: shuriken del jugador (friendly) u orbe enemigo.

const Arena := preload("res://torre/arena.gd")
const Catalog := preload("res://interfaz/catalog.gd")
const SHURIKEN_SPIN := 22.0  # radianes por segundo
# Orbes de los enemigos: hojas de tools/export_fx.mjs, segun el estilo.
const Fx := preload("res://efectos/fx.gd")
const ORB_FX := {"": "orb_pink", "violet": "orb_violet", "green": "orb_green", "blue": "orb_blue"}
const ORB_SIZE := 0.75  # la hoja respecto a orb_scale
# Fuego de la Bestia: hojas creadas con tools/make_beast_fire.gd.
const FIREBALL := preload("res://assets/projectiles/fireball.png")
const FIREBALL_FRAMES := 8
const FIREBALL_FPS := 16.0
const FIREBALL_OFFSET := Vector2(-11, 0)  # centra la cabeza, no la cola
const FIRE_BURST := preload("res://assets/projectiles/fireball_burst.png")
const FIRE_BURST_FRAMES := 7
const FIRE_BURST_TIME := 0.32
# Campo de las Banderas Rotas: hojas creadas con tools/make_field_props.gd.
const ARROW := preload("res://assets/world/arrow.png")
const WAVE := preload("res://assets/world/wave.png")
const WAVE_FRAMES := 4
# Zonas nuevas: hojas creadas con tools/make_zone_props.gd.
const ZONE_SHOTS := {
	"ice": {"tex": preload("res://assets/world/zonas/ice_shard.png"), "glow": Color(0.36, 0.7, 1.0, 0.55), "pop": "orb_blue_pop"},
	"silk": {"tex": preload("res://assets/world/zonas/silk_ball.png"), "glow": Color(0.86, 0.9, 1.0, 0.35), "pop": "poof"},
}
const ZONE_SHOT_FRAMES := 4
const EMBER := preload("res://efectos/ember.tres")
const GLOW := preload("res://assets/environment/glow.png")
const CRATE_LAYER := 8  # capa fisica 4: solo las cajas, que paran los disparos

var friendly := true
var damage := 10
var velocity := Vector2.ZERO
var lifetime := 2.5
var spin := 0.0
var style := ""
var orb_scale := 1.6
var wobble := 0.0
var chills := false  # Aliento Helado: el shuriken deja helado a quien toca
var reach := 22.0  # distancia a la que alcanza al jugador

var _age := 0.0
var _blocked := false
var _base_dir := Vector2.RIGHT
var _base_speed := 0.0
var _wobble_phase := 0.0
var _glow: Sprite2D
var _glow_scale := 1.0
var _embers: CPUParticles2D

@onready var sprite: Sprite2D = $Sprite


func _ready() -> void:
	add_to_group("projectiles")
	_base_dir = velocity.normalized() if velocity.length() > 0.01 else Vector2.RIGHT
	_base_speed = velocity.length()
	_wobble_phase = randf() * TAU
	if friendly:
		# El mismo dibujo, y al mismo tamaño, que el boton de arma.
		sprite.texture = Catalog.ICON_SHEET
		sprite.region_enabled = true
		sprite.region_rect = Catalog.icon_rect("shuriken")
		sprite.scale = Vector2(2.0, 2.0)
	elif ORB_FX.has(style):
		_setup_orb()
	z_index = 4
	var glow_color := Color(0.2, 1.0, 0.95, 0.95) if friendly else Color(1.0, 0.25, 0.9, 0.95)
	var glow_scale := 1.1 if friendly else 1.25
	if not friendly:
		match style:
			"violet":
				glow_color = Color(0.62, 0.36, 1.0, 0.95)
			"green":
				glow_color = Color(0.35, 1.0, 0.42, 0.95)
			"blue":
				glow_color = Color(0.4, 0.72, 1.0, 0.95)
			"fire":
				_setup_fireball()
				glow_color = Color(1.0, 0.42, 0.12, 0.6)
			"arrow":
				sprite.texture = ARROW
				sprite.scale = Vector2(1.5, 1.5)
				sprite.rotation = velocity.angle()
				glow_color = Color(1.0, 0.72, 0.4, 0.3)
			"wave":
				sprite.texture = WAVE
				sprite.hframes = WAVE_FRAMES
				sprite.material = EMBER
				sprite.scale = Vector2.ONE
				sprite.rotation = velocity.angle()
				glow_color = Color(1.0, 0.45, 0.2, 0.7)
				reach = 40.0
			"ice", "silk":
				sprite.texture = ZONE_SHOTS[style]["tex"]
				sprite.hframes = ZONE_SHOT_FRAMES
				sprite.scale = Vector2.ONE * orb_scale * 0.7
				sprite.rotation = velocity.angle()
				glow_color = ZONE_SHOTS[style]["glow"]
		glow_scale = 3.2 if style == "wave" else maxf(1.25, orb_scale * 0.95)

	var gl := Sprite2D.new()
	gl.texture = GLOW
	gl.z_index = -1
	gl.scale = Vector2(glow_scale, glow_scale)
	gl.modulate = glow_color
	gl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	var mat := CanvasItemMaterial.new()
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	gl.material = mat
	add_child(gl)
	move_child(gl, 0)
	_glow = gl
	_glow_scale = glow_scale


func _setup_orb() -> void:
	var data: Dictionary = Fx.Sheets.SHEETS[ORB_FX[style]]
	sprite.texture = data["tex"]
	sprite.hframes = data["cols"]
	sprite.centered = false
	sprite.offset = -data["pivot"]
	sprite.scale = Vector2.ONE * maxf(1.0, orb_scale * ORB_SIZE)
	sprite.rotation = velocity.angle()
	_age = randf()


func _setup_fireball() -> void:
	sprite.texture = FIREBALL
	sprite.hframes = FIREBALL_FRAMES
	sprite.offset = FIREBALL_OFFSET
	sprite.rotation = velocity.angle()
	_age = randf()  # que no ardan todas a la vez
	# Rastro de brasas que se queda flotando por donde pasa.
	_embers = CPUParticles2D.new()
	_embers.local_coords = false
	_embers.amount = 9
	_embers.lifetime = 0.5
	_embers.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
	_embers.emission_sphere_radius = 7.0
	_embers.direction = Vector2.UP
	_embers.spread = 40.0
	_embers.gravity = Vector2(0, -40)
	_embers.initial_velocity_min = 8.0
	_embers.initial_velocity_max = 30.0
	_embers.scale_amount_min = 2.0
	_embers.scale_amount_max = 3.5
	var ramp := Gradient.new()
	ramp.set_color(0, Color(1.0, 0.8, 0.3))
	ramp.set_color(1, Color(0.6, 0.1, 0.08, 0.0))
	ramp.add_point(0.5, Color(0.94, 0.36, 0.1, 0.9))
	_embers.color_ramp = ramp
	add_child(_embers)
	move_child(_embers, 0)


func _animate_fireball() -> void:
	sprite.frame = int(_age * FIREBALL_FPS) % FIREBALL_FRAMES
	sprite.rotation = velocity.angle()
	_glow.scale = Vector2.ONE * _glow_scale * (1.0 + 0.1 * sin(_age * 23.0))


# Fin del disparo: las bolas de fuego y los orbes estallan, el resto desaparece.
func _finish() -> void:
	if not friendly and ORB_FX.has(style):
		Fx.spawn(get_parent(), ORB_FX[style] + "_pop", position, velocity.angle(), sprite.scale.x)
	elif ZONE_SHOTS.has(style):
		Fx.spawn(get_parent(), ZONE_SHOTS[style]["pop"], position, velocity.angle() if style == "ice" else 0.0, 0.8)
	if style != "fire":
		queue_free()
		return
	_blocked = true
	_embers.emitting = false
	sprite.texture = FIRE_BURST
	sprite.hframes = FIRE_BURST_FRAMES
	sprite.frame = 0
	sprite.offset = Vector2.ZERO
	var tween := create_tween().set_parallel()
	tween.tween_property(sprite, "frame", FIRE_BURST_FRAMES - 1, FIRE_BURST_TIME)
	tween.tween_property(_glow, "modulate:a", 0.0, FIRE_BURST_TIME)
	tween.finished.connect(queue_free)


func _process(delta: float) -> void:
	if _blocked:
		return
	_age += delta
	if not friendly and wobble > 0.0:
		# Trayectoria ondulante/errática para las bolas de fuego.
		var ang := deg_to_rad(wobble) * sin(_age * 5.2 + _wobble_phase)
		velocity = _base_dir.rotated(ang) * _base_speed
	if style == "fire":
		_animate_fireball()
	elif not friendly and ORB_FX.has(style):
		sprite.frame = Fx.frame_at(ORB_FX[style], _age)
		sprite.rotation = velocity.angle()
	elif ZONE_SHOTS.has(style):
		sprite.frame = int(_age * 12.0) % ZONE_SHOT_FRAMES
	elif style == "wave":
		sprite.frame = int(_age * 14.0) % WAVE_FRAMES
	var from := position
	position += velocity * delta
	lifetime -= delta
	if friendly:
		spin += SHURIKEN_SPIN * delta
		rotation = spin

	# Fuera de la arena
	if not Arena.inner(40, 40, 40, 32).has_point(position):
		_finish()
		return

	if _hit_crate(from):
		return

	if friendly:
		for e in get_tree().get_nodes_in_group("enemies"):
			if not e.alive:
				continue
			if position.distance_to(e.global_position) < 18.0 + float(e.hit_radius):
				if e.try_block_shot():
					deflect(e.global_position)
					return
				e.take_damage(damage, velocity.normalized())
				if chills:
					_chill(e)
				queue_free()
				return
	else:
		var pl = get_tree().get_first_node_in_group("player")
		if is_instance_valid(pl) and not pl.dead:
			if position.distance_to(pl.global_position) < reach:
				pl.take_damage(damage, position)
				_finish()
				return

	if lifetime <= 0.0:
		_finish()


# Medio segundo quieto, y luego un rato sin que le vuelva a hacer efecto.
func _chill(enemy: Node2D) -> void:
	var now := Time.get_ticks_msec()
	if not enemy.alive or enemy.is_boss or now < int(enemy.get_meta("chill_until", 0)):
		return
	enemy.set_meta("chill_until", now + 2400)
	enemy.freeze(0.6)


# La guadaña del Esqueleto lo rechaza: sale rebotado y se apaga sin hacer daño.
func deflect(from_pos: Vector2) -> void:
	if _blocked:
		return
	_blocked = true
	Audio.play_sfx("hit", 1.9)
	var away := (position - from_pos).normalized().rotated(randf_range(-0.7, 0.7))
	var tween := create_tween().set_parallel()
	tween.tween_property(self, "position", position + away * 110.0, 0.28).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	tween.tween_property(self, "rotation", rotation + 14.0, 0.28)
	tween.tween_property(self, "modulate:a", 0.0, 0.28)
	tween.finished.connect(queue_free)


# Mira todo el tramo recorrido, para que ni los disparos rapidos se cuelen.
func _hit_crate(from: Vector2) -> bool:
	var parent: Node2D = get_parent()
	var query := PhysicsRayQueryParameters2D.create(
		parent.to_global(from), global_position, CRATE_LAYER)
	query.hit_from_inside = true
	var hit := get_world_2d().direct_space_state.intersect_ray(query)
	if hit.is_empty():
		return false
	_blocked = true
	global_position = hit["position"]
	Audio.play_sfx("hit", 1.7)
	if style == "fire" or (not friendly and ORB_FX.has(style)):
		_finish()
		return true
	Fx.spawn(get_parent(), "hit", position, velocity.angle() + PI, 0.8)
	# Destello corto contra la madera antes de desaparecer.
	var tween := create_tween().set_parallel()
	tween.tween_property(self, "scale", scale * 1.6, 0.12)
	tween.tween_property(self, "modulate:a", 0.0, 0.12)
	tween.finished.connect(queue_free)
	return true
