extends VBoxContainer

# Columna de botones redondos a la derecha: tienda, arma, pocion y poderes.
# Cada boton se puede pulsar con el raton o con su tecla.

const Catalog := preload("res://interfaz/catalog.gd")
const CircleButton := preload("res://interfaz/circle_button.gd")
const Look := CircleButton.Look

var _main = null
var _player = null
var _shop_btn: CircleButton
var _weapon_btn: CircleButton
var _potion_btn: CircleButton
var _phoenix_btn: CircleButton
var _power_btns: Array[CircleButton] = []


func setup(main, player) -> void:
	_main = main
	_player = player
	add_theme_constant_override("separation", 6)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

	_shop_btn = _add_button("shop", "T", "Tienda", func() -> void: _main.open_shop())
	_shop_btn.look = Look.GOLD
	_add_gap()
	_weapon_btn = _add_button("sword", "Q", "Cambiar de arma", func() -> void: _player.switch_weapon())
	_potion_btn = _add_button("potion", "R", "Beber poción", _on_potion)
	_phoenix_btn = _add_button("phoenix", "", "Pluma de fénix: revive sola si caes", _on_phoenix)
	_add_gap()
	for i in Catalog.POWERS.size():
		var power: Dictionary = Catalog.POWERS[i]
		_power_btns.append(_add_button(power["id"], str(i + 1), power["name"].capitalize(), _on_power.bind(i)))

	# Centrada en altura y pegada al muro derecho, fuera del suelo de la arena.
	reset_size()
	position = Vector2(1280 - 4 - size.x, roundf((720 - size.y) * 0.5) + 14)


func _add_button(icon_name: String, key: String, hint: String, action: Callable) -> CircleButton:
	var btn := CircleButton.new()
	btn.icon_name = icon_name
	btn.key_hint = key
	btn.tooltip_text = hint
	btn.focus_mode = Control.FOCUS_NONE  # el mando sigue jugando, no navega aqui
	btn.pressed.connect(action)
	add_child(btn)
	return btn


func _add_gap() -> void:
	var gap := Control.new()
	gap.custom_minimum_size = Vector2(0, 4)
	gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(gap)


func _process(_delta: float) -> void:
	if _player == null:
		return
	_weapon_btn.set_icon_name(_player.weapon)
	_update_item(_potion_btn, "potion")
	_update_item(_phoenix_btn, "phoenix")
	for i in _power_btns.size():
		var id: String = Catalog.POWERS[i]["id"]
		var btn := _power_btns[i]
		if _player.powers.level(id) == 0:
			btn.set_state(Look.LOCKED)
			continue
		var left: float = _player.powers.cooldown_left(id)
		var text := str(ceili(left)) if left > 0.0 else ""
		var chosen: bool = _player._using_pad and _player.powers.selected == i
		btn.set_state(Look.NORMAL if left > 0.0 else Look.GOLD, text,
			left / _player.powers.cooldown_total(id), chosen)


func _update_item(btn: CircleButton, id: String) -> void:
	var amount: int = _player.item_count(id)
	btn.set_state(Look.NORMAL if amount > 0 else Look.LOCKED, "x%d" % amount if amount > 0 else "")


# Pulsar algo que aun no tienes abre la tienda justo en ese objeto.
func _on_potion() -> void:
	if _player.item_count("potion") > 0:
		_player.use_potion()
	else:
		_main.open_shop("potion")


func _on_phoenix() -> void:
	if _player.item_count("phoenix") == 0:
		_main.open_shop("phoenix")


func _on_power(index: int) -> void:
	var id: String = Catalog.POWERS[index]["id"]
	if _player.powers.level(id) > 0:
		_player.powers.cast(id)
	else:
		_main.open_shop(id)
