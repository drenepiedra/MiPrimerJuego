extends Control

# Portada: el samurái ante los restos de la batalla y, a su derecha,
# continuar partida, nueva partida, volumen y salir.

const BATTLEFIELD := preload("res://assets/cover/battlefield.png")
const BANNERS := preload("res://assets/cover/banners.png")
const SAMURAI := preload("res://assets/cover/samurai.png")
const Rooms := preload("res://mundo/datos/rooms.gd")
const THEME := preload("res://assets/ui/pixel_theme.tres")

# La portada se genera con tools/make_cover.gd a 432x240 y se dibuja a 3x.
const COVER_SCALE := 3.0
const COVER_FPS := 8.0
const SAMURAI_POS := Vector2(24, 78)

const CREAM := Color(0.98, 0.9, 0.76)
const SAND := Color(0.84, 0.74, 0.66)
const SUNSET := Color(1.0, 0.6, 0.36)

var _cover_sprites: Array[Sprite2D] = []
var _cover_time := 0.0
var _play_button: Button
var _new_button: Button
var _quit_button: Button
var _save_label: Label
var _music_slider: HSlider
var _sfx_slider: HSlider
var _music_value: Label
var _sfx_value: Label
var _confirm: ConfirmationDialog


func _ready() -> void:
	GameState.trial = false
	theme = THEME
	_build_cover()
	_build_ui()
	_refresh_save()
	Audio.play_music()
	_play_button.grab_focus()


func _process(delta: float) -> void:
	_cover_time += delta
	for sprite in _cover_sprites:
		sprite.frame = int(_cover_time * COVER_FPS) % (sprite.hframes * sprite.vframes)


# Va en su propia capa para que llene la ventana aunque se mueva el nodo del menú.
func _build_cover() -> void:
	var layer := CanvasLayer.new()
	layer.layer = -1
	add_child(layer)

	layer.add_child(_cover_sprite(BATTLEFIELD, Vector2.ZERO, Vector2i.ONE))
	layer.add_child(_cover_sprite(BANNERS, Vector2.ZERO, Vector2i(4, 2)))
	layer.add_child(_cover_sprite(SAMURAI, SAMURAI_POS, Vector2i(4, 2)))
	layer.add_child(_build_embers())


func _cover_sprite(texture: Texture2D, at: Vector2, frames: Vector2i) -> Sprite2D:
	var sprite := Sprite2D.new()
	sprite.texture = texture
	sprite.centered = false
	sprite.hframes = frames.x
	sprite.vframes = frames.y
	sprite.position = at * COVER_SCALE
	sprite.scale = Vector2.ONE * COVER_SCALE
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if frames != Vector2i.ONE:
		_cover_sprites.append(sprite)
	return sprite


# Pavesas que el viento lleva hacia la derecha.
func _build_embers() -> CPUParticles2D:
	var embers := CPUParticles2D.new()
	embers.position = Vector2(560, 700)
	embers.amount = 38
	embers.lifetime = 7.0
	embers.preprocess = 7.0
	embers.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	embers.emission_rect_extents = Vector2(640, 40)
	embers.direction = Vector2(0.45, -1.0)
	embers.spread = 14.0
	embers.gravity = Vector2(5, -3)
	embers.initial_velocity_min = 40.0
	embers.initial_velocity_max = 95.0
	embers.scale_amount_min = COVER_SCALE
	embers.scale_amount_max = COVER_SCALE
	var fade := Gradient.new()
	fade.set_color(0, Color(1.0, 0.78, 0.4, 0.95))
	fade.set_color(1, Color(0.75, 0.2, 0.16, 0.0))
	embers.color_ramp = fade
	return embers


