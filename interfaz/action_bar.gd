extends VBoxContainer

# Columna de botones redondos a la derecha: tienda, arma, pocion y poderes.
# Cada boton se puede pulsar con el raton o con su tecla.

const Catalog := preload("res://interfaz/catalog.gd")
const CircleButton := preload("res://interfaz/circle_button.gd")
const Look := CircleButton.Look

var _main = null
var _player = null

@onready var _weapon_btn: CircleButton = $Arma
@onready var _potion_btn: CircleButton = $Pocion
@onready var _phoenix_btn: CircleButton = $Fenix
@onready var _power_btns: Array[CircleButton] = [$Poder1, $Poder2, $Poder3, $Poder4]  # en el orden de Catalog.POWERS


# Los botones no cogen el foco: el mando sigue jugando, no navega aqui.
func setup(main, player) -> void:
	_main = main
	_player = player
	$Tienda.pressed.connect(func() -> void: _main.open_shop())
	_weapon_btn.pressed.connect(func() -> void: _player.switch_weapon())
	_potion_btn.pressed.connect(_on_potion)
	_phoenix_btn.pressed.connect(_on_phoenix)
	for i in _power_btns.size():
		var power: Dictionary = Catalog.POWERS[i]
		_power_btns[i].icon_name = power["id"]
		_power_btns[i].tooltip_text = power["name"].capitalize()
		_power_btns[i].pressed.connect(_on_power.bind(i))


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
