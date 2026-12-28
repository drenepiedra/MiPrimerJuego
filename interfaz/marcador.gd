@tool
extends Control

# Marcador recogido: arma, vida por trozos, shuriken que quedan, monedas, pociones y
# los poderes que ya se tienen, todo en una esquina.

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
const STAR := Color8(112, 244, 226)
const STAR_OFF := Color8(46, 44, 84)

var _main = null
var _player = null
var _shown := 0.0  # vida que aun se ve en blanco al perderla
var _pulse := 0.0
var _short := 0.0  # parpadeo al querer lanzar sin shuriken
var _coins := 0
var _gain := 0.0   # brillo de las monedas al subir


func setup(main, player) -> void:
	_main = main
	_player = player
	_shown = player.health
	player.stars_empty.connect(func() -> void: _short = 0.5)


# Entrar en una sala con menos vida no es un golpe nuevo.
func settle() -> void:
	_shown = _player.health


func _process(delta: float) -> void:
	if _player == null:
		return
	_pulse += delta
	_short = maxf(0.0, _short - delta)
	_gain = 1.0 if _main.coins > _coins else maxf(0.0, _gain - delta * 2.5)
	_coins = _main.coins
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


func _stars(at: Vector2) -> void:
	for i: int in _player.max_stars:
		var x := at.x + i * 8.0
		var c := STAR if i < _player.stars else STAR_OFF
		if _short > 0.0 and int(_short * 16.0) % 2 == 0:
			c = FULL
		_box(x - 1, at.y + 1, 7, 3, INK)
		_box(x + 1, at.y - 1, 3, 7, INK)
		_box(x, at.y + 2, 5, 1, c)
		_box(x + 2, at.y, 1, 5, c)
		_box(x + 1, at.y + 1, 3, 3, c)
		_box(x + 2, at.y + 2, 1, 1, INK)


func _draw() -> void:
	if _player == null:
		draw_rect(Rect2(Vector2.ZERO, size), Color(1, 1, 1, 0.25), false, 2.0)  # en el editor
		draw_string(FONT, Vector2(16, 40), "MARCADOR", HORIZONTAL_ALIGNMENT_LEFT, -1, 24)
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
	_stars(Vector2(36, 29))
	# Monedas y pociones.
	var coin_side := COIN.get_height()
	draw_texture_rect_region(COIN, Rect2(Vector2(12, 40) * PX, Vector2(18, 18)), Rect2(0, 0, coin_side, coin_side))
	var x := 24.0 + _text(str(_main.coins), Vector2(24, 48), Color8(255, 222, 120).lerp(Color.WHITE, _gain)) + 8.0
	var potions: int = _player.item_count("potion")
	if potions > 0:
		_icon("potion", Vector2(x, 37))
		x += 16.0 + _text(str(potions), Vector2(x + 16, 48), Color8(255, 176, 170)) + 6.0
	if _player.item_count("phoenix") > 0:
		_icon("phoenix", Vector2(x, 37))
	# Solo los poderes comprados, con su tecla y su recarga.
	var slot := 0
	for i in Catalog.POWERS.size():
		var id: String = Catalog.POWERS[i]["id"]
		if _player.powers.level(id) == 0:
			continue
		var left: float = _player.powers.cooldown_left(id)
		var at := Vector2(12 + slot * 21, 53)
		var chosen: bool = _player._using_pad and _player.powers.selected == i
		_box(at.x - 1, at.y - 1, 18, 18, STAR if chosen else INK)
		_box(at.x, at.y, 16, 16, INK)
		_icon(id, at, Color(0.4, 0.4, 0.5) if left > 0.0 else Color.WHITE)
		if left > 0.0:
			_box(at.x, at.y, 16, ceilf(16.0 * left / _player.powers.cooldown_total(id)), Color(INK, 0.6))
		if not _player._using_pad:
			var key := str(i + 1)
			var font := ThemeDB.fallback_font
			draw_string_outline(font, (at + Vector2(-1, 17)) * PX, key, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, 5, INK)
			draw_string(font, (at + Vector2(-1, 17)) * PX, key, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(0.78, 0.95, 0.9))
		slot += 1
