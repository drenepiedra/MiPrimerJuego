@tool
extends "res://mundo/piezas/pieza.gd"

# Sitios que se usan: donde se descansa, la puerta de la torre, el mastil de la
# Primera Bandera (uno por sala) y los postes del Garfio (los que hagan falta).

const DIBUJOS := {"santuario": "shrine", "torre": "tower_gate", "mastil": "mast", "poste": "hook_post"}

@export_enum("santuario", "torre", "mastil", "poste") var tipo := "santuario":
	set(value):
		tipo = value
		refrescar()


func refrescar() -> void:
	mostrar(DIBUJOS[tipo])


func aportar(sala: Dictionary, at: Vector2) -> void:
	match tipo:
		"santuario":
			sala["shrine"] = at
		"torre":
			sala["tower"] = at
		"mastil":
			sala["mast"] = at
		"poste":
			apuntar(sala, "hooks", at)