# Todo el texto va en una columna a la derecha del samurái.
func _build_ui() -> void:
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 10)
	column.alignment = BoxContainer.ALIGNMENT_CENTER
	column.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	column.offset_left = 640.0
	column.offset_right = -46.0
	column.offset_top = 0.0
	column.offset_bottom = -84.0
	add_child(column)

	for line in [["LA TORRE DE", 48, SUNSET], ["LOS GUARDIANES", 72, CREAM]]:
		var title := _label(line[0], line[1], line[2])
		title.add_theme_constant_override("outline_size", 12)
		title.add_theme_color_override("font_outline_color", Color(0.06, 0.03, 0.08, 1.0))
		column.add_child(title)

	column.add_child(_label("Recorre un mundo en ruinas, vence a sus guardianes y recuerda quién eras.",
		16, SAND))
	column.add_child(_spacer(14))

	var columns := HBoxContainer.new()
	columns.add_theme_constant_override("separation", 24)
	column.add_child(columns)

	# --- Acciones ---
	var actions := VBoxContainer.new()
	actions.add_theme_constant_override("separation", 12)
	actions.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	columns.add_child(actions)

	_play_button = _button("JUGAR", Vector2(0, 64), 28)
	_play_button.pressed.connect(_on_play)
	actions.add_child(_play_button)

	_save_label = _label("", 15, SAND, HORIZONTAL_ALIGNMENT_CENTER)
	_save_label.custom_minimum_size = Vector2(0, 40)
	_save_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	actions.add_child(_save_label)

	_new_button = _button("NUEVA PARTIDA", Vector2(0, 50), 20)
	_new_button.pressed.connect(_on_new)
	actions.add_child(_new_button)

	_quit_button = _button("SALIR", Vector2(0, 46), 18)
	_quit_button.pressed.connect(_on_quit)
	actions.add_child(_quit_button)

	# --- Ajustes ---
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", _panel_style())
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	columns.add_child(panel)

	var settings := VBoxContainer.new()
	settings.add_theme_constant_override("separation", 8)
	panel.add_child(settings)

	settings.add_child(_label("AJUSTES", 24, SUNSET))
	settings.add_child(_spacer(2))

	_music_slider = _slider(Audio.music_volume)
	_music_slider.value_changed.connect(_on_music_changed)
	_music_value = _volume_row(settings, "MÚSICA", _music_slider)

	_sfx_slider = _slider(Audio.sfx_volume)
	_sfx_slider.value_changed.connect(_on_sfx_changed)
	_sfx_value = _volume_row(settings, "SONIDO", _sfx_slider)

	settings.add_child(_label("El volumen se guarda solo.", 13, SAND))

	column.add_child(_spacer(4))

	var help := PanelContainer.new()
	var help_style := _panel_style()
	help_style.content_margin_top = 10
	help_style.content_margin_bottom = 10
	help.add_theme_stylebox_override("panel", help_style)
	column.add_child(help)
	var help_lines := VBoxContainer.new()
	help.add_child(help_lines)
	for line in [
		"WASD/flechas o stick/D-pad mover  ·  Clic/A atacar  ·  Q/X cambiar arma",
		"T/Y tienda  ·  1-4 poderes (mando: LT elegir, RT usar)",
		"R/R3 poción  ·  E/LB fijar objetivo  ·  F/B hablar y usar  ·  M/Back mapa",
	]:
		help_lines.add_child(_label(line, 14, SAND))

	_confirm = ConfirmationDialog.new()
	_confirm.title = "Nueva partida"
	_confirm.dialog_text = "Se borrará la partida guardada.\n¿Quieres empezar de cero?"
	_confirm.ok_button_text = "Sí, empezar"
	_confirm.cancel_button_text = "Cancelar"
	_confirm.confirmed.connect(_start_new)
	add_child(_confirm)

	_link_focus()

	_update_volume_labels()


# Con teclado o mando, arriba y abajo recorren los botones; a los deslizadores se
# entra con derecha y se vuelve bajando del último o subiendo del primero.
func _link_focus() -> void:
	var buttons: Array[Button] = [_play_button, _new_button, _quit_button]
	for i in buttons.size():
		buttons[i].focus_neighbor_top = buttons[i - 1].get_path()
		buttons[i].focus_neighbor_bottom = buttons[(i + 1) % buttons.size()].get_path()
		buttons[i].focus_neighbor_right = _music_slider.get_path()
	_music_slider.focus_neighbor_top = _play_button.get_path()
	_music_slider.focus_neighbor_bottom = _sfx_slider.get_path()
	_sfx_slider.focus_neighbor_top = _music_slider.get_path()
	_sfx_slider.focus_neighbor_bottom = _new_button.get_path()


# Nombre y porcentaje en una línea y el deslizador debajo. Devuelve la etiqueta del porcentaje.
func _volume_row(parent: Control, text: String, slider: HSlider) -> Label:
	var row := HBoxContainer.new()
	parent.add_child(row)
	var caption := _label(text, 17, CREAM)
	caption.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(caption)
	var value := _label("", 16, SUNSET, HORIZONTAL_ALIGNMENT_RIGHT)
	row.add_child(value)
	parent.add_child(slider)
	return value


