extends SceneTree

# Genera el parche de ruinas con musgo (192x128) en assets/environment/ruin_patch.png.
# Ejecutar: godot --headless --path . --script res://tools/make_ruin_patch.gd


func _initialize() -> void:
	var w := 192
	var h := 128
	var img := Image.create(w, h, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var rng := RandomNumberGenerator.new()
	rng.seed = 61
	var ellipses := [[70, 64, 62, 40], [128, 52, 52, 34], [108, 92, 62, 26], [46, 46, 30, 22], [154, 86, 28, 22]]
	for y in h:
		for x in w:
			var inside := false
			for e in ellipses:
				var dx := float(x - int(e[0])) / float(e[2])
				var dy := float(y - int(e[1])) / float(e[3])
				if dx * dx + dy * dy <= 1.0:
					inside = true
					break
			if not inside:
				continue
			var tx := x / 16
			var ty := y / 16
			var lx := x % 16
			var ly := y % 16
			if lx < 1 or ly < 1:
				img.set_pixel(x, y, Color8(20, 26, 22))
				continue
			var hsh := (tx * 7 + ty * 11) % 5
			var br := 62 + hsh * 3
			var bg := 72 + hsh * 3
			var bb := 62 + hsh * 3
			var col := Color8(br, bg, bb)
			if ly == 1 or lx == 1:
				col = Color8(br + 20, bg + 20, bb + 18)
			if ly == 15 or lx == 15:
				col = Color8(br - 18, bg - 18, bb - 16)
			img.set_pixel(x, y, col)
	for i in 460:
		var mx := rng.randi_range(6, w - 7)
		var my := rng.randi_range(6, h - 7)
		if img.get_pixel(mx, my).a > 0.0:
			var col := Color8(50 + rng.randi_range(0, 45), 104 + rng.randi_range(0, 55), 66)
			for k in 3:
				var px := clampi(mx + rng.randi_range(-1, 1), 0, w - 1)
				var py := clampi(my + rng.randi_range(-1, 1), 0, h - 1)
				if img.get_pixel(px, py).a > 0.0:
					img.set_pixel(px, py, col)
	var err := img.save_png("res://assets/environment/ruin_patch.png")
	print("RUIN PATCH OK: ", err)
	quit()
