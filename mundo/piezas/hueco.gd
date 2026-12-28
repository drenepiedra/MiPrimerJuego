@tool
extends Control

# Barranco (no se pasa), muro de roca o lago helado. Se estira con los tiradores.
# El suelo lleva pintados sus bordes: despues de moverlo hay que ejecutar
# tools/make_room_grounds.gd (ver LEEME.md).

const Pieza := preload("res://mundo/piezas/pieza.gd")
const LISTAS := {"barranco": "pits", "muro": "walls", "hielo": "ice"}

@export_enum("barranco", "muro", "hielo") var tipo := "barranco":
	set(value):
		tipo = value
		queue_redraw()


func _draw() -> void:
	var box := Rect2(Vector2.ZERO, size)
	match tipo:
		"barranco":
			draw_rect(box, Color(0.03, 0.02, 0.05, 0.62))
			draw_rect(box, Color(0.75, 0.6, 0.95), false, 3.0)
		"muro":
			var tex: Texture2D = owner.borde() if owner and owner.has_method("borde") else null
			if tex:
				draw_texture_rect(tex, box, true)
			draw_rect(box, Color(1.0, 0.8, 0.5), false, 3.0)
		"hielo":
			var points := PackedVector2Array()
			for i in 49:
				points.append(size * 0.5 + Vector2.from_angle(TAU * i / 48.0) * size * 0.5)
			draw_polyline(points, Color(0.6, 0.95, 1.0), 3.0)


func aportar(sala: Dictionary, at: Vector2) -> void:
	Pieza.apuntar(sala, LISTAS[tipo], Rect2(at, size))
