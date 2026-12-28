extends Node

# Peso de los golpes: pausa breve, enemigo en blanco, destello en cruz, petalos
# y sacudida de camara. Solo es aspecto y ritmo: no cambia daño ni alcance.
# Lo crea torre/main.gd (y con el, overworld.gd); player.gd y enemy.gd lo llaman
# por "active", que es null en las escenas que no lo llevan.

const SLASH := preload("res://efectos/tajo.gdshader")
const FLASH := preload("res://efectos/destello.gdshader")
const OUTLINE := preload("res://efectos/silueta.gdshader")
const PLAYER_LINE := Color(0.62, 0.95, 1.0)
const ENEMY_LINE := Color(1.0, 0.42, 0.42, 0.85)
const WHITE_TIME := 0.09
const SHAKE := Vector2(13, 9)
const SHAKE_FADE := 2.6      # sacudida que se pierde por segundo
const PUSH := 330.0          # empujon al enemigo comun
const STOP_HIT := 0.06
const STOP_KILL := 0.11
const STOP_HURT := 0.09
const SLOW := 0.03
const STOP_LAST := 0.42   # el que limpia la sala: camara lenta y un poco mas cerca
const SLOW_LAST := 0.22
const ZOOM_LAST := 0.14

static var active: Node = null

var camera: Camera2D
var player: Node2D
var colors: Array = [Color(0.96, 0.28, 0.33), Color(0.72, 0.12, 0.25), Color(1.0, 0.6, 0.48)]  # lo que salta, segun la zona

var trauma := 0.0
var _kick := Vector2.ZERO
var _zoom := 0.0
var _left := 0.0  # segundos reales que quedan de pausa
var _stopped := false
var _before := 1.0
var _scale := 1.0  # velocidad con la que se mide el proximo delta
var _flashes := {}  # material -> tween que le quita el blanco
var _clock := 0.0
var _swing := 1.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS  # la pausa del golpe acaba aunque se abra la tienda
	active = self
	_dress_player()


# Sala nueva: nada de la anterior sigue moviendose.
func reset() -> void:
	_restore()
	trauma = 0.0
	_kick = Vector2.ZERO
	_zoom = 0.0
	_flashes.clear()
	camera.offset = Vector2.ZERO
	camera.zoom = Vector2.ONE


func _exit_tree() -> void:
	_restore()
	if active == self:
		active = null


func _process(delta: float) -> void:
	# En tiempo real: la pausa del golpe no frena ni su propio final ni la sacudida.
	# delta se calculo con la velocidad que habia al empezar el fotograma, no con la
	# que haya puesto un golpe a mitad de el.
	var dt := delta / maxf(_scale, 0.001)
	if _left > 0.0:
		_left -= dt
		if _left <= 0.0:
			_restore()
	_scale = Engine.time_scale
	if _zoom > 0.0 and _left <= 0.0:
		_zoom = maxf(0.0, _zoom - dt * 0.4)
		camera.zoom = Vector2.ONE * (1.0 + _zoom)
	if trauma <= 0.0 and _kick == Vector2.ZERO:
		return
	trauma = maxf(0.0, trauma - SHAKE_FADE * dt)
	_clock += dt * 34.0
	_kick = _kick.move_toward(Vector2.ZERO, 90.0 * dt)
	camera.offset = (SHAKE * Vector2(sin(_clock * 1.7), sin(_clock * 2.3)) * trauma * trauma + _kick).round()


func stop(seconds: float, slow := SLOW) -> void:
	if not _stopped:
		_before = Engine.time_scale
		_stopped = true
	_left = maxf(_left, seconds)
	Engine.time_scale = minf(_before, slow)


func _restore() -> void:
	if _stopped:
		Engine.time_scale = _before
		_stopped = false
		_left = 0.0


func shake(amount: float, kick := Vector2.ZERO) -> void:
	trauma = minf(1.0, trauma + amount)
	_kick = kick


# --- Lo que llaman player.gd y enemy.gd
func slash(aim: Vector2, attack_range: float) -> void:
	_swing = -_swing
	var quad := _quad(SLASH, 256.0, player.global_position + Vector2(0, -6), 0.24)
	quad.material.set_shader_parameter("aim", aim.angle())
	quad.material.set_shader_parameter("side", _swing)
	quad.material.set_shader_parameter("radius", minf(62.0, attack_range * 0.5 + 14.0))


