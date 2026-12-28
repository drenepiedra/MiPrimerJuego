extends Node

# Prueba del estilo del juego: la pausa del golpe siempre acaba, la camara vuelve a
# su sitio, los shuriken se gastan y vuelven, las rachas pagan y los avisos se aprenden.
# Ejecutar: godot --headless --path . res://tests/muestra_check.tscn

var failed := 0


func check(ok: bool, what: String) -> void:
	print("  %s %s" % ["ok   " if ok else "FALLA", what])
	if not ok:
		failed += 1


func wait(seconds: float) -> void:
	await get_tree().create_timer(seconds, true, false, true).timeout


func _ready() -> void:
	GameState.save_enabled = false
	var main = load("res://mundo/overworld.tscn").instantiate()
	add_child(main)
	await wait(0.1)
	for d in main.get_children():
		if d.has_method("advance"):
			get_tree().paused = false
			d.queue_free()
	var player = main.player
	await wait(0.4)
	check(main.hud.calm and main.hud._bar.visible, "en la aldea, con calma, salen los botones")
	check(main.hud.consejos.showing == "mover", "lo primero que se enseña es moverse")

	main._enter_room("trincheras", Vector2(1880, 455))
	await wait(0.7)
	check(not main.hud.calm and not main.hud._bar.visible, "con enemigos, los botones se apartan")
	var foes := get_tree().get_nodes_in_group("enemies")
	for e in foes:
		e.set_physics_process(false)
	foes[0].global_position = player.global_position + Vector2(-40, 0)
	player.target = foes[0]
	var before: int = foes[0].health
	player.crit_chance = 0.0
	player._attack()
	check(foes[0].health == before - player.attack_damage, "sin critico, el daño es el de la espada")
	check(_last_number(main) == str(player.attack_damage), "y sale su numero")
	check(Engine.time_scale < 0.1, "el golpe se detiene un instante")
	await wait(0.03)
	check(Engine.time_scale < 0.1, "y sigue detenido unos fotogramas despues")
	# Golpe dado desde la fisica, como el de un enemigo al jugador.
	await wait(0.3)
	await get_tree().physics_frame
	var began := Time.get_ticks_msec()
	main.impact.stop(0.1)
	while Engine.time_scale < 0.1:
		await get_tree().process_frame
	check(Time.get_ticks_msec() - began >= 70, "la pausa dura lo que se pide (%d ms)" % (Time.get_ticks_msec() - began))
	foes[0].take_damage(1, Vector2.LEFT)
	await wait(0.03)
	foes[0].take_damage(1, Vector2.LEFT)
	await wait(0.3)
	check(Engine.time_scale == 1.0, "dos golpes seguidos y el tiempo vuelve a 1")
	await wait(0.7)
	check(main.camera.offset == Vector2.ZERO, "la camara vuelve a su sitio")
	check(foes[0].sprite.material.get_shader_parameter("white") == 0.0, "el enemigo deja de estar en blanco")

	foes[1].take_damage(1, Vector2.LEFT)
	get_tree().paused = true
	await wait(0.3)
	check(Engine.time_scale == 1.0, "abrir un menu en plena pausa no deja el juego lento")
	get_tree().paused = false
	foes[2].take_damage(9999, Vector2.LEFT)
	check(not foes[2].alive, "el golpe mortal mata")
	main._enter_room("colina", Vector2(800, 600))
	check(Engine.time_scale == 1.0 and main.camera.zoom == Vector2.ONE, "al salir en pleno golpe no queda nada de la sala anterior")
	await wait(0.2)
	check(main.camera.offset == Vector2.ZERO, "sin restos de sacudida en la sala siguiente")
	player.health = 40
	main._enter_room("trincheras", Vector2(1880, 455))
	check(main.hud._marker._shown == 40, "la vida perdida en otra sala no se pinta como un golpe nuevo")
	_crits(main, player)
	await wait(0.3)  # que acabe la pausa del golpe
	await _stars(main, player)
	await _streak(main, player)
	main.impact.stop(1.0)
	main.queue_free()
	await wait(0.1)
	check(Engine.time_scale == 1.0, "cambiar de escena en plena pausa devuelve el tiempo")
	print("MUESTRA CHECK OK" if failed == 0 else "MUESTRA CHECK: %d FALLOS" % failed)
	get_tree().quit(failed)


func _last_number(main) -> String:
	var texts: Array = main.find_children("Texto", "Label", true, false).filter(func(l) -> bool: return l.get_parent().has_method("show_hit"))
	return "" if texts.is_empty() else texts[-1].text


func _crits(main, player) -> void:
	var foe = get_tree().get_nodes_in_group("enemies").filter(func(e) -> bool: return e.alive)[0]
	foe.set_physics_process(false)
	foe.global_position = player.global_position + Vector2(-40, 0)
	player.crit_chance = 1.0
	foe.max_health = 99999
	foe.health = 99999
	player._hit_enemies(Vector2.LEFT)
	var strong := roundi(player.attack_damage * player.crit_multiplier)
	check(99999 - foe.health == strong and strong > player.attack_damage, "un critico quita mas vida (%d)" % strong)
	check(_last_number(main) == "%d!" % strong, "y su numero lo avisa")
	player.crit_chance = 0.2
	var crits := 0
	for i in 400:
		var had: int = foe.health
		player._hit_enemies(Vector2.LEFT)
		crits += int(had - foe.health == strong)
	check(crits > 40 and crits < 130, "salen de vez en cuando (%d de 400)" % crits)
	foe.health = 1
	player._hit_enemies(Vector2.LEFT)
	check(not foe.alive and _last_number(main) != "", "el golpe mortal tambien enseña su numero")


func _stars(main, player) -> void:
	player.set_weapon("shuriken")
	player.stars = 1
	player._attack_cd = 0.0
	player._attack()
	check(player.stars == 0, "lanzar gasta un shuriken")
	await wait(0.2)
	var flying := get_tree().get_nodes_in_group("projectiles").size()
	player._attack_cd = 0.0
	player._attack()
	await wait(0.2)
	check(player.stars == 0 and get_tree().get_nodes_in_group("projectiles").size() <= flying, "sin shuriken no se lanza nada")
	var foe = get_tree().get_nodes_in_group("enemies").filter(func(e) -> bool: return e.alive)[0]
	foe.set_physics_process(false)
	foe.global_position = player.global_position + Vector2(-40, 0)
	player.target = foe
	player.set_weapon("sword")
	player._attack_cd = 0.0
	player._attack()
	check(player.stars >= 1, "un golpe de espada devuelve un shuriken")
	await wait(0.3)
	player.stars = 0
	player._star_time = 0.0
	await wait(player.STAR_REFILL + 0.4)
	check(player.stars == 1, "y con el tiempo vuelven solos")


func _streak(main, player) -> void:
	main.hud.racha.lose()
	var before: int = main.coins
	for i in 4:
		main.hud.racha.add()
	main.hud.racha.cash()
	check(main.coins == before + 4 and main.hud.racha.count == 0, "una racha de cuatro paga cuatro monedas")
	for i in 4:
		main.hud.racha.add()
	player._invuln = 0.0
	player.take_damage(1, player.global_position + Vector2(10, 0))
	main.hud.racha.cash()
	check(main.coins == before + 4, "si te dan, la racha se pierde")
