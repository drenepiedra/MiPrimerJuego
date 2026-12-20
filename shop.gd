extends CanvasLayer

# Tienda: se abre junto al mercader con T. Pausa el juego mientras compras
# y guarda la partida tras cada compra.

const THEME := preload("res://assets/ui/pixel_theme.tres")

const ITEMS := [
	{"id": "vitality", "name": "CORAZÓN DE HIERRO", "desc": "+20 vida máxima", "base": 15, "step": 12, "max": 5},
	{"id": "damage", "name": "FILO AFILADO", "desc": "+10 daño de espada", "base": 12, "step": 10, "max": 5},
	{"id": "speed", "name": "BOTAS LIGERAS", "desc": "+8% velocidad", "base": 10, "step": 8, "max": 4},
	{"id": "range", "name": "ESPADA LARGA", "desc": "+15 alcance de espada", "base": 8, "step": 8, "max": 3},
	{"id": "fury", "name": "GUANTES DE DUELO", "desc": "-15% recarga de ataque", "base": 10, "step": 9, "max": 3},
	{"id": "shuriken", "name": "ESTRELLAS", "desc": "+8 daño de shuriken", "base": 8, "step": 8, "max": 3},
	{"id": "heal", "name": "POCIÓN", "desc": "Cura 40 de vida ahora", "base": 4, "step": 0, "max": 99},
]

var _player = null
var _main = null
var _rows := {}
var _coins_label: Label
var _health_label: Label
var _close_btn: Button


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 20
	_build_ui()


func open(player, main) -> void:
	_player = player
	_main = main
	get_tree().paused = true
	_refresh()
	call_deferred("_focus_first")


func close() -> void:
	get_tree().paused = false
	queue_free()


func _focus_first() -> void:
	if not is_inside_tree():
		return
	for item in ITEMS:
		var row = _rows.get(item["id"])
		if row != null and not row["button"].disabled:
			row["button"].grab_focus()
			return
	if _close_btn != null:
		_close_btn.grab_focus()


func _unhandled_input(event: InputEvent) -> void:
	var close_pressed := false
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_T or event.keycode == KEY_ESCAPE:
			close_pressed = true
	elif event is InputEventJoypadButton and event.pressed:
		if event.button_index == JOY_BUTTON_B or event.button_index == JOY_BUTTON_Y or event.button_index == JOY_BUTTON_START:
			close_pressed = true
	if close_pressed:
		close()
		get_viewport().set_input_as_handled()


func _build_ui() -> void:
	var ui := Control.new()
	ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui.theme = THEME
	add_child(ui)

	var overlay := ColorRect.new()
	overlay.color = Color(0.02, 0.02, 0.04, 0.7)
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	ui.add_child(overlay)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui.add_child(center)

	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", _panel_style())
	center.add_child(panel)

	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 7)
	column.custom_minimum_size = Vector2(740, 0)
	panel.add_child(column)

	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 16)
	column.add_child(header)
	header.add_child(_label("TIENDA", 30, Color(0.78, 1.0, 0.86)))
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(spacer)
	_coins_label = _label("", 18, Color(1.0, 0.85, 0.4))
	header.add_child(_coins_label)
	_health_label = _label("", 16, Color(1.0, 0.6, 0.62))
	header.add_child(_health_label)
	var close_btn := _button("CERRAR (T / B)", Vector2(170, 40), 16)
	close_btn.pressed.connect(close)
	header.add_child(close_btn)
	_close_btn = close_btn

	column.add_child(_label("Elige una mejora con el mando (A comprar) o el ratón. Se guarda la partida al comprar.", 13, Color(0.72, 0.78, 0.82)))
	column.add_child(_spacer(4))

	for item in ITEMS:
		_add_row(column, item)

	column.add_child(_spacer(2))
	column.add_child(_label("Esc / T / B para cerrar", 12, Color(0.58, 0.64, 0.72)))


func _add_row(column: VBoxContainer, item: Dictionary) -> void:
	var row_panel := PanelContainer.new()
	row_panel.add_theme_stylebox_override("panel", _row_style())
	column.add_child(row_panel)

	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 14)
	row_panel.add_child(h)

	var info := VBoxContainer.new()
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info.add_theme_constant_override("separation", 1)
	h.add_child(info)

	info.add_child(_label(item["name"], 18, Color(0.92, 0.96, 0.94)))
	info.add_child(_label(item["desc"], 13, Color(0.7, 0.76, 0.8)))
	var level := _label("", 12, Color(0.55, 0.64, 0.66))
	info.add_child(level)

	var btn := _button("COMPRAR", Vector2(190, 42), 16)
	btn.pressed.connect(func() -> void: _buy(item))
	h.add_child(btn)

	_rows[item["id"]] = {"level": level, "button": btn}


