extends Node

# Prueba de los ataques que caen al piso: Espectro, Luna y Gólem marcan dianas
# rojas y dejan caer algo encima; la Bestia no los usa. El golpe solo hace daño
# dentro de la diana.
# Ejecutar: godot --headless --path . res://tests/strike_check.tscn

const CASES := {5: "arcane", 10: "", 15: "moon", 30: "rock"}
const Hazard := preload("res://efectos/hazard.tscn")


func _ready() -> void:
	GameState.save_enabled = false
	Engine.time_scale = 3.0
	var main = load("res://torre/main.tscn").instantiate()
	add_child(main)
	await get_tree().process_frame
	var player = get_tree().get_first_node_in_group("player")

	for floor_num in CASES:
		main.floor_number = floor_num
		main._build_floor()
		await get_tree().process_frame
		var seen := {}
		var own_attack := false
		var t := 0.0
		while t < 13.0:
			await get_tree().physics_frame
			t += get_physics_process_delta_time()
			player.health = 100
			for hz in get_tree().get_nodes_in_group("hazards"):
				if hz.mode == "strike":
					seen[hz.variant] = true
				else:
					own_attack = true
		print("STRIKE piso %d: caen=%s ataque propio=%s" % [floor_num, str(seen.keys()), str(own_attack)])
		_check(own_attack, "el jefe del piso %d perdio su ataque propio" % floor_num)
		_check(seen.keys() == ([] if CASES[floor_num] == "" else [CASES[floor_num]]), "lluvia inesperada en el piso %d" % floor_num)

	# Daño: dentro de la diana si, justo fuera (de lado y por debajo) no.
	main._clear_crates()
	for node in get_tree().get_nodes_in_group("enemies") + get_tree().get_nodes_in_group("hazards"):
		node.queue_free()
	await get_tree().process_frame
	for case in [[Vector2(0, 0), true], [Vector2(50, 0), true], [Vector2(75, 0), false], [Vector2(0, 48), false]]:
		player.global_position = Vector2(640, 360) + case[0]
		player.health = 100
		player._invuln = 0.0
		var hz = Hazard.instantiate()
		hz.mode = "strike"
		hz.variant = "rock"
		hz.radius = 56.0
		hz.delay = 0.3
		hz.damage = 10
		hz.position = Vector2(640, 360)
		main.world.add_child(hz)
		await get_tree().create_timer(1.2).timeout
		_check((player.health < 100) == case[1], "daño incorrecto a %s" % str(case[0]))
		_check(not is_instance_valid(hz), "el golpe no se borra")
	print("STRIKE CHECK OK")
	get_tree().quit()


func _check(ok: bool, text: String) -> void:
	if not ok:
		push_error("STRIKE CHECK: " + text)
		get_tree().quit(1)
		assert(false, text)
