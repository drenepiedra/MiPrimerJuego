extends CanvasLayer

# Tienda: panel que sale junto a los botones de la derecha (T, Y o la bolsa).
# Pausa el juego mientras compras y guarda la partida tras cada compra.

const THEME := preload("res://assets/ui/pixel_theme.tres")
const COIN_TEX := preload("res://assets/pickups/coin.png")
const Catalog := preload("res://interfaz/catalog.gd")
const CircleButton := preload("res://interfaz/circle_button.gd")
const Look := CircleButton.Look
const COLUMNS := 4
const SECTIONS := [
	["PODERES", Catalog.POWERS],
	["MEJORAS", Catalog.UPGRADES],
	["OBJETOS", Catalog.ITEMS],
]

var _player = null
var _main = null
var _cells := {}
var _coins_label: Label
var _name_label: Label
var _desc_label: Label
var _state_label: Label


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 20
	_build_ui()


# focus_id: articulo que aparece seleccionado al abrir.
func open(player, main, focus_id := "") -> void:
	_player = player
	_main = main
	get_tree().paused = true
	_refresh()
	_focus_item.call_deferred(focus_id if _cells.has(focus_id) else Catalog.POWERS[0]["id"])


func close() -> void:
	get_tree().paused = false
	queue_free()


func _focus_item(id: String) -> void:
	if is_inside_tree():
		_cells[id]["button"].grab_focus()


func _unhandled_input(event: InputEvent) -> void:
	var close_pressed := false
	if event is InputEventKey and event.pressed and not event.echo:
		close_pressed = event.keycode == KEY_T or event.keycode == KEY_ESCAPE
	elif event is InputEventJoypadButton and event.pressed:
		close_pressed = event.button_index in [JOY_BUTTON_B, JOY_BUTTON_Y, JOY_BUTTON_START]
	if close_pressed:
		close()
		get_viewport().set_input_as_handled()


func _build_ui() -> void:
	var ui := Control.new()
	ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui.theme = THEME
	add_child(ui)

	# Pulsar fuera del panel tambien cierra.
	var overlay := ColorRect.new()
	overlay.color = Color(0.02, 0.02, 0.04, 0.35)
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.gui_input.connect(func(event: InputEvent) -> void:
		if event is InputEventMouseButton and event.pressed:
			close())
	ui.add_child(overlay)

	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", _panel_style())
	panel.set_anchors_preset(Control.PRESET_CENTER_RIGHT)
	panel.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	panel.grow_vertical = Control.GROW_DIRECTION_BOTH
	panel.offset_left = -72
	panel.offset_right = -72
	ui.add_child(panel)

	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 5)
	column.custom_minimum_size = Vector2(370, 0)
	panel.add_child(column)

	var header := HBoxContainer.new()
	column.add_child(header)
	var title := _label("TIENDA", 28, Color(0.78, 1.0, 0.86))
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(title)
	header.add_child(_coin_icon(24))
	_coins_label = _label("", 24, Color(1.0, 0.85, 0.4))
	header.add_child(_coins_label)

	for section in SECTIONS:
		column.add_child(_label(section[0], 16, Color(0.66, 0.6, 0.86)))
		var grid := GridContainer.new()
		grid.columns = COLUMNS
		grid.add_theme_constant_override("v_separation", 6)
		column.add_child(grid)
		for item in section[1]:
			grid.add_child(_build_cell(item))
		# Huecos vacios para que todas las filas compartan columnas.
		for i in posmod(-section[1].size(), COLUMNS):
			var gap := Control.new()
			gap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			gap.custom_minimum_size = Vector2(84, 0)
			grid.add_child(gap)

	var info := PanelContainer.new()
	info.add_theme_stylebox_override("panel", _info_style())
	column.add_child(info)
	var info_column := VBoxContainer.new()
	info_column.add_theme_constant_override("separation", 2)
	info.add_child(info_column)
	_name_label = _label("", 20, Color(0.92, 0.96, 0.94))
	info_column.add_child(_name_label)
	_desc_label = _label("", 16, Color(0.74, 0.8, 0.84))
	_desc_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_desc_label.custom_minimum_size = Vector2(0, 38)
	info_column.add_child(_desc_label)
	_state_label = _label("", 16, Color(0.6, 0.9, 0.7))
	info_column.add_child(_state_label)

	column.add_child(_label("Clic / A comprar  ·  T / Esc / B cerrar", 14, Color(0.6, 0.66, 0.74)))


