extends Node2D

# Corte que se queda en el aire: la linea avisa por donde va y, pasado `delay`,
# taja a quien siga encima. Lo dejan los desenvaines del jefe del Campo.

const AimLine := preload("res://efectos/aim_line.gd")
const Fx := preload("res://efectos/fx.gd")
const EMBER := preload("res://efectos/ember.tres")
const CUT_PIECE := 190.0  # largo util de la hoja light_cut
const HALF_WIDTH := 26.0

var damage := 14
var delay := 0.6
var length := 600.0

var _age := 0.0
var _cut := false
var _line: Node2D


func _ready() -> void:
	add_to_group("hazards")
	_line = AimLine.new()
	_line.length = length
	_line.material = EMBER
	add_child(_line)


func _physics_process(delta: float) -> void:
	_age += delta
	if _cut:
		return
	# Parpadea justo antes de cortar.
	var left := delay - _age
	_line.modulate = Color(2.8, 2.4, 2.0) if left < 0.24 and int(_age * 22.0) % 2 == 0 else Color.WHITE
	if left <= 0.0:
		_slice()


func _slice() -> void:
	_cut = true
	_line.queue_free()
	Audio.play_sfx("attack", 1.35)
	var pieces := maxi(1, ceili(length / CUT_PIECE))
	for i in pieces:
		var fx := Fx.spawn(self, "light_cut", Vector2(length / pieces * i, 0), 0.0, 1.0)
		fx.modulate = Color(1.3, 0.72, 0.5)
	var player = get_tree().get_first_node_in_group("player")
	if player != null and not player.dead and touches(player.global_position):
		player.take_damage(damage, global_position)
	get_tree().create_timer(Fx.length_of("light_cut") + 0.05, false).timeout.connect(queue_free)


func touches(point: Vector2) -> bool:
	var local := (point - global_position).rotated(-rotation)
	return local.x > -10.0 and local.x < length + 10.0 and absf(local.y) < HALF_WIDTH
