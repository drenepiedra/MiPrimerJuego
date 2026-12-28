extends CanvasLayer

# Tienda: panel que sale junto a los botones de la derecha (T, Y o la bolsa).
# Pausa el juego mientras compras y guarda la partida tras cada compra.

const Catalog := preload("res://interfaz/catalog.gd")
const CircleButton := preload("res://interfaz/circle_button.gd")
const Look := CircleButton.Look
const SECTIONS := [
	["PODERES", Catalog.POWERS],
	["MEJORAS", Catalog.UPGRADES],
	["OBJETOS", Catalog.ITEMS],
]

var _player = null
var _main = null
var _cells := {}

@onready var _coins_label: Label = %Monedas
@onready var _name_label: Label = %Nombre
@onready var _desc_label: Label = %Descripcion
@onready var _state_label: Label = %Estado


# Cada articulo es una copia de interfaz/articulo.tscn puesta en shop.tscn.
func _ready() -> void:
	# Pulsar fuera del panel tambien cierra.
	%Fondo.gui_input.connect(func(event: InputEvent) -> void:
		if event is InputEventMouseButton and event.pressed:
			close())
	for cell in %Poderes.get_children() + %Mejoras.get_children() + %Objetos.get_children():
		if not "id" in cell:
			continue  # hueco vacio, para que todas las filas compartan columnas
		var item: Dictionary = Catalog.find(cell.id)
		var btn: CircleButton = cell.get_node("Boton")
		btn.pressed.connect(_buy.bind(item))
		btn.mouse_entered.connect(btn.grab_focus)
		btn.focus_entered.connect(_show_info.bind(item))
		_cells[cell.id] = {"button": btn, "coin": cell.get_node("Precio/Moneda"), "price": cell.get_node("Precio/Cantidad")}


# focus_id: articulo que aparece seleccionado al abrir.
func open(player, main, focus_id := "") -> void:
	_player = player
	_main = main
	get_tree().paused = true
	_refresh()
	_focus_item.call_deferred(focus_id if _cells.has(focus_id) else Catalog.POWERS[0]["id"])


func close() -> void:
	get_tree().paused = false
	queue_free()


func _focus_item(id: String) -> void:
	if is_inside_tree():
		_cells[id]["button"].grab_focus()


func _unhandled_input(event: InputEvent) -> void:
	var close_pressed := false
	if event is InputEventKey and event.pressed and not event.echo:
		close_pressed = event.keycode == KEY_T or event.keycode == KEY_ESCAPE
	elif event is InputEventJoypadButton and event.pressed:
		close_pressed = event.button_index in [JOY_BUTTON_B, JOY_BUTTON_Y, JOY_BUTTON_START]
	if close_pressed:
		close()
		get_viewport().set_input_as_handled()


func _is_consumable(item: Dictionary) -> bool:
	return item in Catalog.ITEMS


func _owned(item: Dictionary) -> int:
	var id: String = item["id"]
	return _player.item_count(id) if _is_consumable(item) else int(_player.upgrade_levels.get(id, 0))


func _price(item: Dictionary) -> int:
	return Catalog.cost(item, 0 if _is_consumable(item) else _owned(item))


func _refresh() -> void:
	_coins_label.text = str(_main.coins)
	for section in SECTIONS:
		for item in section[1]:
			var cell: Dictionary = _cells[item["id"]]
			var owned := _owned(item)
			var maxed := owned >= int(item["max"])
			var affordable: bool = _main.coins >= _price(item)
			var look := Look.NORMAL
			if maxed:
				look = Look.GOLD
			elif not affordable:
				look = Look.LOCKED
			cell["button"].set_state(look, "%d/%d" % [owned, item["max"]] if owned > 0 else "")
			cell["coin"].visible = not maxed
			cell["price"].text = "MÁX" if maxed else str(_price(item))
			var color := Color(1.0, 0.85, 0.4) if affordable or maxed else Color(0.9, 0.42, 0.45)
			cell["price"].add_theme_color_override("font_color", color)


func _show_info(item: Dictionary) -> void:
	_name_label.text = item["name"]
	_desc_label.text = item["desc"]
	var owned := _owned(item)
	if owned >= int(item["max"]):
		_set_state_text("Ya lo tienes al máximo", Color(1.0, 0.85, 0.4))
	elif _main.coins < _price(item):
		_set_state_text("Te faltan %d monedas" % (_price(item) - _main.coins), Color(0.95, 0.5, 0.5))
	elif _is_consumable(item):
		_set_state_text("Llevas %d de %d" % [owned, item["max"]], Color(0.6, 0.9, 0.7))
	else:
		_set_state_text("Nivel %d de %d" % [owned, item["max"]], Color(0.6, 0.9, 0.7))


func _set_state_text(text: String, color: Color) -> void:
	_state_label.text = text
	_state_label.add_theme_color_override("font_color", color)


func _buy(item: Dictionary) -> void:
	var price := _price(item)
	if _owned(item) >= int(item["max"]) or _main.coins < price:
		Audio.play_sfx("hit", 0.6)
		return
	if _is_consumable(item):
		_player.add_item(item["id"])
	else:
		_player.buy_upgrade(item["id"])
	_main.coins -= price
	_main.hud.set_coins(_main.coins)
	Audio.play_sfx("coin", 0.8)
	_main._save_checkpoint()
	_refresh()
	_show_info(item)
