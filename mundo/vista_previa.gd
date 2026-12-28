@tool
extends Node2D

# Solo para el editor: enseña una sala en overworld.tscn, que en la partida se
# llena desde overworld.gd. Para cambiar la sala, abrir su escena en mundo/salas/.

const Rooms := preload("res://mundo/datos/rooms.gd")

@export var sala := Rooms.START:
	set(value):
		sala = value
		_mostrar()


func _validate_property(property: Dictionary) -> void:
	if property.name == "sala":
		property.hint = PROPERTY_HINT_ENUM
		property.hint_string = ",".join(Rooms.ids())


func _ready() -> void:
	_mostrar()


func _mostrar() -> void:
	if not Engine.is_editor_hint() or not is_inside_tree():
		return
	for child in get_children(true):
		child.queue_free()
	var scene: PackedScene = load(Rooms.path_of(sala))
	add_child(scene.instantiate(), false, Node.INTERNAL_MODE_FRONT)
