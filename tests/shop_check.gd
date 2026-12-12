extends Node

# Comprueba compras de la tienda y mejoras aplicadas al jugador.
# Ejecutar: godot --headless --path . res://tests/shop_check.tscn


func _ready() -> void:
	GameState.save_enabled = false
	var main = load("res://main.tscn").instantiate()
	add_child(main)
	await get_tree().process_frame
	await get_tree().process_frame

	var player = get_tree().get_first_node_in_group("player")
	main.coins = 100
	main.hud.set_coins(100)
	player.health = 50

	var shop = load("res://shop.tscn").instantiate()
	add_child(shop)
	shop.open(player, main)

	shop._buy(shop.ITEMS[0]) # vitalidad: +20 vida, cuesta 15
	shop._buy(shop.ITEMS[1]) # filo: +10 daño, cuesta 12
	shop._buy(shop.ITEMS[6]) # poción: cura 40, cuesta 4

	print("TIENDA: monedas=%d vida=%d/%d daño=%d" % [
		main.coins, player.health, player.max_health, player.attack_damage
	])
	var ok: bool = main.coins == 69 \
		and player.max_health == 120 \
		and player.attack_damage == 40 \
		and player.health == 110

	shop.close()
	print("SHOP TEST ", "OK" if ok else "FAIL")
	get_tree().quit()
