extends Node2D

# Lanzas que salen del suelo a ritmo fijo. Asoman un momento antes de salir.
# Hoja creada con tools/make_field_props.gd.

const TEX := preload("res://assets/world/spears.png")
const PERIOD := 2.6
const WARN_AT := 1.4
const OUT_AT := 1.85
const BACK_AT := 2.4
const DAMAGE := 12
const FEET := Vector2(0, 24)  # los pies del jugador, respecto a su centro

var offset := 0.0  # desfase, para que no salgan todas a la vez

var _age := 0.0
var _sprite: Sprite2D


func _ready() -> void:
	_age = offset
	_sprite = Sprite2D.new()
	_sprite.texture = TEX
	_sprite.hframes = 5
	_sprite.position = Vector2(0, 5)
	_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(_sprite)


func _physics_process(delta: float) -> void:
	_age = fmod(_age + delta, PERIOD)
	if _age < WARN_AT:
		_sprite.frame = 0
	elif _age < OUT_AT:
		_sprite.frame = 1
	elif _age < BACK_AT:
		_sprite.frame = 2 if _age < OUT_AT + 0.05 else 3
	else:
		_sprite.frame = 4
	# Tapan a los personajes solo cuando estan fuera.
	z_index = 0 if _sprite.frame >= 2 else -5
	if _sprite.frame != 3:
		return
	var player = get_tree().get_first_node_in_group("player")
	if player == null:
		return
	var off: Vector2 = player.global_position + FEET - (global_position + Vector2(0, 24))
	if absf(off.x) < 34.0 and absf(off.y) < 24.0:
		player.take_damage(DAMAGE, global_position)
