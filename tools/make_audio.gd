extends SceneTree

# Genera la musica y los efectos de sonido del juego (WAV mono 22050 Hz).
# Ejecutar: godot --headless --path . --script res://tools/make_audio.gd

const RATE := 22050
const OUT_DIR := "res://assets/audio"

const BPM := 100.0
const BEAT := 60.0 / BPM
const CHORD_BEATS := 4
const CHORD_DUR := BEAT * CHORD_BEATS
const LOOP_CHORDS := 8

# Am - F - C - G (dos vueltas)
const PROGRESSION := [
	{"bass": 45, "notes": [57, 60, 64, 69]},
	{"bass": 41, "notes": [53, 57, 60, 65]},
	{"bass": 48, "notes": [60, 64, 67, 72]},
	{"bass": 43, "notes": [55, 59, 62, 67]},
]

var _rng := RandomNumberGenerator.new()


func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))
	_rng.seed = 12345
	_write_wav(OUT_DIR + "/music_tower.wav", _music())
	_write_wav(OUT_DIR + "/sfx_jump.wav", _sweep(280.0, 760.0, 0.14, 0.35))
	_write_wav(OUT_DIR + "/sfx_attack.wav", _slash())
	_write_wav(OUT_DIR + "/sfx_hit.wav", _hit())
	_write_wav(OUT_DIR + "/sfx_enemy_die.wav", _sweep(420.0, 90.0, 0.22, 0.4))
	_write_wav(OUT_DIR + "/sfx_coin.wav", _coin())
	_write_wav(OUT_DIR + "/sfx_door.wav", _door())
	_write_wav(OUT_DIR + "/sfx_boss.wav", _boss())
	_write_wav(OUT_DIR + "/sfx_save.wav", _save_chime())
	print("AUDIO OK")
	quit(0)


func _music() -> PackedFloat32Array:
	var total := int(LOOP_CHORDS * CHORD_DUR * RATE)
	var buf := PackedFloat32Array()
	buf.resize(total)
	for i in total:
		var t := float(i) / RATE
		var chord_i := int(t / CHORD_DUR) % PROGRESSION.size()
		var chord: Dictionary = PROGRESSION[chord_i]
		var local: float = fmod(t, CHORD_DUR)
		var s := 0.0

		# Bajo: una nota por tiempo
		var beat_i := int(local / BEAT)
		var beat_t: float = local - beat_i * BEAT
		var bass_freq := _midi(chord["bass"])
		s += sin(TAU * bass_freq * t) * 0.24 * exp(-2.2 * beat_t)

		# Arpegio: corcheas
		var step_t: float = BEAT * 0.5
		var step_i := int(local / step_t)
		var st: float = local - step_i * step_t
		var note: int = chord["notes"][step_i % 4]
		var arp_freq := _midi(note)
		var sq := 1.0 if sin(TAU * arp_freq * t) >= 0.0 else -1.0
		s += sq * 0.075 * exp(-7.0 * st)

		# Pad suave
		for n in [chord["notes"][0], chord["notes"][1], chord["notes"][2]]:
			s += sin(TAU * _midi(n - 12) * t) * 0.035

		# Bombo en tiempos 1 y 3
		if beat_i % 2 == 0 and beat_t < 0.12:
			var k: float = beat_t / 0.12
			s += sin(TAU * (95.0 - 50.0 * k) * t) * 0.28 * (1.0 - k) * (1.0 - k)

		# Charles en contratiempo
		var off: float = local - (beat_i * BEAT + BEAT * 0.5)
		if off >= 0.0 and off < 0.045:
			s += _rng.randf_range(-1.0, 1.0) * 0.05 * (1.0 - off / 0.045)

		buf[i] = clampf(s * 0.9, -1.0, 1.0)
	return buf


func _sweep(f0: float, f1: float, dur: float, vol: float) -> PackedFloat32Array:
	var total := int(dur * RATE)
	var buf := PackedFloat32Array()
	buf.resize(total)
	var phase := 0.0
	for i in total:
		var t := float(i) / RATE
		var k := t / dur
		var f: float = lerpf(f0, f1, k)
		phase += TAU * f / RATE
		var sq := 1.0 if sin(phase) >= 0.0 else -1.0
		buf[i] = sq * vol * (1.0 - k) * (1.0 - k)
	return buf


func _slash() -> PackedFloat32Array:
	var dur := 0.13
	var total := int(dur * RATE)
	var buf := PackedFloat32Array()
	buf.resize(total)
	for i in total:
		var t := float(i) / RATE
		var k := t / dur
		var noise := _rng.randf_range(-1.0, 1.0)
		var tone := sin(TAU * lerpf(1800.0, 400.0, k) * t)
		buf[i] = (noise * 0.30 + tone * 0.12) * (1.0 - k)
	return buf


