extends Node2D

# Numero que salta al golpear a un enemigo: la vida que le quita ese golpe.
# Los criticos salen mas grandes, dorados y con "!". Lo crea enemy.gd.
# Colores y tamaños se cambian en numero.tscn, desde el Inspector.

@export var color := Color(1.0, 0.97, 0.88)
@export var font_size := 32          # la letra es pixel art de 16: mejor multiplos de 16
@export var crit_color := Color(1.0, 0.74, 0.16)
@export var crit_font_size := 48
@export var rise := 34.0             # pixeles que sube
@export var seconds := 0.7
@export var crit_seconds := 1.0

@onready var _label: Label = $Texto


# Se llama con el numero ya colocado en la sala.
func show_hit(amount: int, crit: bool) -> void:
	_label.text = "%d!" % amount if crit else str(amount)
	_label.add_theme_font_size_override("font_size", crit_font_size if crit else font_size)
	_label.add_theme_color_override("font_color", crit_color if crit else color)
	z_index += 1 if crit else 0  # el critico, por encima de los demas
	var life := crit_seconds if crit else seconds
	# Empieza ya grande: se lee tambien durante la pausa del golpe.
	scale = Vector2.ONE * (1.6 if crit else 1.25)
	var pop := create_tween()
	pop.tween_property(self, "scale", Vector2.ONE, 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	var move := create_tween().set_parallel()
	move.tween_property(self, "position", position + Vector2(randf_range(-14.0, 14.0), -rise), life).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	move.tween_property(self, "modulate:a", 0.0, life * 0.4).set_delay(life * 0.6)
	move.finished.connect(queue_free)
