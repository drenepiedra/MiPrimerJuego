extends Control

# Portada: el samurái ante los restos de la batalla y, a su derecha,
# continuar partida, nueva partida, volumen y salir.

const Rooms := preload("res://mundo/datos/rooms.gd")

# Los dibujos se generan con tools/make_cover.gd a 432x240 y se ven a 3x.
const COVER_FPS := 8.0

var _cover_time := 0.0

@onready var _cover_sprites: Array[Sprite2D] = [$Portada/Estandartes, $Portada/Samurai]
@onready var _play_button: Button = %Jugar
@onready var _new_button: Button = %NuevaPartida
@onready var _quit_button: Button = %Salir
@onready var _save_label: Label = %Partida
@onready var _music_slider: HSlider = %Musica
@onready var _sfx_slider: HSlider = %Sonido
@onready var _music_value: Label = %MusicaValor
@onready var _sfx_value: Label = %SonidoValor
@onready var _confirm: ConfirmationDialog = %Confirmar


func _ready() -> void:
	GameState.trial = false
	_update_volume_labels()
	_play_button.pressed.connect(_on_play)
	_new_button.pressed.connect(_on_new)
	_quit_button.pressed.connect(_on_quit)
	_music_slider.value_changed.connect(_on_music_changed)
	_sfx_slider.value_changed.connect(_on_sfx_changed)
	_confirm.confirmed.connect(_start_new)
	_link_focus()
	_refresh_save()
	Audio.play_music()
	_play_button.grab_focus()


func _process(delta: float) -> void:
	_cover_time += delta
	for sprite in _cover_sprites:
		sprite.frame = int(_cover_time * COVER_FPS) % (sprite.hframes * sprite.vframes)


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
