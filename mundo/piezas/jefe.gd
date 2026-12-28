@tool
extends "res://mundo/piezas/enemigo.gd"

# Jefe de la zona: uno por sala. Que da al caer y que dice: BOSSES en overworld.gd.

const FIELD_BOSS := "portaestandarte"
const DIR := "res://enemigos/jefes/%s.gd"


func _init() -> void:
	tipo = FIELD_BOSS


func _validate_property(property: Dictionary) -> void:
	super(property)
	if property.name == "tipo":
		desplegable(property, [FIELD_BOSS, "madre_seda", "maestro_yunque", "dama_nieve"])


func refrescar() -> void:
	if not is_inside_tree():
		return
	var file: Script = load(DIR % tipo)
	var at: Vector2 = file.SPRITE_AT if tipo == FIELD_BOSS else file.STATS["at"]
	retratar(load("res://assets/generated/%s_frames.tres" % tipo), at)


func aportar(sala: Dictionary, at: Vector2) -> void:
	sala["boss"] = at
	if tipo != FIELD_BOSS:
		sala["boss_id"] = tipo