func _refresh_save() -> void:
	var data := GameState.read_save()
	if data.is_empty():
		_play_button.text = "JUGAR"
		_save_label.text = "No hay partida guardada.\nEmpezarás en la Aldea de los Faroles."
	else:
		_play_button.text = "CONTINUAR"
		var place := "Aldea de los Faroles"
		if data.get("place", "") == "tower":
			place = "Torre, piso %d" % int(data.get("floor", 1))
		elif data.has("world"):
			place = Rooms.title_of(str(data["world"].get("shrine", Rooms.START)))
		_save_label.text = "%s  ·  %d monedas" % [place, int(data.get("coins", 0))]


func _on_play() -> void:
	GameState.start_mode = "continue" if GameState.has_save() else "new"
	get_tree().change_scene_to_file(GameState.start_scene())


func _on_new() -> void:
	if GameState.has_save():
		_confirm.popup_centered()
		_confirm.get_ok_button().call_deferred("grab_focus")
	else:
		_start_new()


func _start_new() -> void:
	GameState.start_mode = "new"
	GameState.delete_save()
	get_tree().change_scene_to_file(GameState.start_scene())


func _on_quit() -> void:
	get_tree().quit()


func _on_music_changed(value: float) -> void:
	Audio.set_music_volume(value)
	_update_volume_labels()


func _on_sfx_changed(value: float) -> void:
	Audio.set_sfx_volume(value)
	_update_volume_labels()


func _update_volume_labels() -> void:
	_music_value.text = "%d%%" % roundi(Audio.music_volume * 100.0)
	_sfx_value.text = "%d%%" % roundi(Audio.sfx_volume * 100.0)
	if not is_equal_approx(_music_slider.value, Audio.music_volume):
		_music_slider.set_value_no_signal(Audio.music_volume)
	if not is_equal_approx(_sfx_slider.value, Audio.sfx_volume):
		_sfx_slider.set_value_no_signal(Audio.sfx_volume)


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
	b.add_theme_color_override("font_color", CREAM)
	b.add_theme_color_override("font_hover_color", Color(1.0, 0.76, 0.5))
	b.add_theme_color_override("font_focus_color", Color(1.0, 0.76, 0.5))
	b.add_theme_color_override("font_pressed_color", Color(1.0, 0.95, 0.85))
	b.add_theme_stylebox_override("normal", _button_style(Color(0.09, 0.05, 0.1, 0.92), Color(0.52, 0.3, 0.28)))
	b.add_theme_stylebox_override("hover", _button_style(Color(0.24, 0.08, 0.11, 1.0), SUNSET))
	b.add_theme_stylebox_override("pressed", _button_style(Color(0.42, 0.12, 0.13, 1.0), CREAM))
	b.add_theme_stylebox_override("focus", _button_style(Color(0.0, 0.0, 0.0, 0.0), SUNSET))
	return b


func _button_style(bg: Color, border: Color) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(3)
	s.set_corner_radius_all(2)
	s.content_margin_left = 20
	s.content_margin_right = 20
	s.content_margin_top = 8
	s.content_margin_bottom = 8
	return s


func _panel_style() -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = Color(0.09, 0.05, 0.1, 0.92)
	s.border_color = Color(0.52, 0.3, 0.28)
	s.set_border_width_all(2)
	s.content_margin_left = 22
	s.content_margin_right = 22
	s.content_margin_top = 20
	s.content_margin_bottom = 20
	return s


func _slider(value: float) -> HSlider:
	var s := HSlider.new()
	s.min_value = 0.0
	s.max_value = 1.0
	s.step = 0.05
	s.value = value
	s.custom_minimum_size = Vector2(0, 26)

	var track := StyleBoxFlat.new()
	track.bg_color = Color(0.03, 0.03, 0.06, 1.0)
	track.border_color = Color(0.46, 0.3, 0.3)
	track.set_border_width_all(1)
	track.content_margin_top = 4
	track.content_margin_bottom = 4
	s.add_theme_stylebox_override("slider", track)

	var fill := StyleBoxFlat.new()
	fill.bg_color = Color(0.86, 0.32, 0.22)
	s.add_theme_stylebox_override("grabber_area", fill)
	s.add_theme_stylebox_override("grabber_area_highlight", fill)
	return s
