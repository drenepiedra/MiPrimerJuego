@tool
extends "res://mundo/piezas/pieza.gd"

# Enemigo que espera en la sala. Vida, golpe y dibujo salen de su ficha: STATS en
# enemigos/field_enemy.gd (Campo) o enemigos/zone_enemy.gd (Bosque, Forjas y Cumbres).

const FIELD := "res://enemigos/field_enemy.gd"
const ZONE := "res://enemigos/zone_enemy.gd"
const TOWER := "res://enemigos/enemy.gd"
const FEET := 24.0

@export var tipo := "ashigaru":
	set(value):
		tipo = value
		refrescar()


func _validate_property(property: Dictionary) -> void:
	super(property)
	if property.name == "tipo":
		desplegable(property, load(FIELD).STATS.keys() + load(ZONE).STATS.keys())


func refrescar() -> void:
	if not is_inside_tree():
		return
	var field: Script = load(FIELD)
	var zone: Script = load(ZONE)
	if field.STATS.has(tipo):
		retratar(field.FIELD_FRAMES[tipo], Vector2(0, field.STATS[tipo]["y"]))
	elif zone.STATS.has(tipo):
		retratar(zone.ZONE_FRAMES[tipo], zone.STATS[tipo]["at"])
	else:
		retratar(load(TOWER).FRAMES[tipo], Vector2.ZERO)


# Primer dibujo de la animacion de estar quieto.
func retratar(frames: SpriteFrames, at: Vector2) -> void:
	var anim := "fly" if frames.has_animation("fly") else "idle"
	poner(frames.get_frame_texture(anim, 0), 1, 1, 0)
	offset = at


func aportar(sala: Dictionary, at: Vector2) -> void:
	apuntar(sala, "enemies", [tipo, at.x, at.y])