func _refresh() -> void:
	if _main == null or _player == null:
		return
	_coins_label.text = "MONEDAS: %d" % _main.coins
	_health_label.text = "VIDA: %d/%d" % [_player.health, _player.max_health]

	for item in ITEMS:
		var id: String = item["id"]
		var level := int(_player.upgrade_levels.get(id, 0))
		var is_heal := id == "heal"
		var maxed: bool = not is_heal and level >= int(item["max"])
		var cost := int(item["base"]) + int(item["step"]) * level
		var row = _rows[id]

		if is_heal:
			row["level"].text = "Consumible"
			row["button"].text = "COMPRAR %d" % cost
			row["button"].disabled = _main.coins < cost or _player.health >= _player.max_health
		else:
			row["level"].text = "Nivel %d / %d" % [level, int(item["max"])]
			row["button"].text = "MÁXIMO" if maxed else "COMPRAR %d" % cost
			row["button"].disabled = maxed or _main.coins < cost


func _buy(item: Dictionary) -> void:
	if _main == null or _player == null:
		return
	var id: String = item["id"]
	var level := int(_player.upgrade_levels.get(id, 0))
	var is_heal := id == "heal"
	if not is_heal and level >= int(item["max"]):
		return
	var cost := int(item["base"]) + int(item["step"]) * level
	if _main.coins < cost:
		return

	if is_heal:
		if _player.health >= _player.max_health:
			return
		_player.heal(40)
	else:
		_player.buy_upgrade(id)

	_main.coins -= cost
	_main.hud.set_coins(_main.coins)
	Audio.play_sfx("save", 1.1)
	_main._save_checkpoint()
	_refresh()
	# Si el boton enfocado quedo deshabilitado, pasa el foco a otro disponible.
	var focus_owner := get_viewport().gui_get_focus_owner()
	if focus_owner == null or (focus_owner is BaseButton and focus_owner.disabled):
		_focus_first()


func _label(text: String, font_size: int, color: Color, align := HORIZONTAL_ALIGNMENT_LEFT) -> Label:
	var l := Label.new()
	l.text = text
	l.horizontal_alignment = align
	l.add_theme_font_size_override("font_size", font_size)
	l.add_theme_color_override("font_color", color)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


func _spacer(height: int) -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(0, height)
	return c


func _button(text: String, btn_size: Vector2, font_size: int) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = btn_size
	b.add_theme_font_size_override("font_size", font_size)
	b.add_theme_color_override("font_color", Color(0.9, 0.95, 0.93))
	b.add_theme_color_override("font_hover_color", Color(0.62, 1.0, 0.92))
	b.add_theme_color_override("font_focus_color", Color(0.62, 1.0, 0.92))
	b.add_theme_stylebox_override("normal", _button_style(Color(0.07, 0.06, 0.12, 0.96), Color(0.4, 0.5, 0.42)))
	b.add_theme_stylebox_override("hover", _button_style(Color(0.12, 0.14, 0.18, 1.0), Color(0.45, 1.0, 0.9)))
	b.add_theme_stylebox_override("pressed", _button_style(Color(0.16, 0.24, 0.22, 1.0), Color(0.8, 1.0, 0.95)))
	b.add_theme_stylebox_override("disabled", _button_style(Color(0.05, 0.05, 0.08, 0.8), Color(0.26, 0.28, 0.32)))
	return b


func _button_style(bg: Color, border: Color) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(2)
	s.set_corner_radius_all(2)
	s.content_margin_left = 16
	s.content_margin_right = 16
	s.content_margin_top = 6
	s.content_margin_bottom = 6
	return s


func _panel_style() -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = Color(0.06, 0.05, 0.1, 0.97)
	s.border_color = Color(0.38, 0.46, 0.46)
	s.set_border_width_all(3)
	s.content_margin_left = 26
	s.content_margin_right = 26
	s.content_margin_top = 18
	s.content_margin_bottom = 18
	return s


func _row_style() -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = Color(0.04, 0.035, 0.07, 0.85)
	s.border_color = Color(0.22, 0.28, 0.28)
	s.set_border_width_all(1)
	s.content_margin_left = 14
	s.content_margin_right = 14
	s.content_margin_top = 6
	s.content_margin_bottom = 6
	return s