func _hit() -> PackedFloat32Array:
	var dur := 0.14
	var total := int(dur * RATE)
	var buf := PackedFloat32Array()
	buf.resize(total)
	for i in total:
		var t := float(i) / RATE
		var k := t / dur
		var tone := sin(TAU * lerpf(180.0, 70.0, k) * t)
		var noise := _rng.randf_range(-1.0, 1.0)
		buf[i] = (tone * 0.45 + noise * 0.22) * (1.0 - k) * (1.0 - k)
	return buf


func _coin() -> PackedFloat32Array:
	var notes := [880.0, 1320.0]
	var dur := 0.055
	var total := int(dur * notes.size() * RATE)
	var buf := PackedFloat32Array()
	buf.resize(total)
	for i in total:
		var t := float(i) / RATE
		var idx := mini(int(t / dur), notes.size() - 1)
		var local: float = fmod(t, dur)
		var k := local / dur
		buf[i] = sin(TAU * notes[idx] * t) * 0.28 * (1.0 - k)
	return buf


func _door() -> PackedFloat32Array:
	var dur := 0.6
	var total := int(dur * RATE)
	var buf := PackedFloat32Array()
	buf.resize(total)
	for i in total:
		var t := float(i) / RATE
		var k := t / dur
		var rumble := sin(TAU * lerpf(70.0, 40.0, k) * t) * 0.35 * (1.0 - k)
		var noise := _rng.randf_range(-1.0, 1.0) * 0.10 * (1.0 - k)
		var chime := sin(TAU * 660.0 * t) * 0.10 * clampf((k - 0.45) * 4.0, 0.0, 1.0)
		buf[i] = rumble + noise + chime
	return buf


func _boss() -> PackedFloat32Array:
	var dur := 0.9
	var total := int(dur * RATE)
	var buf := PackedFloat32Array()
	buf.resize(total)
	for i in total:
		var t := float(i) / RATE
		var k := t / dur
		var growl := sin(TAU * lerpf(95.0, 45.0, k) * t)
		var sub := sin(TAU * lerpf(55.0, 30.0, k) * t)
		var noise := _rng.randf_range(-1.0, 1.0) * 0.12
		buf[i] = (growl * 0.30 + sub * 0.30 + noise) * (1.0 - k * 0.6)
	return buf


func _save_chime() -> PackedFloat32Array:
	var notes := [523.25, 659.25, 783.99]
	var dur := 0.09
	var total := int(dur * notes.size() * RATE)
	var buf := PackedFloat32Array()
	buf.resize(total)
	for i in total:
		var t := float(i) / RATE
		var idx := mini(int(t / dur), notes.size() - 1)
		var local: float = fmod(t, dur)
		var k := local / dur
		buf[i] = sin(TAU * notes[idx] * t) * 0.20 * (1.0 - k * 0.7)
	return buf


func _midi(note: int) -> float:
	return 440.0 * pow(2.0, (note - 69) / 12.0)


func _write_wav(path: String, samples: PackedFloat32Array) -> void:
	var data := PackedByteArray()
	data.resize(samples.size() * 2)
	for i in samples.size():
		data.encode_s16(i * 2, int(clampf(samples[i], -1.0, 1.0) * 32767.0))

	var header := PackedByteArray()
	header.append_array("RIFF".to_ascii_buffer())
	_u32(header, 36 + data.size())
	header.append_array("WAVE".to_ascii_buffer())
	header.append_array("fmt ".to_ascii_buffer())
	_u32(header, 16)
	_u16(header, 1)          # PCM
	_u16(header, 1)          # mono
	_u32(header, RATE)
	_u32(header, RATE * 2)   # byte rate
	_u16(header, 2)          # block align
	_u16(header, 16)         # bits
	header.append_array("data".to_ascii_buffer())
	_u32(header, data.size())

	var f := FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		push_error("No se pudo escribir " + path)
		return
	f.store_buffer(header)
	f.store_buffer(data)
	f.close()
	print("WAV -> %s (%.2f s)" % [path, float(samples.size()) / RATE])


func _u32(b: PackedByteArray, v: int) -> void:
	b.append(v & 0xFF)
	b.append((v >> 8) & 0xFF)
	b.append((v >> 16) & 0xFF)
	b.append((v >> 24) & 0xFF)


func _u16(b: PackedByteArray, v: int) -> void:
	b.append(v & 0xFF)
	b.append((v >> 8) & 0xFF)