func _build_cell(item: Dictionary) -> Control:
	var cell := VBoxContainer.new()
	cell.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cell.custom_minimum_size = Vector2(84, 0)
	cell.add_theme_constant_override("separation", 1)

	var btn := CircleButton.new()
	btn.icon_name = Catalog.icon_of(item)
	btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	btn.pressed.connect(_buy.bind(item))
	btn.mouse_entered.connect(btn.grab_focus)
	btn.focus_entered.connect(_show_info.bind(item))
	cell.add_child(btn)

	var price_row := HBoxContainer.new()
	price_row.alignment = BoxContainer.ALIGNMENT_CENTER
	price_row.add_theme_constant_override("separation", 3)
	var coin := _coin_icon(16)
	price_row.add_child(coin)
	var price := _label("", 16, Color.WHITE)
	price_row.add_child(price)
	cell.add_child(price_row)

	_cells[item["id"]] = {"button": btn, "coin": coin, "price": price}
	return cell


func _is_consumable(item: Dictionary) -> bool:
	return item in Catalog.ITEMS


func _owned(item: Dictionary) -> int:
	var id: String = item["id"]
	return _player.item_count(id) if _is_consumable(item) else int(_player.upgrade_levels.get(id, 0))


func _price(item: Dictionary) -> int:
	return Catalog.cost(item, 0 if _is_consumable(item) else _owned(item))


func _refresh() -> void:
	_coins_label.text = str(_main.coins)
	for section in SECTIONS:
		for item in section[1]:
			var cell: Dictionary = _cells[item["id"]]
			var owned := _owned(item)
			var maxed := owned >= int(item["max"])
			var affordable: bool = _main.coins >= _price(item)
			var look := Look.NORMAL
			if maxed:
				look = Look.GOLD
			elif not affordable:
				look = Look.LOCKED
			cell["button"].set_state(look, "%d/%d" % [owned, item["max"]] if owned > 0 else "")
			cell["coin"].visible = not maxed
			cell["price"].text = "MÁX" if maxed else str(_price(item))
			var color := Color(1.0, 0.85, 0.4) if affordable or maxed else Color(0.9, 0.42, 0.45)
			cell["price"].add_theme_color_override("font_color", color)


func _show_info(item: Dictionary) -> void:
	_name_label.text = item["name"]
	_desc_label.text = item["desc"]
	var owned := _owned(item)
	if owned >= int(item["max"]):
		_set_state_text("Ya lo tienes al máximo", Color(1.0, 0.85, 0.4))
	elif _main.coins < _price(item):
		_set_state_text("Te faltan %d monedas" % (_price(item) - _main.coins), Color(0.95, 0.5, 0.5))
	elif _is_consumable(item):
		_set_state_text("Llevas %d de %d" % [owned, item["max"]], Color(0.6, 0.9, 0.7))
	else:
		_set_state_text("Nivel %d de %d" % [owned, item["max"]], Color(0.6, 0.9, 0.7))


func _set_state_text(text: String, color: Color) -> void:
	_state_label.text = text
	_state_label.add_theme_color_override("font_color", color)


func _buy(item: Dictionary) -> void:
	var price := _price(item)
	if _owned(item) >= int(item["max"]) or _main.coins < price:
		Audio.play_sfx("hit", 0.6)
		return
	if _is_consumable(item):
		_player.add_item(item["id"])
	else:
		_player.buy_upgrade(item["id"])
	_main.coins -= price
	_main.hud.set_coins(_main.coins)
	Audio.play_sfx("coin", 0.8)
	_main._save_checkpoint()
	_refresh()
	_show_info(item)


func _label(text: String, font_size: int, color: Color) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", font_size)
	l.add_theme_color_override("font_color", color)
	return l


func _coin_icon(side: int) -> TextureRect:
	var t := TextureRect.new()
	t.texture = COIN_TEX
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.custom_minimum_size = Vector2(side, side)
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return t


func _panel_style() -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = Color(0.06, 0.05, 0.1, 0.96)
	s.border_color = Color(0.38, 0.46, 0.46)
	s.set_border_width_all(3)
	s.content_margin_left = 20
	s.content_margin_right = 20
	s.content_margin_top = 12
	s.content_margin_bottom = 12
	return s


func _info_style() -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = Color(0.03, 0.025, 0.06, 0.9)
	s.border_color = Color(0.22, 0.28, 0.28)
	s.set_border_width_all(2)
	s.set_content_margin_all(10)
	return s
