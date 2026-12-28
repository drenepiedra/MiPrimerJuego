@tool
extends "res://mundo/piezas/pieza.gd"

# Objeto de la historia (lista y textos: mundo/datos/relics.gd). Se coge cuando ya
# no queda nadie que lo defienda.

@export var objeto := "trozo_trincheras"
@export var despues_de := ""  ## Marca de la partida sin la que no aparece, por ejemplo "capitan".


func _validate_property(property: Dictionary) -> void:
	super(property)
	if property.name == "objeto":
		desplegable(property, load("res://mundo/datos/relics.gd").PIECES.keys())


func refrescar() -> void:
	mostrar("rag")


func aportar(sala: Dictionary, at: Vector2) -> void:
	var relic := {"id": objeto, "at": at}
	if despues_de != "":
		relic["after"] = despues_de
	apuntar(sala, "relics", relic)
