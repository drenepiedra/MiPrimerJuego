extends "res://tools/build_sprite_frames.gd"

# Animaciones de los enemigos y jefes de las zonas nuevas (tools/zone_sheets.gd).
# Ejecutar despues de importar las hojas:
#   godot --headless --path . --script res://tools/build_zone_frames.gd

const Sheets := preload("res://tools/zone_sheets.gd")


func _initialize() -> void:
	for id in Sheets.SHEETS:
		var sheet: Dictionary = Sheets.SHEETS[id]
		var frames := SpriteFrames.new()
		for anim in sheet["anims"]:
			var a: Array = sheet["anims"][anim]
			_add_grid(frames, anim, Sheets.DIR + id + ".png", sheet["cell"].x, sheet["cell"].y, Sheets.COLS, a[2], a[3], range(a[0], a[1] + 1))
		_save(frames, "res://assets/generated/%s_frames.tres" % id)
	quit(0)
