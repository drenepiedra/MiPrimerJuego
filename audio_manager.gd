extends Node

# Autoload "Audio": musica, efectos y volumenes (buses Music / SFX).

const SETTINGS_PATH := "user://settings.cfg"
const MUSIC_PATH := "res://assets/audio/music_tower.wav"

const SFX := {
	"jump": preload("res://assets/audio/sfx_jump.wav"),
	"attack": preload("res://assets/audio/sfx_attack.wav"),
	"hit": preload("res://assets/audio/sfx_hit.wav"),
	"enemy_die": preload("res://assets/audio/sfx_enemy_die.wav"),
	"coin": preload("res://assets/audio/sfx_coin.wav"),
	"door": preload("res://assets/audio/sfx_door.wav"),
	"boss": preload("res://assets/audio/sfx_boss.wav"),
	"save": preload("res://assets/audio/sfx_save.wav"),
}

var music_volume := 0.55
var sfx_volume := 0.8

var _music_player: AudioStreamPlayer
var _sfx_players: Array[AudioStreamPlayer] = []
var _sfx_next := 0
var _music_started := false


func _ready() -> void:
	_ensure_bus("Music")
	_ensure_bus("SFX")
	_load_settings()

	_music_player = AudioStreamPlayer.new()
	_music_player.bus = "Music"
	add_child(_music_player)

	for i in 10:
		var p := AudioStreamPlayer.new()
		p.bus = "SFX"
		add_child(p)
		_sfx_players.append(p)

	_apply_volumes()


func play_music() -> void:
	if _music_started:
		return
	var stream: AudioStream = load(MUSIC_PATH)
	if stream == null:
		return
	if stream is AudioStreamWAV:
		var wav: AudioStreamWAV = stream.duplicate()
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
		wav.loop_begin = 0
		wav.loop_end = int(wav.get_length() * wav.mix_rate)
		stream = wav
	_music_player.stream = stream
	_music_player.play()
	_music_started = true


func play_sfx(key: String, pitch := 1.0) -> void:
	var stream: AudioStream = SFX.get(key)
	if stream == null or _sfx_players.is_empty():
		return
	var p := _sfx_players[_sfx_next]
	_sfx_next = (_sfx_next + 1) % _sfx_players.size()
	p.stream = stream
	p.pitch_scale = pitch
	p.play()


func set_music_volume(value: float) -> void:
	music_volume = clampf(value, 0.0, 1.0)
	_apply_volumes()
	_save_settings()


func set_sfx_volume(value: float) -> void:
	sfx_volume = clampf(value, 0.0, 1.0)
	_apply_volumes()
	_save_settings()


func _ensure_bus(bus_name: String) -> void:
	if AudioServer.get_bus_index(bus_name) != -1:
		return
	AudioServer.add_bus()
	var idx := AudioServer.bus_count - 1
	AudioServer.set_bus_name(idx, bus_name)
	AudioServer.set_bus_send(idx, "Master")


func _apply_volumes() -> void:
	_set_bus_volume("Music", music_volume)
	_set_bus_volume("SFX", sfx_volume)


func _set_bus_volume(bus_name: String, value: float) -> void:
	var idx := AudioServer.get_bus_index(bus_name)
	if idx == -1:
		return
	AudioServer.set_bus_mute(idx, value <= 0.001)
	AudioServer.set_bus_volume_db(idx, linear_to_db(maxf(value, 0.001)))


func _load_settings() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SETTINGS_PATH) == OK:
		music_volume = clampf(float(cfg.get_value("audio", "music", music_volume)), 0.0, 1.0)
		sfx_volume = clampf(float(cfg.get_value("audio", "sfx", sfx_volume)), 0.0, 1.0)


func _save_settings() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("audio", "music", music_volume)
	cfg.set_value("audio", "sfx", sfx_volume)
	cfg.save(SETTINGS_PATH)
