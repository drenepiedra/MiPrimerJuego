extends Node

# Prueba los poderes, los objetos y los botones redondos (con clics de raton reales).
# Ejecutar: godot --headless --path . res://tests/powers_check.tscn


func _ready() -> void:
	GameState.save_enabled = false
	_watchdog()
	var main = load("res://torre/main.tscn").instantiate()
	add_child(main)
	await get_tree().process_frame
	await get_tree().process_frame
	var player = get_tree().get_first_node_in_group("player")
	var powers = player.powers
	var bar = main.hud.get_node("Root").get_children().filter(func(n) -> bool: return n.has_method("setup"))[0]
	player.global_position = Vector2(640, 360)

	# 1) Sin comprarlo, un poder no se usa.
	assert(not powers.cast("nova"))

	# 2) Nova: dana cerca, no lejos, y se recarga.
	var near = await _only_enemy(main, Vector2(720, 360))
	var far = main._spawn_enemy("goblin", Vector2(1100, 360))
	far.set_physics_process(false)
	player.apply_upgrades({"nova": 1, "ice": 1, "shield": 1, "bolt": 1})
	var far_hp: int = far.health
	var near_hp: int = near.health
	await _key(KEY_1)
	print("NOVA cerca %d -> %d, lejos %d -> %d" % [near_hp, near.health, far_hp, far.health])
	assert(near.health < near_hp and far.health == far_hp)
	assert(powers.cooldown_left("nova") > 0.0 and not powers.cast("nova"))

	# 3) Hielo: el enemigo no se mueve y luego vuelve a andar.
	near = await _only_enemy(main, Vector2(800, 360))
	near.set_physics_process(true)
	player.health = 100
	await _key(KEY_2)
	var pos: Vector2 = near.global_position
	await get_tree().create_timer(1.0).timeout
	assert(near.global_position == pos)
	await get_tree().create_timer(2.2).timeout
	print("HIELO quieto en %s, luego en %s" % [pos, near.global_position])
	assert(near.global_position != pos and near.modulate == Color.WHITE)

	# 4) Escudo: sin dano.
	near = await _only_enemy(main, Vector2(1100, 600))
	player.health = 100
	player._invuln = 0.0
	await _key(KEY_3)
	player.take_damage(50, Vector2.ZERO)
	assert(player.health == 100)
	powers.shield_left = 0.0

	# 5) Rayo: sin nadie cerca no se gasta; con dos enemigos salta entre ellos.
	assert(not powers.cast("bolt") and powers.cooldown_left("bolt") == 0.0)
	near = await _only_enemy(main, Vector2(740, 360))
	far = main._spawn_enemy("goblin", Vector2(900, 360))
	far.set_physics_process(false)
	near_hp = near.health
	far_hp = far.health
	await _key(KEY_4)
	print("RAYO %d -> %d y %d -> %d" % [near_hp, near.health, far_hp, far.health])
	assert(near.health < near_hp and far.health < far_hp)

	# 6) Armadura y pluma de fenix.
	player.apply_upgrades({"armor": 4})
	player.health = 100
	player._invuln = 0.0
	player.take_damage(50, player.global_position + Vector2(5, 0))
	print("ARMADURA 50 de golpe -> vida ", player.health)
	assert(player.health == 66)
	player.add_item("phoenix")
	player._invuln = 0.0
	player.take_damage(999, player.global_position + Vector2(5, 0))
	print("FENIX vida=%d plumas=%d" % [player.health, player.item_count("phoenix")])
	assert(not player.dead and player.health == 50 and player.item_count("phoenix") == 0)

	# 7) Iman: una moneda lejana llega sola.
	player.apply_upgrades({"magnet": 3})
	var coins0: int = main.coins
	main._spawn_pickup("coin", 2, player.global_position + Vector2(0, 180))
	await get_tree().create_timer(1.2).timeout
	assert(main.coins == coins0 + 2)

	# 8) Clic en la bolsa abre la tienda, no ataca, y comprar con clic funciona.
	#    Los botones solo salen en calma, sin enemigos vivos.
	for e in get_tree().get_nodes_in_group("enemies"):
		e.queue_free()
	await get_tree().create_timer(0.6).timeout
	assert(main.hud.calm)
	main.coins = 30
	player._attack_cd = 0.0
	await _click(bar.get_node("Tienda"))
	assert(main.shop_open and player._attack_cd == 0.0)
	var shop = main.get_children().filter(func(n) -> bool: return n.has_method("_buy"))[0]
	await _click(shop._cells["ice"]["button"])
	print("CLIC compra hielo: nivel=%d monedas=%d" % [powers.level("ice"), main.coins])
	assert(powers.level("ice") == 1 and main.coins == 16)
	await _key(KEY_T)
	assert(not main.shop_open and not get_tree().paused)

	# 9) Clic en un poder que no tienes abre la tienda en ese poder.
	await _click(bar._power_btns[3])
	await get_tree().process_frame
	assert(main.shop_open)
	shop = main.get_children().filter(func(n) -> bool: return n.has_method("_buy"))[0]
	assert(shop._name_label.text == "RAYO EN CADENA")
	shop.close()

	print("POWERS CHECK OK")
	get_tree().quit()


func _only_enemy(main, pos: Vector2):
	for e in get_tree().get_nodes_in_group("enemies"):
		e.queue_free()
	await get_tree().process_frame
	var enemy = main._spawn_enemy("goblin", pos)
	enemy.set_physics_process(false)
	return enemy


func _key(code: Key) -> void:
	for pressed in [true, false]:
		var ev := InputEventKey.new()
		ev.keycode = code
		ev.physical_keycode = code
		ev.pressed = pressed
		Input.parse_input_event(ev)
		await get_tree().process_frame
		await get_tree().process_frame


func _click(control: Control) -> void:
	var at := control.get_viewport().get_screen_transform() * control.get_global_rect().get_center()
	var move := InputEventMouseMotion.new()
	move.position = at
	Input.parse_input_event(move)
	for pressed in [true, false]:
		var ev := InputEventMouseButton.new()
		ev.button_index = MOUSE_BUTTON_LEFT
		ev.position = at
		ev.pressed = pressed
		Input.parse_input_event(ev)
		await get_tree().process_frame
		await get_tree().process_frame


func _watchdog() -> void:
	await get_tree().create_timer(40.0).timeout
	push_error("POWERS CHECK TIMEOUT")
	get_tree().quit(1)
