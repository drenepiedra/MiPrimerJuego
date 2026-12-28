extends Node

# Prueba de la sala de muestra: la pausa del golpe siempre acaba, la camara vuelve
# a su sitio, y fuera de la sala no queda nada encendido.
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
	check(main.impact.active == null, "en la aldea no hay golpes nuevos")
	check(main.hud.floor_label.visible and not main.hud._compact.visible, "en la aldea, el marcador de siempre")

	main._enter_room("trincheras", Vector2(1880, 455))
	await wait(0.1)
	check(main.impact.active == main.impact, "en las trincheras, encendidos")
	check(main.hud._compact.visible and not main.hud.floor_label.visible and not main.hud._bar.visible, "marcador recogido")
	var foes := get_tree().get_nodes_in_group("enemies")
	for e in foes:
		e.set_physics_process(false)
	foes[0].global_position = player.global_position + Vector2(-40, 0)
	player.target = foes[0]
	var before: int = foes[0].health
	player._attack()
	check(foes[0].health == before - player.attack_damage, "el daño no cambia")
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
	check(Engine.time_scale == 1.0 and main.impact.active == null, "al salir en pleno golpe todo queda apagado")
	check(main.hud.floor_label.visible and main.hud._bar.visible and player.sprite.material == null, "y vuelve el marcador de siempre")
	await wait(0.2)
	check(main.camera.offset == Vector2.ZERO, "sin restos de sacudida en la sala siguiente")
	player.health = 40
	main._enter_room("trincheras", Vector2(1880, 455))
	check(main.hud._compact._shown == 40, "la vida perdida en otra sala no se pinta como un golpe nuevo")
	main.impact.stop(1.0)
	main.queue_free()
	await wait(0.1)
	check(Engine.time_scale == 1.0, "cambiar de escena en plena pausa devuelve el tiempo")
	print("MUESTRA CHECK OK" if failed == 0 else "MUESTRA CHECK: %d FALLOS" % failed)
	get_tree().quit(failed)
