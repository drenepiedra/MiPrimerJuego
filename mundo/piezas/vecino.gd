@tool
extends "res://mundo/piezas/pieza.gd"

# Vecino con quien se habla. Lo que dice cada uno esta en mundo/datos/world_texts.gd.

@export_enum("hana", "tobei") var quien := "hana":
	set(value):
		quien = value
		refrescar()
@export var nombre := ""
@export var mira_a_la_izquierda := false:
	set(value):
		mira_a_la_izquierda = value
		refrescar()
@export var sentado := false  ## Sentado no se gira hacia el jugador.
@export var medio_ancho := 14.0  ## Lo que ocupa a cada lado al chocar con el.


func refrescar() -> void:
	if not is_inside_tree():
		return
	poner(load("res://assets/characters/aldea/%s.png" % quien), 12, 1, 0)
	offset = Vector2(0, -24)
	flip_h = mira_a_la_izquierda


func aportar(sala: Dictionary, at: Vector2) -> void:
	apuntar(sala, "npcs", {"id": quien, "name": nombre, "at": at, "flip": mira_a_la_izquierda, "seated": sentado, "half": medio_ancho})
