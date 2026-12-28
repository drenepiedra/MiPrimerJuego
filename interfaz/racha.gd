@tool
extends Control

# Racha: enemigos vencidos seguidos sin recibir un golpe. Si se cierra sin que te
# den, paga una moneda por enemigo (a partir de tres).

signal paid(amount: int)

const FONT := preload("res://assets/fonts/alagard.ttf")
const WINDOW := 5.0  # segundos para vencer al siguiente
const FROM := 3
const INK := Color8(10, 8, 24)
const COLORS: Array[Color] = [Color(0.72, 0.98, 0.92), Color(1.0, 0.86, 0.42), Color(1.0, 0.52, 0.36), Color(1.0, 0.36, 0.6)]

var count := 0

var _left := 0.0
var _pop := 0.0
var _health := 0


func setup(player) -> void:
	_health = player.health
	player.health_changed.connect(func(current: int, _maximum: int) -> void:
		if current < _health:
			lose()
		_health = current)


func add() -> void:
	count += 1
	_left = WINDOW
	_pop = 1.0


func lose() -> void:
	count = 0
	_left = 0.0


# Se acaba el tiempo o se sale de la sala: lo ganado se cobra.
func cash() -> void:
	if count >= FROM:
		paid.emit(count)
	lose()


func _process(delta: float) -> void:
	if count > 0:
		_left -= delta
		if _left <= 0.0:
			cash()
	_pop = maxf(0.0, _pop - delta * 4.0)
	queue_redraw()


func _draw() -> void:
	var shown := count if not Engine.is_editor_hint() else 5
	if shown < 2:
		return
	var color := COLORS[clampi((shown - 2) / 2, 0, COLORS.size() - 1)]
	var tall := 38 + int(14.0 * _pop)
	var text := "x%d" % shown
	var wide := FONT.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, tall).x
	var at := Vector2((size.x - wide) * 0.5, 40.0)
	draw_string_outline(FONT, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, tall, 10, INK)
	draw_string(FONT, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, tall, color)
	var bar := Rect2(size.x * 0.5 - 40.0, 50.0, 80.0, 6.0)
	draw_rect(bar.grow(2.0), INK)
	draw_rect(Rect2(bar.position, Vector2(bar.size.x * clampf(_left / WINDOW, 0.0, 1.0), bar.size.y)), color)
