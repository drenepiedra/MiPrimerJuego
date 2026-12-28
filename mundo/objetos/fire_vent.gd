extends Node2D

# Grieta de Las Forjas: cada cierto tiempo se pone al rojo y suelta una llamarada.

const TEX := preload("res://assets/world/zonas/vent.png")
const HAZARD := preload("res://efectos/hazard.tscn")
const PERIOD := 3.4
const WARN := 0.75
const DAMAGE := 14
const RADIUS := 42.0
const FEET := Vector2(0, 24)

var offset := 0.0

var _age := 0.0
var _sprite: Sprite2D


func _ready() -> void:
	_age = offset
	z_index = -4
	_sprite = Sprite2D.new()
	_sprite.texture = TEX
	_sprite.hframes = 4
	_sprite.position = FEET
	add_child(_sprite)


func _physics_process(delta: float) -> void:
	_age += delta
	if _age >= PERIOD:
		_age -= PERIOD
		var fire = HAZARD.instantiate()
		fire.mode = "eruption"
		fire.variant = "fire"
		fire.radius = RADIUS
		fire.delay = WARN
		fire.damage = DAMAGE
		fire.color = Color(1.0, 0.45, 0.14)
		fire.position = global_position + FEET - Vector2(0, 10)
		fire.z_index = 1
		get_parent().add_child(fire)
	# Se calienta poco a poco antes de echar fuego.
	var heat := _age / PERIOD
	_sprite.frame = int(_age * 6.0) % 4
	_sprite.modulate = Color.WHITE.lerp(Color(1.5, 1.15, 0.95), heat * heat)
