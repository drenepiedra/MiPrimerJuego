@tool
extends "res://mundo/piezas/pieza.gd"

# Suelo que hace daño o frena: lanzas, telarañas y grietas de fuego.
# Lo que hacen esta en mundo/objetos/ (spear_trap.gd, web.gd y fire_vent.gd).

# tipo -> [lista de la sala, dibujo, columnas, fotograma que se enseña, altura]
const TIPOS := {
	"lanzas": ["traps", "res://assets/world/spears.png", 5, 3, -19.0],
	"telaraña": ["webs", "res://assets/world/zonas/web.png", 1, 0, 0.0],
	"grieta de fuego": ["vents", "res://assets/world/zonas/vent.png", 4, 0, 0.0],
}

@export_enum("lanzas", "telaraña", "grieta de fuego") var tipo := "lanzas":
	set(value):
		tipo = value
		refrescar()


func refrescar() -> void:
	if not is_inside_tree():
		return
	var def: Array = TIPOS[tipo]
	poner(load(def[1]), def[2], 1, def[3])
	offset = Vector2(0, def[4])


func aportar(sala: Dictionary, at: Vector2) -> void:
	apuntar(sala, TIPOS[tipo][0], at)
