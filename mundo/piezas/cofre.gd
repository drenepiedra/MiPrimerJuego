@tool
extends "res://mundo/piezas/pieza.gd"

# Cofre, o tumba con algo dentro. "clave" es la marca que deja en la partida: no se
# puede repetir, y si se cambia, quien ya lo abrio lo encontrara cerrado.

const Lectura := preload("res://mundo/piezas/lectura.gd")

@export var clave := ""
@export_enum("chest", "grave") var dibujo := "chest":
	set(value):
		dibujo = value
		refrescar()
@export var monedas := 25
@export_enum("ninguno", "potion", "phoenix") var objeto := "ninguno"
@export var titulo := "COFRE"
@export_multiline var paginas: PackedStringArray = []


func refrescar() -> void:
	mostrar(dibujo, 1 if dibujo == "grave" else 0)


func aportar(sala: Dictionary, at: Vector2) -> void:
	var cofre := {"id": clave, "at": at, "coins": monedas, "item": "" if objeto == "ninguno" else objeto,
		"text": Lectura.textos(titulo, paginas)}
	if dibujo != "chest":
		cofre["prop"] = dibujo
		cofre["frame"] = 1
	apuntar(sala, "chests", cofre)
