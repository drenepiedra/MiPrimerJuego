extends Control

# Pantalla de inicio: continuar partida, nueva partida, volumen y salir.

const HERO_FRAMES := preload("res://assets/generated/hero_frames.tres")
const SNAIL_FRAMES := preload("res://assets/generated/snail_frames.tres")
const BRICK := preload("res://assets/environment/brick_wall.png")
const THEME := preload("res://assets/ui/pixel_theme.tres")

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
	theme = THEME
	_build_ui()
	_build_decor()
	_refresh_save()
	Audio.play_music()
	_play_button.grab_focus()


func _build_ui() -> void:
	var bg := TextureRect.new()
	bg.texture = BRICK
	bg.stretch_mode = TextureRect.STRETCH_TILE
	bg.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	bg.modulate = Color(0.62, 0.5, 0.46)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)

	var shade := ColorRect.new()
	shade.color = Color(0.02, 0.02, 0.04, 0.62)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(shade)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.offset_top = 24.0
	center.offset_bottom = -24.0
	add_child(center)

	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 10)
	column.custom_minimum_size = Vector2(860, 0)
	center.add_child(column)

	var title := _label("LA TORRE DE LOS GUARDIANES", 54, Color(1.0, 0.84, 0.42), HORIZONTAL_ALIGNMENT_CENTER)
	title.add_theme_constant_override("outline_size", 10)
	title.add_theme_color_override("font_outline_color", Color(0.07, 0.05, 0.06, 1.0))
	column.add_child(title)

	var subtitle := _label("Sube piso a piso, derrota a los guardianes y llega más alto posible.",
		17, Color(0.86, 0.82, 0.75), HORIZONTAL_ALIGNMENT_CENTER)
	column.add_child(subtitle)

	column.add_child(_spacer(18))

	var columns := HBoxContainer.new()
	columns.add_theme_constant_override("separation", 54)
	columns.alignment = BoxContainer.ALIGNMENT_CENTER
	column.add_child(columns)

	# --- Acciones ---
	var actions := VBoxContainer.new()
	actions.add_theme_constant_override("separation", 12)
	actions.custom_minimum_size = Vector2(360, 0)
	columns.add_child(actions)

	_play_button = _button("JUGAR", Vector2(360, 60), 26)
	_play_button.pressed.connect(_on_play)
	actions.add_child(_play_button)

	_new_button = _button("NUEVA PARTIDA", Vector2(360, 50), 20)
	_new_button.pressed.connect(_on_new)
	actions.add_child(_new_button)

	_save_label = _label("", 15, Color(0.78, 0.75, 0.68), HORIZONTAL_ALIGNMENT_CENTER)
	_save_label.custom_minimum_size = Vector2(360, 44)
	_save_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	actions.add_child(_save_label)

	actions.add_child(_spacer(14))

	_quit_button = _button("SALIR", Vector2(360, 46), 18)
	_quit_button.pressed.connect(_on_quit)
	actions.add_child(_quit_button)

	# --- Ajustes ---
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", _panel_style())
	columns.add_child(panel)

	var settings := VBoxContainer.new()
	settings.add_theme_constant_override("separation", 10)
	settings.custom_minimum_size = Vector2(390, 0)
	panel.add_child(settings)

	settings.add_child(_label("AJUSTES", 24, Color(1.0, 0.84, 0.42)))
	settings.add_child(_spacer(2))
	settings.add_child(_label("MÚSICA", 17, Color(0.9, 0.87, 0.8)))

	var music_row := HBoxContainer.new()
	music_row.add_theme_constant_override("separation", 12)
	settings.add_child(music_row)
	_music_slider = _slider(Audio.music_volume)
	_music_slider.value_changed.connect(_on_music_changed)
	music_row.add_child(_music_slider)
	_music_value = _label("", 16, Color(1.0, 0.84, 0.42), HORIZONTAL_ALIGNMENT_RIGHT)
	_music_value.custom_minimum_size = Vector2(58, 0)
	music_row.add_child(_music_value)

	settings.add_child(_label("SONIDO", 17, Color(0.9, 0.87, 0.8)))

	var sfx_row := HBoxContainer.new()
	sfx_row.add_theme_constant_override("separation", 12)
	settings.add_child(sfx_row)
	_sfx_slider = _slider(Audio.sfx_volume)
	_sfx_slider.value_changed.connect(_on_sfx_changed)
	sfx_row.add_child(_sfx_slider)
	_sfx_value = _label("", 16, Color(1.0, 0.84, 0.42), HORIZONTAL_ALIGNMENT_RIGHT)
	_sfx_value.custom_minimum_size = Vector2(58, 0)
	sfx_row.add_child(_sfx_value)

	settings.add_child(_spacer(4))
	settings.add_child(_label("El volumen se guarda automaticamente.", 13, Color(0.7, 0.68, 0.62)))

	column.add_child(_spacer(8))

	var footer := _label("Creado con Godot  ·  A/D mover  ·  Espacio saltar  ·  Clic atacar",
		14, Color(0.66, 0.63, 0.58), HORIZONTAL_ALIGNMENT_CENTER)
	column.add_child(footer)

	_confirm = ConfirmationDialog.new()
	_confirm.title = "Nueva partida"
	_confirm.dialog_text = "Se borrara la partida guardada.\n¿Quieres empezar de cero?"
	_confirm.ok_button_text = "Si, empezar"
	_confirm.cancel_button_text = "Cancelar"
	_confirm.confirmed.connect(_start_new)
	add_child(_confirm)

	_update_volume_labels()


