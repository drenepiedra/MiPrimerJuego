extends Node

# Comprueba guardar y continuar partida (incluidas las mejoras).
# Ejecutar: godot --headless --path . res://tests/save_check.tscn


func _ready() -> void:
	GameState.save_path = "user://test_save.json"
	GameState.save_enabled = true
	GameState.delete_save()
	GameState.write_save({
		"floor": 3,
		"coins": 12,
		"health": 110,
		"upgrades": {"vitality": 1, "damage": 1, "bolt": 2},
		"items": {"potion": 3},
	})
	GameState.start_mode = "continue"

	var main = load("res://torre/main.tscn").instantiate()
	add_child(main)
	await get_tree().process_frame
	await get_tree().process_frame

	var player = get_tree().get_first_node_in_group("player")
	print("SAVE TEST: piso=%d monedas=%d vida=%d/%d daño=%d" % [
		main.floor_number, main.coins, player.health, player.max_health, player.attack_damage
	])
	var ok: bool = main.floor_number == 3 and main.coins == 12 \
		and player.health == 110 and player.max_health == 120 and player.attack_damage == 40 \
		and player.powers.level("bolt") == 2 and player.item_count("potion") == 3

	GameState.delete_save()
	print("SAVE TEST ", "OK" if ok else "FAIL")
	get_tree().quit()
