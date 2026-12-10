extends SceneTree

# Genera los recursos SpriteFrames a partir de las hojas de sprites.
# Ejecutar: godot --headless --path . --script res://tools/build_sprite_frames.gd


func _initialize() -> void:
	var hero := SpriteFrames.new()
	_add(hero, "idle", "res://assets/characters/hero/idle.png", 64, 80, 6.0, true)
	_add(hero, "run", "res://assets/characters/hero/run.png", 80, 80, 14.0, true)
	_add(hero, "attack", "res://assets/characters/hero/attack.png", 96, 80, 24.0, false)
	_add(hero, "jump_start", "res://assets/characters/hero/jump_start.png", 64, 64, 24.0, false)
	_add(hero, "jump_air", "res://assets/characters/hero/jump_air.png", 64, 64, 18.0, true)
	_add(hero, "jump_end", "res://assets/characters/hero/jump_end.png", 64, 64, 18.0, false)
	_add(hero, "dead", "res://assets/characters/hero/dead.png", 64, 64, 10.0, false)
	_save(hero, "res://assets/generated/hero_frames.tres")

	var boar := SpriteFrames.new()
	_add(boar, "idle", "res://assets/enemies/boar/idle.png", 48, 32, 6.0, true)
	_add(boar, "run", "res://assets/enemies/boar/run.png", 48, 32, 12.0, true)
	_add(boar, "hit", "res://assets/enemies/boar/hit.png", 48, 32, 14.0, false)
	_save(boar, "res://assets/generated/boar_frames.tres")

	# El caracol usa celdas de 48x32 (no 32x32): con 32 se partia el dibujo.
	var snail := SpriteFrames.new()
	_add_indices(snail, "walk", "res://assets/enemies/snail/walk.png", 48, 32, 8.0, true, [0, 1, 2, 3, 4, 5, 6, 7])
	# Esconderse: fuera de la concha -> asomando -> concha cerrada.
	_add_indices(snail, "hide", "res://assets/enemies/snail/hide.png", 48, 32, 10.0, false, [0, 2, 5])
	# Morir: se tumba y se queda como concha (se saltan los frames blancos de flash).
	_add_indices(snail, "dead", "res://assets/enemies/snail/dead.png", 48, 32, 10.0, false, [0, 1, 2, 3, 5, 7])
	_save(snail, "res://assets/generated/snail_frames.tres")

	var bee := SpriteFrames.new()
	_add(bee, "fly", "res://assets/enemies/bee/fly.png", 64, 64, 12.0, true)
	_add(bee, "attack", "res://assets/enemies/bee/attack.png", 64, 64, 12.0, false)
	_add(bee, "hit", "res://assets/enemies/bee/hit.png", 64, 64, 12.0, false)
	_save(bee, "res://assets/generated/bee_frames.tres")

	# El boss trae 2 celdas vacias entre cada pose: se saltan automaticamente.
	var boss := SpriteFrames.new()
	_add_visible(boss, "idle", "res://assets/enemies/boss/idle.png", 128, 128, 4.0, true)
	_add_visible(boss, "move", "res://assets/enemies/boss/move.png", 128, 128, 10.0, true)
	_add_visible(boss, "attack", "res://assets/enemies/boss/attack.png", 128, 128, 20.0, false)
	_add_visible(boss, "hit", "res://assets/enemies/boss/hit.png", 128, 128, 18.0, false)
	_save(boss, "res://assets/generated/boss_frames.tres")

	print("SPRITE FRAMES OK")
	quit(0)


func _add(frames: SpriteFrames, animation: String, path: String, frame_w: int, frame_h: int, fps: float, loop: bool) -> void:
	var texture := load(path) as Texture2D
	if texture == null:
		push_error("No se pudo cargar " + path)
		return
	var count := int(texture.get_width() / frame_w)
	var indices: Array[int] = []
	for i in count:
		indices.append(i)
	_add_indices(frames, animation, path, frame_w, frame_h, fps, loop, indices)


func _add_indices(frames: SpriteFrames, animation: String, path: String, frame_w: int, frame_h: int, fps: float, loop: bool, indices: Array) -> void:
	var texture := load(path) as Texture2D
	if texture == null:
		push_error("No se pudo cargar " + path)
		return
	frames.add_animation(animation)
	frames.set_animation_speed(animation, fps)
	frames.set_animation_loop(animation, loop)
	for i in indices:
		var atlas := AtlasTexture.new()
		atlas.atlas = texture
		atlas.region = Rect2(int(i) * frame_w, 0, frame_w, frame_h)
		frames.add_frame(animation, atlas)
	print("  %s: %d frames" % [animation, indices.size()])


# Solo anade las celdas que tienen pixeles (evita frames vacios que hacen parpadear).
func _add_visible(frames: SpriteFrames, animation: String, path: String, frame_w: int, frame_h: int, fps: float, loop: bool) -> void:
	var texture := load(path) as Texture2D
	if texture == null:
		push_error("No se pudo cargar " + path)
		return
	var image := texture.get_image()
	frames.add_animation(animation)
	frames.set_animation_speed(animation, fps)
	frames.set_animation_loop(animation, loop)
	var count := int(texture.get_width() / frame_w)
	var added := 0
	for i in count:
		if _cell_has_pixels(image, i * frame_w, frame_w, frame_h):
			var atlas := AtlasTexture.new()
			atlas.atlas = texture
			atlas.region = Rect2(i * frame_w, 0, frame_w, frame_h)
			frames.add_frame(animation, atlas)
			added += 1
	print("  %s: %d frames visibles de %d" % [animation, added, count])


func _cell_has_pixels(image: Image, x0: int, frame_w: int, frame_h: int) -> bool:
	if image == null:
		return true
	for y in frame_h:
		for x in frame_w:
			if image.get_pixel(x0 + x, y).a > 0.1:
				return true
	return false


func _save(frames: SpriteFrames, path: String) -> void:
	if frames.has_animation("default"):
		frames.remove_animation("default")
	var error := ResourceSaver.save(frames, path)
	if error != OK:
		push_error("Error guardando " + path + ": " + str(error))
	else:
		print("Guardado " + path)
