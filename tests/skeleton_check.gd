extends Node

# Prueba del Esqueleto Espectral: quedarse lejos con los shuriken ya no basta.
#  - De lejos usa la guadaña lanzada, los huesos y el salto, y los tres hacen daño.
#  - La guadaña vuelve siempre a sus manos y rechaza los shuriken al girar
#    (y uno de cada tres cuando camina).
#  - Durante el salto es intocable y al caer recupera su colision.
#  - Las cajas paran la guadaña y los huesos.
# Ejecutar: godot --headless --path . res://tests/skeleton_check.tscn

const Projectile := preload("res://efectos/projectile.tscn")
const FAR := {"throw_windup": "scythe", "bones_windup": "bones", "leap_windup": "leap"}

var main
var player
var boss


func _ready() -> void:
	GameState.save_enabled = false
	Engine.time_scale = 3.0
	main = load("res://torre/main.tscn").instantiate()
	add_child(main)
	await get_tree().process_frame
	player = get_tree().get_first_node_in_group("player")

	for i in FAR.size():
		await _start_boss()
		boss._far_idx = i
		var state: String = FAR.keys()[i]
		var seen := {}
		var hurt := false
		var hit_while_flying := false
		var shot := false
		for tick in 60 * 5:
			await get_tree().physics_frame
			seen[boss._bstate] = true
			hurt = hurt or player.health < player.max_health
			if boss._bstate == "leap" and boss._btimer < 0.3 and not shot:
				shot = true
				var before: int = boss.health
				boss.take_damage(10, Vector2.ZERO)
				hit_while_flying = boss.health < before
			boss._attack_cd = maxf(boss._attack_cd, 0.2 if seen.size() > 2 else 0.0)  # un solo ataque
			if seen.size() > 2 and boss._bstate == "chase" and get_tree().get_nodes_in_group("hazards").is_empty():
				break
		_check(seen.has(state), "no uso %s: %s" % [state, seen.keys()])
		_check(boss._bstate == "chase", "se quedo atascado en %s" % boss._bstate)
		_check(hurt, "%s no hizo daño a un jugador quieto" % state)
		_check(not hit_while_flying, "se le pudo golpear en el aire")
		_check(boss.collision_mask == 4 and not boss._boss_invuln and boss.sprite.position == Vector2.ZERO, "mal estado tras %s" % state)
		print("SKELETON %s: %s" % [FAR[state], seen.keys()])

	await _check_deflect()
	await _check_crates()
	await _check_corner()
	await _check_frozen_slash()
	await _check_death_mid_throw()
	print("SKELETON CHECK OK")
	get_tree().quit()


func _start_boss() -> void:
	main.floor_number = 20
	main._build_floor()
	main._clear_crates()
	await get_tree().process_frame
	boss = main.boss_enemy
	boss.global_position = Vector2(400, 360)
	boss._attack_cd = 0.05
	player.global_position = Vector2(820, 360)
	player.velocity = Vector2.ZERO
	player.health = player.max_health
	player._invuln = 0.0


func _shuriken(at: Vector2, velocity: Vector2) -> void:
	var p = Projectile.instantiate()
	p.damage = 20
	p.velocity = velocity
	p.position = at
	main.world.add_child(p)


func _check_deflect() -> void:
	await _start_boss()
	boss._bstate = "spin"
	boss._btimer = 0.6
	boss._did_hit = true
	_shuriken(boss.global_position + Vector2(150, 0), Vector2(-720, 0))
	await get_tree().create_timer(0.4).timeout
	_check(boss.health == boss.max_health, "el giro no rechazo el shuriken")
	boss._bstate = "chase"
	boss._attack_cd = 9.0
	_shuriken(boss.global_position + Vector2(150, 0), Vector2(-720, 0))
	await get_tree().create_timer(0.5).timeout
	_check(boss.health == boss.max_health - 20, "el shuriken deberia dañarlo cuando no gira")
	for i in 2:
		_shuriken(boss.global_position + Vector2(150, 0), Vector2(-720, 0))
		await get_tree().create_timer(0.5).timeout
	_check(boss.health == boss.max_health - 40, "deberia rechazar uno de cada tres shuriken")


func _check_crates() -> void:
	for idx in [0, 1]:
		await _start_boss()
		main._add_crate_group(Rect2(590, 300, 60, 120))
		var walls: Array[Rect2] = [Rect2(590, 300, 60, 120)]
		boss.obstacles = walls
		boss._far_idx = idx
		for tick in 60 * 2:
			await get_tree().physics_frame
			if tick > 10:
				boss._attack_cd = 5.0  # un solo ataque
		_check(player.health == player.max_health, "el ataque %d atraveso las cajas" % idx)


# Una hilera que corta la esquina de una caja tampoco sale por detras.
func _check_corner() -> void:
	await _start_boss()
	boss._bstate = "recover"
	boss._btimer = 9.0
	boss.global_position = Vector2(819.68, 378.46)
	var walls: Array[Rect2] = [Rect2(800, 300, 60, 60)]
	boss.obstacles = walls
	boss._raise_bones(Vector2(0.8, -0.6))
	_check(get_tree().get_nodes_in_group("hazards").is_empty(), "los huesos cortaron la esquina de una caja")


# Si el hielo lo para a mitad del giro, el tajo sigue visible al descongelarse.
func _check_frozen_slash() -> void:
	await _start_boss()
	boss._bstate = "spin_windup"
	boss._btimer = 0.0
	while boss._bstate != "spin":
		await get_tree().physics_frame
	boss.freeze(3.0)
	await get_tree().create_timer(1.6).timeout
	_check(boss._bstate == "spin" and not get_tree().get_nodes_in_group("hazards").is_empty(), "el tajo se borro durante el hielo")


func _check_death_mid_throw() -> void:
	await _start_boss()
	boss._far_idx = 0
	while boss._bstate != "disarmed":
		await get_tree().physics_frame
	boss.take_damage(99999, Vector2.ZERO)
	await get_tree().create_timer(1.5).timeout
	_check(get_tree().get_nodes_in_group("projectiles").is_empty(), "la guadaña quedo suelta al morir")


func _check(ok: bool, text: String) -> void:
	if not ok:
		push_error("SKELETON CHECK: " + text)
		get_tree().quit(1)
		assert(false, text)
