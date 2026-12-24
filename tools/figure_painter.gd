extends "res://tools/boss_painter.gd"

# Atajos sobre boss_painter.gd para montar figuras: cada pieza se da en las
# coordenadas de su articulacion (t) y se pinta con una rampa de color.

var center := Vector2.ZERO  # origen de la figura en la celda


func _cone(t: Transform2D, a: Vector2, b: Vector2, ra: float, rb: float, ramp: Array[Color], grain := 0.0) -> void:
	_paint(_cones([[t * a, t * b, ra, rb]], 0.0, 0.0), ramp, maxf(ra, rb), grain)


# Trazo plano, sin volumen.
func _dab(t: Transform2D, a: Vector2, b: Vector2, r: float, color: Color) -> void:
	_dark(_cones([[t * a, t * b, r, r]], 0.0, 0.0), color)


func _shape(t: Transform2D, pts: Array, ramp: Array[Color], bevel: float, grain := 0.0) -> void:
	var out := PackedVector2Array()
	for q in pts:
		out.append(t * q)
	_paint(_poly(out), ramp, bevel, grain)


func _curve(t: Transform2D, pts: Array, ramp: Array[Color], bevel: float, grain := 0.0) -> void:
	_paint(_poly(_smooth(t, pts)), ramp, bevel, grain)


func _at(offset: Vector2, angle := 0.0, size := Vector2.ONE) -> Transform2D:
	return Transform2D(angle, size, 0.0, center + offset)


# Pose a partir de la de base.
func _merge(base: Dictionary, over: Dictionary) -> Dictionary:
	var p := base.duplicate()
	p.merge(over, true)
	return p
