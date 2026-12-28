extends Node

# Prueba de la tropa del Campo: cada uno ataca, hace daño y cae; el ronin desvia
# un shuriken de cada tres. Guarda capturas en user://campo_<tipo>.png si hay pantalla.
# Ejecutar: godot --headless --path . res://tests/field_check.tscn

const CASES := {
	"ashigaru": [100.0, "thrust"], "arquero": [260.0, "recover"], "mastin": [140.0, "bite"], "ronin": [130.0, "slash2"],
}


func _ready() -> void:
	GameState.save_enabled = false
	var main = load("res://mundo/overworld.tscn").instantiate()
	add_child(main)
	await get_tree().create_timer(0.3).timeout
	for d in main.get_children():
		if d.has_method("advance"):
			get_tree().paused = false
			d.queue_free()
	main._enter_room("santuario", Vector2(420, 420))
	await get_tree().create_timer(0.2).timeout
	var player = main.player
	player.max_health = 100000
	var failed := 0
	for kind in CASES:
		get_tree().call_group("projectiles", "queue_free")
		player.global_position = Vector2(420, 400)
		player.health = 100000
		player._invuln = 0.0
		var foe = main._spawn_foe(main.FIELD_ENEMY, kind, player.global_position + Vector2(CASES[kind][0], 0))
		foe._attack_cd = 0.1
		var seen := {}
		var shot := false
		for i in 70:
			await get_tree().create_timer(0.04).timeout
			seen[foe._bstate] = true
			if not shot and foe._bstate == CASES[kind][1] and DisplayServer.get_name() != "headless":
				shot = true
				await RenderingServer.frame_post_draw
				get_viewport().get_texture().get_image().save_png("user://campo_%s.png" % kind)
			if seen.has(CASES[kind][1]) and player.health < 100000:
				break
		var ok: bool = seen.has(CASES[kind][1]) and player.health < 100000
		if kind == "ronin":
			foe._bstate = "chase"
			foe._shots_taken = 0
			ok = ok and [foe.try_block_shot(), foe.try_block_shot(), foe.try_block_shot()] == [false, false, true]
		foe.take_damage(9999, Vector2.ZERO)
		await get_tree().create_timer(1.0).timeout
		ok = ok and not is_instance_valid(foe)
		print("%s %s: %s" % ["ok   " if ok else "FALLA", kind, seen.keys()])
		failed += 0 if ok else 1
	print("FIELD CHECK ", "OK" if failed == 0 else "FAIL")
	get_tree().quit(failed)