# Un critico pesa como un golpe mortal.
func hit(enemy: Node2D, dir: Vector2, kills: bool, crit := false) -> void:
	var heavy := kills or crit
	var at := enemy.global_position + Vector2(0, -10)
	stop(STOP_KILL if heavy else STOP_HIT)
	shake(0.55 if heavy else 0.34, dir * (9.0 if heavy else 5.0))
	_whiten(enemy)
	var quad := _quad(FLASH, 400.0, at, 0.26 if heavy else 0.18)
	quad.material.set_shader_parameter("angle", dir.angle() + PI * 0.5 + randf_range(-0.35, 0.35))
	quad.material.set_shader_parameter("reach", 98.0 if heavy else 62.0)
	_petals(at, dir, 26 if heavy else 9)
	if not enemy.is_boss:
		enemy._knockback = dir * PUSH


# El ultimo enemigo de la sala.
func finish() -> void:
	stop(STOP_LAST, SLOW_LAST)
	_zoom = ZOOM_LAST
	camera.zoom = Vector2.ONE * (1.0 + _zoom)


func hurt(dir: Vector2) -> void:
	stop(STOP_HURT)
	shake(0.7, dir * 10.0)


func _quad(shader: Shader, side: float, at: Vector2, seconds: float) -> ColorRect:
	var quad := ColorRect.new()
	quad.size = Vector2(side, side)
	quad.position = (at - quad.size * 0.5).round()
	quad.z_index = 7
	quad.mouse_filter = Control.MOUSE_FILTER_IGNORE
	quad.material = ShaderMaterial.new()
	quad.material.shader = shader
	quad.add_to_group("fx")
	player.get_parent().add_child(quad)
	var tween := quad.create_tween()
	tween.tween_method(func(t: float) -> void: quad.material.set_shader_parameter("progress", t), 0.0, 1.0, seconds)
	tween.tween_callback(quad.queue_free)
	return quad


# Contorno rojo claro: de un vistazo, quien es enemigo sobre cualquier suelo.
func dress(enemy: Node2D) -> void:
	if enemy.sprite.material == null:
		enemy.sprite.material = _outline(ENEMY_LINE)


func _outline(line: Color) -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = OUTLINE
	mat.set_shader_parameter("line", line)
	return mat


func _whiten(enemy: Node2D) -> void:
	dress(enemy)
	var sprite: CanvasItem = enemy.sprite
	var mat := sprite.material as ShaderMaterial
	if mat == null or mat.shader != OUTLINE:
		return  # ya lleva otro efecto
	mat.set_shader_parameter("white", 1.0)
	if _flashes.has(mat) and _flashes[mat].is_valid():
		_flashes[mat].kill()
	var tween := sprite.create_tween()
	_flashes[mat] = tween
	tween.tween_interval(WHITE_TIME)
	tween.tween_callback(func() -> void: mat.set_shader_parameter("white", 0.0))


func _petals(at: Vector2, dir: Vector2, amount: int) -> void:
	var burst := CPUParticles2D.new()
	burst.position = at
	burst.z_index = 6
	burst.one_shot = true
	burst.explosiveness = 1.0
	burst.amount = amount
	burst.lifetime = 0.6
	burst.direction = dir if dir != Vector2.ZERO else Vector2.UP
	burst.spread = 55.0 if amount < 20 else 180.0
	burst.gravity = Vector2(0, 260)
	burst.initial_velocity_min = 90.0
	burst.initial_velocity_max = 330.0
	burst.damping_min = 180.0
	burst.damping_max = 320.0
	burst.scale_amount_min = 3.0
	burst.scale_amount_max = 6.0
	var ramp := Gradient.new()
	ramp.interpolation_mode = Gradient.GRADIENT_INTERPOLATE_CONSTANT
	ramp.offsets = PackedFloat32Array([0.0, 0.4, 0.8])
	ramp.colors = PackedColorArray(colors)
	burst.color_initial_ramp = ramp
	burst.add_to_group("fx")
	player.get_parent().add_child(burst)
	burst.emitting = true
	burst.finished.connect(burst.queue_free)


# El samurai es oscuro: contorno claro y un poco de luz para no perderlo de vista.
func _dress_player() -> void:
	var light := Sprite2D.new()
	light.texture = preload("res://assets/environment/glow.png")
	light.modulate = Color(0.5, 0.8, 1.0, 0.3)
	light.scale = Vector2(3.4, 3.4)
	light.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	light.show_behind_parent = true
	light.material = CanvasItemMaterial.new()
	light.material.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	player.add_child(light)
	player.sprite.material = _outline(PLAYER_LINE)
