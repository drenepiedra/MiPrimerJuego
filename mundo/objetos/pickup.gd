extends Node2D

# Moneda o poción que suelta un enemigo en la arena.

signal collected(kind: String, amount: int)

const COIN := preload("res://assets/pickups/coin.png")
const POTION := preload("res://assets/pickups/potion.png")

var kind := "coin"
var amount := 1

var _player = null
var _time := 0.0
var _base_y := 0.0
var _settled := false

@onready var sprite: Sprite2D = $Sprite


func _ready() -> void:
	add_to_group("pickups")
	sprite.texture = COIN if kind == "coin" else POTION
	sprite.scale = Vector2(2, 2)
	z_index = 1
	_player = get_tree().get_first_node_in_group("player")
	_base_y = position.y
	var tween := create_tween()
	tween.tween_property(self, "position:y", _base_y - 14.0, 0.14)
	tween.tween_property(self, "position:y", _base_y, 0.28) \
		.set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	tween.finished.connect(func() -> void: _settled = true)


func _process(delta: float) -> void:
	_time += delta
	sprite.position.y = sin(_time * 5.0) * 3.0
	if not _settled:
		return
	if not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group("player")
		return
	if kind == "potion" and _player.health >= _player.max_health:
		return
	var to: Vector2 = global_position - _player.global_position
	if kind == "coin" and to.length() < _player.magnet_range:
		global_position = global_position.move_toward(_player.global_position, 420.0 * delta)
	if absf(to.x) < 30.0 and absf(to.y) < 34.0:
		collected.emit(kind, amount)
		queue_free()
