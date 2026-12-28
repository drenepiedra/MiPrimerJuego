@tool
extends "res://mundo/piezas/pieza.gd"

# Casa, arbol, farol, estandarte... Lo que choca y lo que da luz sale de su ficha
# en mundo/datos/scenery_props.gd o zone_scenery.gd.

@export var dibujo := "lantern":
	set(value):
		dibujo = value
		refrescar()
@export_range(0, 11) var fotograma := 0:
	set(value):
		fotograma = value
		refrescar()
@export var espejo := false:
	set(value):
		espejo = value
		refrescar()


func _validate_property(property: Dictionary) -> void:
	super(property)
	if property.name == "dibujo":
		desplegable(property, load(PROPS).names())


func refrescar() -> void:
	mostrar(dibujo, fotograma, espejo)


func aportar(sala: Dictionary, at: Vector2) -> void:
	var prop := [dibujo, at.x, at.y, fotograma]
	if espejo:
		prop.append(true)
	apuntar(sala, "props", prop)
