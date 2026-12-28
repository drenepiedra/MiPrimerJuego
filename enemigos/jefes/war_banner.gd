extends Node2D

# Estandarte del Portaestandarte: una diana marca donde cae, se clava en el
# suelo y se queda ardiendo hasta que estalla (solo o cuando él lo ordena).
# Hojas creadas con tools/make_field_props.gd.

const BANNER := preload("res://assets/world/banner_red.png")
const EMBER := preload("res://efectos/ember.tres")
const BURST := preload("res://assets/world/spirit_burst.png")
const WISP := preload("res://assets/world/wisp.png")
const MARK := preload("res://assets/environment/strike_mark.png")
const MARK_CELL := Vector2(72, 44)
const FALL_TIME := 0.22
const FALL_HEIGHT := 420.0
const LAND_RADIUS := 42.0
const BURST_SIZE := Vector2(84, 50)  # medio ancho y medio alto del estallido
const BURST_TIME := 0.5
const WARN_TIME := 0.75
const STAND_TIME := 8.0
const FEET := Vector2(0, 24)

var damage := 14
var delay := 0.85  # lo que tarda en caer
var planted := false

var _age := 0.0
var _boom := INF  # momento en que estalla
var _done := false
var _mark: Sprite2D
var _banner: Sprite2D
var _wisps: Array[Sprite2D] = []


func _ready() -> void:
	add_to_group("hazards")
	add_to_group("war_banners")
	_mark = _sprite(MARK, FEET)
	_mark.region_enabled = true
	_mark.scale = Vector2(1.5, 1.5)
	_mark.z_index = -1
	_banner = _sprite(BANNER, Vector2(24, 24 - 60))
	_banner.hframes = 8
	_banner.visible = false
	SeeThrough.attach(_banner, self)


func _sprite(tex: Texture2D, at: Vector2) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = tex
	s.position = at
	s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(s)
	return s


# Estalla tras el aviso.
func detonate(wait := 0.0) -> void:
	if planted and not _done:
		_boom = minf(_boom, _age + WARN_TIME + wait)


func _physics_process(delta: float) -> void:
	if _done:
		return
	_age += delta
	if not planted:
		var open := mini(5, int(_age / 0.06))
		var frame := open if open < 5 else 6 + int(_age * 10.0) % 2
		_mark.region_rect = Rect2(Vector2(frame * MARK_CELL.x, 0), MARK_CELL)
		_banner.visible = _age > delay - FALL_TIME
		_banner.position.y = -36.0 - FALL_HEIGHT * clampf((delay - _age) / FALL_TIME, 0.0, 1.0)
		if _age >= delay:
			_plant()
		return
	_banner.frame = int(_age * 9.0) % 8
	var left := _boom - _age
	for i in _wisps.size():
		_wisps[i].frame = int(_age * 11.0 + i * 2) % 6
		# Las llamas crecen al avisar.
		_wisps[i].scale = Vector2.ONE * (0.6 if left > WARN_TIME else 0.6 + 0.8 * (1.0 - left / WARN_TIME))
	if left < WARN_TIME:
		_banner.modulate = Color(2.6, 2.0, 1.6) if int(_age * 14.0) % 2 == 0 else Color.WHITE
	if left <= 0.0:
		_burst()


func _plant() -> void:
	planted = true
	_boom = _age + STAND_TIME
	_mark.queue_free()
	Audio.play_sfx("door", 1.3)
	for x in [-20, 0, 20]:
		var flame := _sprite(WISP, FEET + Vector2(x, -10 + absf(x) * 0.2))
		flame.hframes = 6
		flame.material = EMBER
		_wisps.append(flame)
	_hurt(Vector2(LAND_RADIUS, LAND_RADIUS * 0.7))


func _burst() -> void:
	_done = true
	_banner.visible = false
	for w in _wisps:
		w.visible = false
	Audio.play_sfx("boss", 1.6)
	_hurt(BURST_SIZE)
	var fire := _sprite(BURST, FEET + Vector2(0, -18))
	fire.hframes = 9
	fire.material = EMBER
	var tween := create_tween()
	tween.tween_property(fire, "frame", 8, BURST_TIME)
	tween.finished.connect(queue_free)


func _hurt(size: Vector2) -> void:
	var player = get_tree().get_first_node_in_group("player")
	if player != null and ((player.global_position - global_position) / size).length() < 1.0:
		player.take_damage(damage, global_position)
