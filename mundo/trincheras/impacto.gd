extends Node

# Peso de los golpes: pausa breve, enemigo en blanco, destello en cruz, petalos
# y sacudida de camara. Solo es aspecto y ritmo: no cambia daño ni alcance.
# overworld.gd lo enciende en la sala de muestra (Las Trincheras); mientras esta
# apagado, "active" es null y nadie lo llama.

const SLASH := preload("res://mundo/trincheras/tajo.gdshader")
const FLASH := preload("res://mundo/trincheras/destello.gdshader")
const OUTLINE := preload("res://mundo/trincheras/silueta.gdshader")
const PLAYER_LINE := Color(0.62, 0.95, 1.0)
const WHITE_TIME := 0.09
const SHAKE := Vector2(13, 9)
const SHAKE_FADE := 2.6      # sacudida que se pierde por segundo
const PUSH := 330.0          # empujon al enemigo comun
const STOP_HIT := 0.06
const STOP_KILL := 0.11
const STOP_HURT := 0.09
const PETALS: Array[Color] = [Color(0.96, 0.28, 0.33), Color(0.72, 0.12, 0.25), Color(1.0, 0.6, 0.48)]

static var active: Node = null

var camera: Camera2D
var player: Node2D
var enabled := false:
	set(value):
		enabled = value
		active = self if value else null
		_dress_player()
		if not value:
			_restore()
			trauma = 0.0
			_kick = Vector2.ZERO
			_flashes.clear()
			if camera:
				camera.offset = Vector2.ZERO

var trauma := 0.0
var _kick := Vector2.ZERO
var _left := 0.0  # segundos reales que quedan de pausa
var _stopped := false
var _before := 1.0
var _scale := 1.0  # velocidad con la que se mide el proximo delta
var _flashes := {}  # material -> tween que le quita el blanco
var _clock := 0.0
var _swing := 1.0
var _player_light: Sprite2D


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS  # la pausa del golpe acaba aunque se abra la tienda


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
	if trauma <= 0.0 and _kick == Vector2.ZERO:
		return
	trauma = maxf(0.0, trauma - SHAKE_FADE * dt)
	_clock += dt * 34.0
	_kick = _kick.move_toward(Vector2.ZERO, 90.0 * dt)
	camera.offset = (SHAKE * Vector2(sin(_clock * 1.7), sin(_clock * 2.3)) * trauma * trauma + _kick).round()


func stop(seconds: float) -> void:
	if not _stopped:
		_before = Engine.time_scale
		_stopped = true
	_left = maxf(_left, seconds)
	Engine.time_scale = minf(Engine.time_scale, 0.03)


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


func hit(enemy: Node2D, dir: Vector2, kills: bool) -> void:
	var at := enemy.global_position + Vector2(0, -10)
	stop(STOP_KILL if kills else STOP_HIT)
	shake(0.55 if kills else 0.34, dir * (9.0 if kills else 5.0))
	_whiten(enemy)
	var quad := _quad(FLASH, 400.0, at, 0.26 if kills else 0.18)
	quad.material.set_shader_parameter("angle", dir.angle() + PI * 0.5 + randf_range(-0.35, 0.35))
	quad.material.set_shader_parameter("reach", 98.0 if kills else 62.0)
	_petals(at, dir, 26 if kills else 9)
	if not enemy.is_boss:
		enemy._knockback = dir * PUSH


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


func _whiten(enemy: Node2D) -> void:
	var sprite: CanvasItem = enemy.sprite
	var mat := sprite.material as ShaderMaterial
	if mat == null or mat.shader != OUTLINE:
		if sprite.material != null:
			return  # ya lleva otro efecto
		mat = ShaderMaterial.new()
		mat.shader = OUTLINE
		sprite.material = mat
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
	var colors := Gradient.new()
	colors.interpolation_mode = Gradient.GRADIENT_INTERPOLATE_CONSTANT
	colors.offsets = PackedFloat32Array([0.0, 0.4, 0.8])
	colors.colors = PackedColorArray(PETALS)
	burst.color_initial_ramp = colors
	burst.add_to_group("fx")
	player.get_parent().add_child(burst)
	burst.emitting = true
	burst.finished.connect(burst.queue_free)


# El samurai es oscuro: contorno claro y un poco de luz para no perderlo de vista.
func _dress_player() -> void:
	if player == null:
		return
	if _player_light == null:
		_player_light = Sprite2D.new()
		_player_light.texture = preload("res://assets/environment/glow.png")
		_player_light.modulate = Color(0.5, 0.8, 1.0, 0.3)
		_player_light.scale = Vector2(3.4, 3.4)
		_player_light.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		_player_light.show_behind_parent = true
		_player_light.material = CanvasItemMaterial.new()
		_player_light.material.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		player.add_child(_player_light)
	_player_light.visible = enabled
	if enabled:
		var mat := ShaderMaterial.new()
		mat.shader = OUTLINE
		mat.set_shader_parameter("line", PLAYER_LINE)
		player.sprite.material = mat
	else:
		player.sprite.material = null
