@tool
extends VBoxContainer

# Un articulo de la tienda: boton redondo con su icono y, debajo, el precio.
# Nombre, precio y descripcion estan en interfaz/catalog.gd.

const Catalog := preload("res://interfaz/catalog.gd")

@export var id := "potion":
	set(value):
		id = value
		_mostrar()


func _validate_property(property: Dictionary) -> void:
	if property.name == "id":
		property.hint = PROPERTY_HINT_ENUM
		property.hint_string = ",".join((Catalog.POWERS + Catalog.UPGRADES + Catalog.ITEMS).map(func(item: Dictionary) -> String: return item["id"]))


func _ready() -> void:
	_mostrar()


func _mostrar() -> void:
	var item := Catalog.find(id)
	if not is_node_ready() or item.is_empty():
		return
	$Boton.set_icon_name(Catalog.icon_of(item))
	$Precio/Cantidad.text = str(Catalog.cost(item, 0))
