extends Node2D

# Hilo de la Madre de Seda: cruza la sala flojo y casi invisible, y al tensarse
# corta a quien lo este tocando.

const WARN := 0.95
const SNAP := 0.28
const HALF := 15.0
const LENGTH := 2200.0
const PALE := Color(0.86, 0.9, 1.0)
const RED := Color(1.0, 0.35, 0.4)

var damage := 14
var delay := WARN

var _age := 0.0
var _cut := false


func _ready() -> void:
	add_to_group("hazards")
	z_index = 3


func _process(delta: float) -> void:
	_age += delta
	if _age >= delay and not _cut:
		_cut = true
		Audio.play_sfx("attack", 1.8)
		var player = get_tree().get_first_node_in_group("player")
		if player and not player.dead:
			var off: Vector2 = (player.global_position + Vector2(0, 8) - global_position).rotated(-rotation)
			if absf(off.y) < HALF:
				player.take_damage(damage, player.global_position - Vector2(0, signf(off.y)).rotated(rotation) * 10.0)
	if _age >= delay + SNAP:
		queue_free()
		return
	queue_redraw()


func _draw() -> void:
	if _cut:
		var fade := 1.0 - (_age - delay) / SNAP
		draw_rect(Rect2(-LENGTH, -7.0 * fade, LENGTH * 2.0, 14.0 * fade), Color(PALE, 0.35 * fade))
		draw_rect(Rect2(-LENGTH, -2, LENGTH * 2.0, 4), Color(1, 1, 1, fade))
		return
	# Flojo: tiembla en ondas que se van apagando. Los nudos rojos avisan.
	var k := _age / delay
	var step := 16.0
	var x := -LENGTH
	while x < LENGTH:
		var y := roundf(sin(x * 0.02 + _age * 9.0) * 9.0 * (1.0 - k) / 2.0) * 2.0
		draw_rect(Rect2(x, y - 1, step, 2), Color(PALE, 0.4 + 0.45 * k))
		if int(x / step) % 5 == 0:
			var side := 4.0 if fmod(_age * lerpf(4.0, 14.0, k), 1.0) < 0.5 else 6.0
			draw_rect(Rect2(x - side * 0.5, y - side * 0.5, side, side), Color(RED, 0.4 + 0.6 * k))
		x += step
