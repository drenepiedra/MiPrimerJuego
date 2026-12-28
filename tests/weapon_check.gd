extends Node

# Prueba que cada arma hace solo lo suyo: espada = tajo, shuriken = lanzar.
# Ejecutar: godot --headless --path . res://tests/weapon_check.tscn

const Catalog := preload("res://interfaz/catalog.gd")
const START := Vector2(500, 360)

var _player = null


func _ready() -> void:
	GameState.save_enabled = false
	_watchdog()
	var main = load("res://torre/main.tscn").instantiate()
	add_child(main)
	main._clear_crates()  # sin cajas al azar: la prueba usa posiciones fijas
	await get_tree().process_frame
	await get_tree().process_frame
	for e in get_tree().get_nodes_in_group("enemies"):
		e.queue_free()
	_player = get_tree().get_first_node_in_group("player")
	_player.global_position = START

	# 1) Con la espada, ni clic derecho ni B lanzan nada; el clic izquierdo da el tajo.
	_player.set_weapon("sword")
	await _click(MOUSE_BUTTON_RIGHT)
	assert(_player._attack_cd == 0.0 and _shurikens().is_empty())
	await _pad_b()
	assert(_player._attack_cd == 0.0 and _shurikens().is_empty())
	await _click(MOUSE_BUTTON_LEFT)
	print("ESPADA animacion: ", _player.sprite.animation)
	assert(_player.sprite.animation.begins_with("attack_"))
	await get_tree().create_timer(0.4).timeout
	assert(_shurikens().is_empty())

	# 2) Con los shuriken, clic izquierdo, derecho y B lanzan, sin tajo.
	_player.set_weapon("shuriken")
	for shoot in [_click.bind(MOUSE_BUTTON_LEFT), _click.bind(MOUSE_BUTTON_RIGHT), _pad_b]:
		_player._attack_cd = 0.0
		_player._facing = "down"
		_player.target = null
		await shoot.call()
		assert(_player.sprite.animation.begins_with("throw_"))
		await get_tree().create_timer(0.1).timeout
		var flying := _shurikens()
		print("SHURIKEN animacion %s, en vuelo %d" % [_player.sprite.animation, flying.size()])
		assert(flying.size() == 1)

		# 3) Es el dibujo del boton y va girando.
		var star = flying[0]
		assert(star.sprite.texture == Catalog.ICON_SHEET)
		assert(star.sprite.region_rect == Catalog.icon_rect("shuriken"))
		var angle: float = star.rotation
		await get_tree().process_frame
		await get_tree().process_frame
		assert(star.rotation != angle)
		star.queue_free()
		await get_tree().process_frame

	# 4) Las cuatro direcciones usan su animacion; la izquierda es la derecha en espejo.
	#    Un enemigo pegado no recibe tajo: solo le duele cuando le llega el shuriken.
	var near = main._spawn_enemy("slime", START)
	near.set_physics_process(false)
	var hp: int = near.health
	_player.stars = _player.max_stars
	for data in [[Vector2.RIGHT, "throw_side", false], [Vector2.LEFT, "throw_side", true],
			[Vector2.UP, "throw_up", false], [Vector2.DOWN, "throw_down", false]]:
		near.global_position = START + data[0] * 50.0
		_player.target = near
		_player._attack_cd = 0.0
		_player._attack()
		assert(_player.sprite.animation == data[1] and _player.sprite.flip_h == data[2])
		assert(near.health == hp)
	await get_tree().create_timer(0.15).timeout
	assert(near.health < hp)

	# 5) Al terminar vuelve a la animacion normal.
	await get_tree().create_timer(0.3).timeout
	assert(_player.sprite.animation.begins_with("idle_"))

	# 6) Los shuriken se acaban: sin ninguno no se lanza, y un tajo que acierta devuelve uno.
	for star in _shurikens():
		star.queue_free()
	await get_tree().process_frame
	_player.stars = 1
	_player._attack_cd = 0.0
	_player._attack()
	assert(_player.stars == 0)
	_player._attack_cd = 0.0
	var flying_before := _shurikens().size()
	_player._attack()
	assert(_player.stars == 0 and _shurikens().size() == flying_before)
	_player.set_weapon("sword")
	near.health = 500
	near.global_position = START + Vector2(50, 0)
	_player.target = near
	_player._attack_cd = 0.0
	_player._attack()
	await get_tree().create_timer(0.4).timeout
	print("ESPADA devuelve shuriken: ", _player.stars)
	assert(_player.stars >= 1)

	print("WEAPON CHECK OK")
	get_tree().quit()


func _shurikens() -> Array:
	return get_tree().get_nodes_in_group("projectiles").filter(func(p): return p.friendly)


func _click(button: MouseButton) -> void:
	var ev := InputEventMouseButton.new()
	ev.button_index = button
	ev.pressed = true
	ev.position = Vector2(500, 600)
	ev.global_position = ev.position
	_player._unhandled_input(ev)
	await get_tree().process_frame


func _pad_b() -> void:
	var ev := InputEventJoypadButton.new()
	ev.button_index = JOY_BUTTON_B
	ev.pressed = true
	_player._unhandled_input(ev)
	await get_tree().process_frame


func _watchdog() -> void:
	await get_tree().create_timer(30.0).timeout
	push_error("WEAPON CHECK TIMEOUT")
	get_tree().quit(1)
