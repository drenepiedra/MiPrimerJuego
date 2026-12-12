extends Node

# Comprueba guardar y continuar partida. Ejecutar:
# godot --headless --path . res://tests/save_check.tscn


func _ready() -> void:
	GameState.save_path = "user://test_save.json"
	GameState.save_enabled = true
	GameState.delete_save()
	GameState.write_save({"floor": 3, "coins": 12, "health": 80, "max_health": 100})
	GameState.start_mode = "continue"

	var main = load("res://main.tscn").instantiate()
	add_child(main)
	await get_tree().process_frame
	await get_tree().process_frame

	var player = get_tree().get_first_node_in_group("player")
	print("SAVE TEST: piso=%d monedas=%d vida=%d/%d" % [
		main.floor_number, main.coins, player.health, player.max_health
	])
	var ok: bool = main.floor_number == 3 and main.coins == 12 \
		and player.health == 80 and player.max_health == 100

	GameState.delete_save()
	print("SAVE TEST ", "OK" if ok else "FAIL")
	get_tree().quit()
