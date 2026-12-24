extends "res://tools/figure_painter.gd"

# Dibuja la espada de luz del Ángel (assets/projectiles/light_sword.png):
# 4 fotogramas; la hoja es rigida, solo corre un brillo por ella.
# Ejecutar: godot --headless --path . --script res://tools/make_light_sword.gd

const OUT := "res://assets/projectiles/light_sword.png"
const GOLD: Array[Color] = [Color8(120, 66, 20), Color8(186, 116, 32), Color8(240, 178, 56), Color8(255, 226, 124)]
const LIGHT_BLADE: Array[Color] = [Color8(244, 176, 60), Color8(255, 214, 110), Color8(255, 240, 180), Color8(255, 255, 244)]


func _initialize() -> void:
	outline = Color8(150, 80, 20)
	line = Color8(196, 118, 34)
	cell = Vector2i(128, 40)
	center = Vector2(34, 20)
	_save_sheet(OUT, [0, 1, 2, 3], 4, _draw_sword)


func _draw_sword(i: int) -> void:
	var t := _at(Vector2.ZERO)
	_shape(t, [Vector2(0, -6), Vector2(66, -5), Vector2(90, 0), Vector2(66, 5), Vector2(0, 6), Vector2(4, 0)], LIGHT_BLADE, 5.0)
	_dab(t, Vector2(6, 0), Vector2(74, 0), 0.9, Color.WHITE)
	var x := 10.0 + 20.0 * i
	_shape(t, [Vector2(x, -5), Vector2(x + 7, -5), Vector2(x + 1, 5), Vector2(x - 6, 5)], [Color.WHITE] as Array[Color], 2.0)
	_cone(t, Vector2(-26, 0), Vector2(-4, 0), 2.6, 2.6, GOLD)
	for k in 4:
		_dab(t, Vector2(-22 + 5 * k, -2), Vector2(-20 + 5 * k, 2), 0.5, GOLD[0])
	_cone(t, Vector2(-28, 0), Vector2(-28, 0), 4.4, 4.4, GOLD)
	# Guarda en forma de alas.
	for s in [-1.0, 1.0]:
		for k in 3:
			_cone(t, Vector2(-1, 3 * s), Vector2(3 + 5 * k, (15 - 3.5 * k) * s), 2.6, 0.8, GOLD)
	_cone(t, Vector2(0, 0), Vector2(0, 0), 4.6, 4.6, LIGHT_BLADE)
	_outline()