func _build_decor() -> void:
	var hero := AnimatedSprite2D.new()
	hero.sprite_frames = HERO_FRAMES
	hero.animation = "idle"
	hero.position = Vector2(196, 603)
	hero.scale = Vector2(3.2, 3.2)
	hero.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(hero)
	hero.play("idle")

	var snail := AnimatedSprite2D.new()
	snail.sprite_frames = SNAIL_FRAMES
	snail.animation = "walk"
	snail.position = Vector2(1086, 596)
	snail.scale = Vector2(4.0, 4.0)
	snail.flip_h = true
	snail.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(snail)
	snail.play("walk")


func _refresh_save() -> void:
	var data := GameState.read_save()
	if data.is_empty():
		_play_button.text = "JUGAR"
		_save_label.text = "No hay partida guardada.\nEmpezaras desde el piso 1."
	else:
		_play_button.text = "CONTINUAR"
		_save_label.text = "Última partida: piso %d  ·  %d monedas" % [
			int(data.get("floor", 1)),
			int(data.get("coins", 0)),
		]


func _on_play() -> void:
	GameState.start_mode = "continue" if GameState.has_save() else "new"
	get_tree().change_scene_to_file("res://main.tscn")


func _on_new() -> void:
	if GameState.has_save():
		_confirm.popup_centered()
	else:
		_start_new()


func _start_new() -> void:
	GameState.start_mode = "new"
	GameState.delete_save()
	get_tree().change_scene_to_file("res://main.tscn")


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
	b.add_theme_color_override("font_color", Color(0.95, 0.91, 0.82))
	b.add_theme_color_override("font_hover_color", Color(1.0, 0.86, 0.45))
	b.add_theme_color_override("font_focus_color", Color(1.0, 0.86, 0.45))
	b.add_theme_color_override("font_pressed_color", Color(1.0, 0.95, 0.75))
	b.add_theme_stylebox_override("normal", _button_style(Color(0.09, 0.07, 0.08, 0.96), Color(0.58, 0.45, 0.28)))
	b.add_theme_stylebox_override("hover", _button_style(Color(0.17, 0.12, 0.11, 1.0), Color(0.95, 0.78, 0.40)))
	b.add_theme_stylebox_override("pressed", _button_style(Color(0.25, 0.17, 0.10, 1.0), Color(1.0, 0.88, 0.55)))
	b.add_theme_stylebox_override("focus", _button_style(Color(0.0, 0.0, 0.0, 0.0), Color(1.0, 0.82, 0.38)))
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
	s.bg_color = Color(0.07, 0.055, 0.065, 0.94)
	s.border_color = Color(0.45, 0.36, 0.25)
	s.set_border_width_all(2)
	s.content_margin_left = 26
	s.content_margin_right = 26
	s.content_margin_top = 20
	s.content_margin_bottom = 20
	return s


func _slider(value: float) -> HSlider:
	var s := HSlider.new()
	s.min_value = 0.0
	s.max_value = 1.0
	s.step = 0.05
	s.value = value
	s.custom_minimum_size = Vector2(250, 26)

	var track := StyleBoxFlat.new()
	track.bg_color = Color(0.03, 0.03, 0.035, 1.0)
	track.border_color = Color(0.4, 0.35, 0.3)
	track.set_border_width_all(1)
	track.content_margin_top = 4
	track.content_margin_bottom = 4
	s.add_theme_stylebox_override("slider", track)

	var fill := StyleBoxFlat.new()
	fill.bg_color = Color(0.9, 0.68, 0.32)
	s.add_theme_stylebox_override("grabber_area", fill)
	s.add_theme_stylebox_override("grabber_area_highlight", fill)
	return s
