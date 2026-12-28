@tool
extends "res://mundo/piezas/pieza.gd"

# Lapida o cartel que se lee con F.

@export_enum("grave", "sign") var dibujo := "grave":
	set(value):
		dibujo = value
		refrescar()
@export var titulo := "PIEDRA GRABADA"
@export_multiline var paginas: PackedStringArray = []


func refrescar() -> void:
	mostrar(dibujo)


func aportar(sala: Dictionary, at: Vector2) -> void:
	apuntar(sala, "lore", {"at": at, "prop": dibujo, "text": textos(titulo, paginas)})


# Paginas como las lee interfaz/dialogue.gd: [quien, texto].
static func textos(quien: String, lista: PackedStringArray) -> Array:
	return Array(lista).map(func(texto: String) -> Array: return [quien, texto])
