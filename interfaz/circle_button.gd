@tool
extends Button

# Boton redondo con icono pixel art. Lo usan la barra de acciones y la tienda.

const Catalog := preload("res://interfaz/catalog.gd")
const DISCS := preload("res://assets/ui/circle_buttons.png")
const DISC_PX := 26
const PIXEL := 2.0  # cada pixel del dibujo ocupa 2x2 en pantalla
const DIAMETER := DISC_PX * PIXEL

enum Look { NORMAL, HIGHLIGHT, LOCKED, GOLD }

@export var icon_name := "shop":  # uno de ICONS, en catalog.gd
	set(value):
		icon_name = value
		queue_redraw()
@export var look := Look.NORMAL:
	set(value):
		look = value
		queue_redraw()
@export var key_hint := ""       # tecla, abajo a la izquierda
var count_text := ""     # cantidad o segundos que faltan
var cooldown := 0.0      # 1 = recien usado, 0 = listo
var highlighted := false


func _init() -> void:
	custom_minimum_size = Vector2(DIAMETER, DIAMETER)
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	for state in ["normal", "hover", "pressed", "disabled", "focus", "hover_pressed"]:
		add_theme_stylebox_override(state, StyleBoxEmpty.new())


# Solo cuenta el circulo, no las esquinas del cuadrado.
func _has_point(point: Vector2) -> bool:
	return point.distance_to(size * 0.5) <= DIAMETER * 0.5


func set_state(new_look: Look, new_count := "", new_cooldown := 0.0, new_highlight := false) -> void:
	if new_look == look and new_count == count_text and new_highlight == highlighted \
			and is_equal_approx(new_cooldown, cooldown):
		return
	look = new_look
	count_text = new_count
	cooldown = new_cooldown
	highlighted = new_highlight
	queue_redraw()


func set_icon_name(value: String) -> void:
	if icon_name != value:
		icon_name = value
		queue_redraw()


func _draw() -> void:
	var origin := ((size - Vector2(DIAMETER, DIAMETER)) * 0.5).round()
	var active := highlighted or has_focus() or is_hovered()
	var disc := Look.HIGHLIGHT if active else look
	draw_texture_rect_region(DISCS, Rect2(origin, Vector2(DIAMETER, DIAMETER)),
		Rect2(disc * DISC_PX, 0, DISC_PX, DISC_PX))

	var tint := Color(0.42, 0.42, 0.52) if look == Look.LOCKED else Color.WHITE
	var push := Vector2(0, PIXEL) if button_pressed else Vector2.ZERO
	draw_texture_rect_region(Catalog.ICON_SHEET,
		Rect2(origin + Vector2(5, 5) * PIXEL + push, Vector2(16, 16) * PIXEL),
		Catalog.icon_rect(icon_name), tint)

	if cooldown > 0.0:
		_draw_cooldown(origin)
	if key_hint != "":
		_draw_text(key_hint, origin + Vector2(1, DIAMETER - 1), Color(0.78, 0.95, 0.9), HORIZONTAL_ALIGNMENT_LEFT)
	if count_text != "":
		_draw_text(count_text, origin + Vector2(DIAMETER - 1, DIAMETER - 1), Color(1.0, 0.88, 0.45), HORIZONTAL_ALIGNMENT_RIGHT)


# Sombra que baja como un reloj de arena mientras el poder se recarga.
func _draw_cooldown(origin: Vector2) -> void:
	var rows := ceili(20 * cooldown)
	for i in rows:
		var y := 3 + i
		var half := floorf(sqrt(100.0 - pow(y + 0.5 - 13.0, 2)))
		draw_rect(Rect2(origin + Vector2(13.0 - half, y) * PIXEL, Vector2(half * 2.0, 1) * PIXEL),
			Color(0.03, 0.02, 0.07, 0.72))


func _draw_text(text: String, pos: Vector2, color: Color, align: HorizontalAlignment) -> void:
	# La letra del juego confunde la T con la C: aqui va la fuente normal.
	var font := ThemeDB.fallback_font
	if align == HORIZONTAL_ALIGNMENT_RIGHT:
		pos.x -= font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x
	draw_string_outline(font, pos, text, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, 6, Color(0.05, 0.04, 0.1))
	draw_string(font, pos, text, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, color)
