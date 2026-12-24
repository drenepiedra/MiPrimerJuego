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

	# Enemigos normales nuevos (arte propio con la skill Codixel).
	# Hoja empaquetada en cuadricula de 4 columnas, celdas de 64x64.
	# Enemigos de la torre (tools/make_tower_enemies.gd).
	var slime := SpriteFrames.new()
	var slime_png := "res://assets/enemies/torre/cieno.png"
	_add_grid(slime, "idle", slime_png, 112, 112, 8, 8.0, true, range(0, 6))
	_add_grid(slime, "walk", slime_png, 112, 112, 8, 12.0, true, range(6, 14))
	_add_grid(slime, "attack", slime_png, 112, 112, 8, 9.0, false, range(14, 17))
	_add_grid(slime, "leap", slime_png, 112, 112, 8, 10.0, false, range(17, 20))
	_add_grid(slime, "hit", slime_png, 112, 112, 8, 10.0, false, range(20, 21))
	_add_grid(slime, "dead", slime_png, 112, 112, 8, 8.0, false, range(21, 26))
	_save(slime, "res://assets/generated/slime_frames.tres")

	var bee := SpriteFrames.new()
	_add(bee, "fly", "res://assets/enemies/bee/fly.png", 64, 64, 12.0, true)
	_add(bee, "attack", "res://assets/enemies/bee/attack.png", 64, 64, 12.0, false)
	_add(bee, "hit", "res://assets/enemies/bee/hit.png", 64, 64, 12.0, false)
	_save(bee, "res://assets/generated/bee_frames.tres")

	# Heroe cenital: 4 direcciones (abajo, arriba, lado) para el nuevo estilo.
	var hero_top := SpriteFrames.new()
	_add_indices(hero_top, "idle_down", "res://assets/characters/hero_top/down.png", 48, 48, 2.0, true, [0])
	_add_indices(hero_top, "walk_down", "res://assets/characters/hero_top/down.png", 48, 48, 10.0, true, [1, 2, 3, 4])
	_add_indices(hero_top, "attack_down", "res://assets/characters/hero_top/down.png", 48, 48, 18.0, false, [5, 6])
	_add_indices(hero_top, "idle_up", "res://assets/characters/hero_top/up.png", 48, 48, 2.0, true, [0])
	_add_indices(hero_top, "walk_up", "res://assets/characters/hero_top/up.png", 48, 48, 10.0, true, [1, 2, 3, 4])
	_add_indices(hero_top, "attack_up", "res://assets/characters/hero_top/up.png", 48, 48, 18.0, false, [5, 6])
	_add_indices(hero_top, "idle_side", "res://assets/characters/hero_top/side.png", 48, 48, 2.0, true, [0])
	_add_indices(hero_top, "walk_side", "res://assets/characters/hero_top/side.png", 48, 48, 10.0, true, [1, 2, 3, 4])
	_add_indices(hero_top, "attack_side", "res://assets/characters/hero_top/side.png", 48, 48, 18.0, false, [5, 6])
	_save(hero_top, "res://assets/generated/hero_top_frames.tres")

	var mage := SpriteFrames.new()
	var mage_png := "res://assets/enemies/torre/cultista.png"
	_add_grid(mage, "idle", mage_png, 112, 112, 8, 7.0, true, range(0, 6))
	_add_grid(mage, "walk", mage_png, 112, 112, 8, 9.0, true, range(6, 12))
	_add_grid(mage, "attack", mage_png, 112, 112, 8, 13.0, false, range(12, 18))
	_add_grid(mage, "hit", mage_png, 112, 112, 8, 10.0, false, range(18, 19))
	_add_grid(mage, "dead", mage_png, 112, 112, 8, 10.0, false, range(19, 25))
	_save(mage, "res://assets/generated/mage_frames.tres")

	var goblin := SpriteFrames.new()
	var goblin_png := "res://assets/enemies/torre/trasgo.png"
	_add_grid(goblin, "idle", goblin_png, 112, 112, 8, 8.0, true, range(0, 6))
	_add_grid(goblin, "walk", goblin_png, 112, 112, 8, 15.0, true, range(6, 14))
	_add_grid(goblin, "attack", goblin_png, 112, 112, 8, 15.0, false, range(14, 21))
	_add_grid(goblin, "hit", goblin_png, 112, 112, 8, 10.0, false, range(21, 22))
	_add_grid(goblin, "dead", goblin_png, 112, 112, 8, 11.0, false, range(22, 28))
	_save(goblin, "res://assets/generated/goblin_frames.tres")

	var bat := SpriteFrames.new()
	var bat_png := "res://assets/enemies/torre/murcielago.png"
	_add_grid(bat, "fly", bat_png, 112, 112, 8, 14.0, true, range(0, 8))
	_add_grid(bat, "attack", bat_png, 112, 112, 8, 8.0, false, range(8, 13))
	_add_grid(bat, "hit", bat_png, 112, 112, 8, 10.0, false, range(13, 14))
	_add_grid(bat, "dead", bat_png, 112, 112, 8, 9.0, false, range(14, 19))
	_save(bat, "res://assets/generated/bat_frames.tres")

	var beast := SpriteFrames.new()
	_add(beast, "idle", "res://assets/enemies/beast/idle.png", 96, 96, 4.0, true)
	_add(beast, "attack", "res://assets/enemies/beast/attack.png", 96, 96, 8.0, false)
	_add(beast, "hit", "res://assets/enemies/beast/hit.png", 96, 96, 12.0, false)
	_add(beast, "dead", "res://assets/enemies/beast/dead.png", 96, 96, 6.0, false)
	_save(beast, "res://assets/generated/beast_frames.tres")

	# Caballero blanco (hoja de referencia del usuario): 4 direcciones + espadazo de 3 frames.
	# Hoja empaquetada en cuadricula de 5 columnas x 4 filas, celdas de 76x48.
	var knight := SpriteFrames.new()
	var kp := "res://assets/characters/hero_knight/hero_knight.png"
	_add_grid(knight, "idle_down", kp, 76, 48, 5, 2.0, true, [0])
	_add_grid(knight, "walk_down", kp, 76, 48, 5, 10.0, true, [0, 1, 2, 3])
	_add_grid(knight, "idle_up", kp, 76, 48, 5, 2.0, true, [4])
	_add_grid(knight, "walk_up", kp, 76, 48, 5, 10.0, true, [4, 5, 6, 7])
	_add_grid(knight, "idle_right", kp, 76, 48, 5, 2.0, true, [8])
	_add_grid(knight, "walk_right", kp, 76, 48, 5, 10.0, true, [8, 9, 10, 11])
	_add_grid(knight, "idle_left", kp, 76, 48, 5, 2.0, true, [12])
	_add_grid(knight, "walk_left", kp, 76, 48, 5, 10.0, true, [12, 13, 14, 15])
	_add_grid(knight, "attack_side", kp, 76, 48, 5, 12.0, false, [16, 17, 18])
	_add_grid(knight, "attack_down", kp, 76, 48, 5, 12.0, false, [16, 17, 18])
	_add_grid(knight, "attack_up", kp, 76, 48, 5, 12.0, false, [16, 17, 18])
	_save(knight, "res://assets/generated/hero_knight_frames.tres")

	# El mismo caballero lanzando shuriken (hoja de tools/make_hero_throw.gd).
	var knight_throw := SpriteFrames.new()
	var tp := "res://assets/characters/hero_knight/hero_knight_throw.png"
	_add_grid(knight_throw, "throw_side", tp, 76, 48, 3, 14.0, false, [0, 1, 2])
	_add_grid(knight_throw, "throw_down", tp, 76, 48, 3, 14.0, false, [3, 4, 5])
	_add_grid(knight_throw, "throw_up", tp, 76, 48, 3, 14.0, false, [6, 7, 8])
	_save(knight_throw, "res://assets/generated/hero_knight_throw_frames.tres")

	# Samurai, el jugador (hoja de tools/make_samurai.gd): una fila por direccion.
	var samurai := SpriteFrames.new()
	var samp := "res://assets/characters/samurai/samurai.png"
	for row in 3:
		var facing: String = ["side", "down", "up"][row]
		var first := row * 17
		_add_grid(samurai, "idle_" + facing, samp, 160, 160, 17, 5.0, true, range(first, first + 4))
		_add_grid(samurai, "walk_" + facing, samp, 160, 160, 17, 12.0, true, range(first + 4, first + 10))
		_add_grid(samurai, "attack_" + facing, samp, 160, 160, 17, 16.0, false, range(first + 10, first + 14))
		_add_grid(samurai, "throw_" + facing, samp, 160, 160, 17, 14.0, false, range(first + 14, first + 17))
	_save(samurai, "res://assets/generated/samurai_frames.tres")

	# Seis jefes nuevos (hoja de referencia de monstruos pixel art).
	# Cada jefe tiene su propia hoja empaquetada con celdas propias.
	var espectro := SpriteFrames.new()
	var ep := "res://assets/enemies/espectro/espectro.png"
	# Hoja de tools/make_specter_boss.gd: celdas de 220x224, 6 columnas.
	_add_grid(espectro, "idle", ep, 220, 224, 6, 8.0, true, range(0, 6))
	_add_grid(espectro, "walk", ep, 220, 224, 6, 9.0, true, range(6, 12))
	_add_grid(espectro, "portal", ep, 220, 224, 6, 12.0, false, range(12, 17))
	_add_grid(espectro, "attack", ep, 220, 224, 6, 11.0, false, range(17, 23))
	_add_grid(espectro, "hit", ep, 220, 224, 6, 8.0, false, [23])
	_add_grid(espectro, "dead", ep, 220, 224, 6, 6.5, false, range(24, 30))
	_save(espectro, "res://assets/generated/boss_espectro_frames.tres")

	var bestia := SpriteFrames.new()
	var bp := "res://assets/enemies/bestia/bestia.png"
	# Hoja de tools/make_beast_boss.gd: celdas de 264x236, 6 columnas.
	_add_grid(bestia, "idle", bp, 264, 236, 6, 8.0, true, range(0, 6))
	_add_grid(bestia, "walk", bp, 264, 236, 6, 11.0, true, range(6, 12))
	_add_grid(bestia, "attack", bp, 264, 236, 6, 11.5, false, range(12, 18))
	_add_grid(bestia, "slam", bp, 264, 236, 6, 11.0, false, range(18, 22))
	_add_grid(bestia, "slam_hit", bp, 264, 236, 6, 10.0, false, [22, 23])
	_add_grid(bestia, "hit", bp, 264, 236, 6, 8.0, false, [24])
	_add_grid(bestia, "dead", bp, 264, 236, 6, 6.5, false, range(25, 31))
	_save(bestia, "res://assets/generated/boss_bestia_frames.tres")

	var luna := SpriteFrames.new()
	var luna_png := "res://assets/enemies/luna/luna.png"
	_add_grid(luna, "idle", luna_png, 200, 200, 8, 7.0, true, range(0, 8))
	_add_grid(luna, "walk", luna_png, 200, 200, 8, 10.0, true, range(8, 16))
	_add_grid(luna, "attack", luna_png, 200, 200, 8, 11.0, true, range(16, 24))
	_add_grid(luna, "hit", luna_png, 200, 200, 8, 10.0, false, range(24, 25))
	_add_grid(luna, "dead", luna_png, 200, 200, 8, 7.0, false, range(25, 32))
	_save(luna, "res://assets/generated/boss_luna_frames.tres")

	var esqueleto := SpriteFrames.new()
	var sqp := "res://assets/enemies/esqueleto/esqueleto.png"
	# Hoja de tools/make_skeleton_boss.gd: celdas de 300x240, 8 columnas.
	_add_grid(esqueleto, "idle", sqp, 300, 240, 8, 8.0, true, range(0, 6))
	_add_grid(esqueleto, "walk", sqp, 300, 240, 8, 13.0, true, range(6, 14))
	_add_grid(esqueleto, "windup", sqp, 300, 240, 8, 12.0, false, range(14, 17))
	_add_grid(esqueleto, "spin", sqp, 300, 240, 8, 26.0, true, range(17, 25))
	_add_grid(esqueleto, "throw", sqp, 300, 240, 8, 8.0, false, range(25, 28))
	_add_grid(esqueleto, "release", sqp, 300, 240, 8, 13.0, false, range(28, 31))
	_add_grid(esqueleto, "unarmed", sqp, 300, 240, 8, 7.0, true, range(31, 35))
	_add_grid(esqueleto, "catch", sqp, 300, 240, 8, 13.0, false, range(35, 38))
	_add_grid(esqueleto, "raise", sqp, 300, 240, 8, 8.0, false, range(38, 41))
	_add_grid(esqueleto, "stab", sqp, 300, 240, 8, 9.0, false, range(41, 44))
	_add_grid(esqueleto, "crouch", sqp, 300, 240, 8, 9.0, false, range(44, 47))
	_add_grid(esqueleto, "leap", sqp, 300, 240, 8, 7.5, false, range(47, 51))
	_add_grid(esqueleto, "land", sqp, 300, 240, 8, 9.0, false, range(51, 54))
	_add_grid(esqueleto, "hit", sqp, 300, 240, 8, 8.0, false, [54])
	_add_grid(esqueleto, "dead", sqp, 300, 240, 8, 7.0, false, range(55, 63))
	_save(esqueleto, "res://assets/generated/boss_esqueleto_frames.tres")

	var angel := SpriteFrames.new()
	var ap := "res://assets/enemies/angel/angel.png"
	# Hoja de tools/make_angel_boss.gd: celdas de 280x256, 6 columnas.
	_add_grid(angel, "idle", ap, 280, 256, 6, 9.0, true, range(0, 8))
	_add_grid(angel, "fly", ap, 280, 256, 6, 11.0, true, range(0, 8))
	_add_grid(angel, "raise", ap, 280, 256, 6, 14.0, false, range(8, 11))
	_add_grid(angel, "cast", ap, 280, 256, 6, 11.0, true, range(11, 19))
	_add_grid(angel, "hit", ap, 280, 256, 6, 8.0, false, [19])
	_add_grid(angel, "dead", ap, 280, 256, 6, 6.5, false, range(20, 26))
	_save(angel, "res://assets/generated/boss_angel_frames.tres")

	var golem := SpriteFrames.new()
	var golem_png := "res://assets/enemies/golem/golem.png"
	_add_grid(golem, "idle", golem_png, 224, 200, 8, 7.0, true, range(0, 6))
	_add_grid(golem, "walk", golem_png, 224, 200, 8, 9.0, true, range(6, 14))
	_add_grid(golem, "attack", golem_png, 224, 200, 8, 12.0, false, range(14, 22))
	_add_grid(golem, "hit", golem_png, 224, 200, 8, 10.0, false, range(22, 23))
	_add_grid(golem, "dead", golem_png, 224, 200, 8, 7.0, false, range(23, 30))
	_save(golem, "res://assets/generated/boss_golem_frames.tres")

	# Campo de las Banderas Rotas (tools/make_field_enemies.gd, make_field_fighters.gd y make_oni_boss.gd).
	for soldier in [["ashigaru", 192, 136], ["capitan", 272, 192]]:
		var foot := SpriteFrames.new()
		var fp := "res://assets/enemies/campo/%s.png" % soldier[0]
		_add_grid(foot, "idle", fp, soldier[1], soldier[2], 6, 6.0, true, range(0, 4))
		_add_grid(foot, "walk", fp, soldier[1], soldier[2], 6, 11.0, true, range(4, 10))
		_add_grid(foot, "windup", fp, soldier[1], soldier[2], 6, 9.0, false, range(10, 13))
		_add_grid(foot, "thrust", fp, soldier[1], soldier[2], 6, 14.0, false, range(13, 16))
		_add_grid(foot, "sweep", fp, soldier[1], soldier[2], 6, 9.0, false, range(16, 18))
		_add_grid(foot, "hit", fp, soldier[1], soldier[2], 6, 8.0, false, [18])
		_add_grid(foot, "dead", fp, soldier[1], soldier[2], 6, 8.0, false, range(19, 24))
		_save(foot, "res://assets/generated/%s_frames.tres" % soldier[0])

	var archer := SpriteFrames.new()
	var arp := "res://assets/enemies/campo/arquero.png"
	_add_grid(archer, "idle", arp, 192, 136, 6, 6.0, true, range(0, 4))
	_add_grid(archer, "walk", arp, 192, 136, 6, 11.0, true, range(4, 10))
	_add_grid(archer, "windup", arp, 192, 136, 6, 7.0, false, range(10, 14))
	_add_grid(archer, "loose", arp, 192, 136, 6, 9.0, false, range(14, 16))
	_add_grid(archer, "hit", arp, 192, 136, 6, 8.0, false, [16])
	_add_grid(archer, "dead", arp, 192, 136, 6, 8.0, false, range(17, 22))
	_save(archer, "res://assets/generated/arquero_frames.tres")

	var ronin := SpriteFrames.new()
	var rop := "res://assets/enemies/campo/ronin.png"
	_add_grid(ronin, "idle", rop, 192, 136, 6, 6.0, true, range(0, 4))
	_add_grid(ronin, "walk", rop, 192, 136, 6, 11.0, true, range(4, 10))
	_add_grid(ronin, "windup", rop, 192, 136, 6, 8.0, false, range(10, 13))
	_add_grid(ronin, "slash", rop, 192, 136, 6, 13.0, false, range(13, 16))
	_add_grid(ronin, "slash2", rop, 192, 136, 6, 13.0, false, range(16, 19))
	_add_grid(ronin, "block", rop, 192, 136, 6, 8.0, false, [19])
	_add_grid(ronin, "hit", rop, 192, 136, 6, 8.0, false, [20])
	_add_grid(ronin, "dead", rop, 192, 136, 6, 8.0, false, range(21, 26))
	_save(ronin, "res://assets/generated/ronin_frames.tres")

	var crow := SpriteFrames.new()
	var crp := "res://assets/enemies/campo/cuervo.png"
	_add_grid(crow, "fly", crp, 96, 80, 6, 13.0, true, range(0, 6))
	_add_grid(crow, "attack", crp, 96, 80, 6, 8.0, false, range(6, 8))
	_add_grid(crow, "hit", crp, 96, 80, 6, 8.0, false, [8])
	_add_grid(crow, "dead", crp, 96, 80, 6, 7.0, false, range(9, 12))
	_save(crow, "res://assets/generated/cuervo_frames.tres")

	# Criaturas del Campo (tools/make_field_beasts.gd).
	var hound := SpriteFrames.new()
	var hound_png := "res://assets/enemies/campo/mastin.png"
	_add_grid(hound, "idle", hound_png, 128, 96, 8, 7.0, true, range(0, 6))
	_add_grid(hound, "walk", hound_png, 128, 96, 8, 15.0, true, range(6, 14))
	_add_grid(hound, "windup", hound_png, 128, 96, 8, 8.0, false, range(14, 17))
	_add_grid(hound, "bite", hound_png, 128, 96, 8, 9.0, false, range(17, 20))
	_add_grid(hound, "hit", hound_png, 128, 96, 8, 10.0, false, range(20, 21))
	_add_grid(hound, "dead", hound_png, 128, 96, 8, 10.0, false, range(21, 27))
	_save(hound, "res://assets/generated/mastin_frames.tres")

	var bearer := SpriteFrames.new()
	var pbp := "res://assets/enemies/portaestandarte/portaestandarte.png"
	# Celdas de 320x240, 8 columnas.
	_add_grid(bearer, "idle", pbp, 320, 240, 8, 7.0, true, range(0, 6))
	_add_grid(bearer, "walk", pbp, 320, 240, 8, 11.0, true, range(6, 14))
	_add_grid(bearer, "windup", pbp, 320, 240, 8, 8.0, false, range(14, 17))
	_add_grid(bearer, "slash", pbp, 320, 240, 8, 15.0, false, range(17, 21))
	_add_grid(bearer, "slash2", pbp, 320, 240, 8, 15.0, false, range(21, 25))
	_add_grid(bearer, "sheathe", pbp, 320, 240, 8, 8.0, false, range(25, 29))
	_add_grid(bearer, "dash", pbp, 320, 240, 8, 14.0, false, range(29, 32))
	_add_grid(bearer, "raise", pbp, 320, 240, 8, 8.0, false, range(32, 36))
	_add_grid(bearer, "command", pbp, 320, 240, 8, 6.0, false, range(36, 38))
	_add_grid(bearer, "hit", pbp, 320, 240, 8, 8.0, false, [38])
	_add_grid(bearer, "dead", pbp, 320, 240, 8, 6.5, false, range(39, 47))
	_add_grid(bearer, "duel", pbp, 320, 240, 8, 7.0, true, range(47, 51))
	_add_grid(bearer, "spin", pbp, 320, 240, 8, 11.0, false, range(51, 54))
	_save(bearer, "res://assets/generated/portaestandarte_frames.tres")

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


# Igual que _add_indices pero para hojas empaquetadas en cuadricula (cols columnas).
func _add_grid(frames: SpriteFrames, animation: String, path: String, frame_w: int, frame_h: int, cols: int, fps: float, loop: bool, indices: Array) -> void:
	var texture := load(path) as Texture2D
	if texture == null:
		push_error("No se pudo cargar " + path)
		return
	frames.add_animation(animation)
	frames.set_animation_speed(animation, fps)
	frames.set_animation_loop(animation, loop)
	for i in indices:
		var idx := int(i)
		var col := idx % cols
		var row := int(idx / cols)
		var atlas := AtlasTexture.new()
		atlas.atlas = texture
		atlas.region = Rect2(col * frame_w, row * frame_h, frame_w, frame_h)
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
