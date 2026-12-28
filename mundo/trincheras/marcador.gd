extends Control

# Marcador recogido: arma, vida por trozos, monedas, pociones y los poderes que
# ya se tienen, todo en una esquina. Las teclas son las de siempre.

const Catalog := preload("res://interfaz/catalog.gd")
const DISCS := preload("res://assets/ui/circle_buttons.png")
const COIN := preload("res://assets/pickups/coin.png")
const FONT := preload("res://assets/fonts/alagard.ttf")
const PX := 2.0
const HP_PER_CELL := 10
const INK := Color8(10, 8, 24)
const FRAME := Color8(58, 52, 98)
const FULL := Color8(240, 62, 74)
const SHINE := Color8(255, 146, 126)
const EMPTY := Color8(40, 22, 52)
const LOST := Color8(255, 236, 214)

var _main = null
var _player = null
var _shown := 0.0  # vida que aun se ve en blanco al perderla
var _pulse := 0.0


func setup(main, player) -> void:
	_main = main
	_player = player
	_shown = player.health
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false
	visibility_changed.connect(func() -> void: _shown = _player.health)


func _process(delta: float) -> void:
	if not visible or _player == null:
		return
	_pulse += delta
	_shown = maxf(_player.health, move_toward(_shown, _player.health, delta * 45.0))
	queue_redraw()


func _box(x: float, y: float, w: float, h: float, c: Color) -> void:
	draw_rect(Rect2(Vector2(x, y) * PX, Vector2(w, h) * PX), c)


func _icon(name: String, at: Vector2, tint := Color.WHITE) -> void:
	draw_texture_rect_region(Catalog.ICON_SHEET, Rect2(at * PX, Vector2(16, 16) * PX), Catalog.icon_rect(name), tint)


func _text(text: String, at: Vector2, color: Color) -> float:
	draw_string_outline(FONT, at * PX, text, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, 6, INK)
	draw_string(FONT, at * PX, text, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, color)
	return FONT.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x / PX


func _draw() -> void:
	if _player == null:
		return
	# Vida: un trozo por cada diez puntos; tiembla de brillo cuando queda poca.
	var cells := ceili(_player.max_health / float(HP_PER_CELL))
	var wide := cells * 7.0 + 3.0
	_box(29, 12, wide + 8, 13, INK)
	_box(30, 13, wide + 6, 11, FRAME)
	_box(31, 14, wide + 4, 9, INK)
	var low: bool = _player.health <= _player.max_health * 0.3
	var full := FULL.lerp(SHINE, 0.5 + 0.5 * sin(_pulse * 9.0)) if low else FULL
	for i in cells:
		var x := 35.0 + i * 7.0
		_box(x, 15, 6, 7, EMPTY)
		var ghost := clampf((_shown - i * HP_PER_CELL) / HP_PER_CELL, 0.0, 1.0)
		var life := clampf((_player.health - i * HP_PER_CELL) / float(HP_PER_CELL), 0.0, 1.0)
		if ghost > life:
			_box(x, 15, ceilf(6.0 * ghost), 7, LOST)
		if life > 0.0:
			_box(x, 15, ceilf(6.0 * life), 7, full)
			_box(x, 15, ceilf(6.0 * life), 2, SHINE)
	# Arma en mano.
	draw_texture_rect_region(DISCS, Rect2(Vector2(7, 6) * PX, Vector2(26, 26) * PX), Rect2(3 * 26, 0, 26, 26))
	_icon(_player.weapon, Vector2(12, 11))
	# Monedas y pociones.
	var coin_side := COIN.get_height()
	draw_texture_rect_region(COIN, Rect2(Vector2(36, 28) * PX, Vector2(18, 18)), Rect2(0, 0, coin_side, coin_side))
	var x := 47.0 + _text(str(_main.coins), Vector2(47, 36), Color8(255, 222, 120)) + 6.0
	var potions: int = _player.item_count("potion")
	if potions > 0:
		_icon("potion", Vector2(x, 25))
		x += 16.0 + _text(str(potions), Vector2(x + 16, 36), Color8(255, 176, 170)) + 6.0
	if _player.item_count("phoenix") > 0:
		_icon("phoenix", Vector2(x, 25))
	# Solo los poderes comprados, con su recarga.
	var slot := 0
	for power in Catalog.POWERS:
		var id: String = power["id"]
		if _player.powers.level(id) == 0:
			continue
		var left: float = _player.powers.cooldown_left(id)
		var at := Vector2(11 + slot * 20, 42)
		_box(at.x - 1, at.y - 1, 18, 18, INK)
		_icon(id, at, Color(0.4, 0.4, 0.5) if left > 0.0 else Color.WHITE)
		if left > 0.0:
			var tall := ceilf(16.0 * left / _player.powers.cooldown_total(id))
			_box(at.x, at.y, 16, tall, Color(INK, 0.6))
		slot += 1
