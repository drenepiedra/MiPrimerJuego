extends Node

# Capturas del mapa en varios momentos de la partida, en user://mapa_*.png.
# Ejecutar sin --headless: godot --path . res://tests/map_shot.tscn

const MapScreen := preload("res://interfaz/map_screen.gd")
const Rooms := preload("res://mundo/datos/rooms.gd")


func _ready() -> void:
	var all: Array = Rooms.ROOMS.keys()
	var moments := {
		"inicio": [{"visited": ["aldea"], "flags": {}, "lost": {}}, "aldea", Vector2(0.4, 0.6)],
		"camino": [{"visited": ["aldea", "puerta", "trincheras", "colina"], "flags": {}, "lost": {"room": "colina"}}, "trincheras", Vector2(0.5, 0.5)],
		"casi": [{"visited": all.filter(func(id: String) -> bool: return id != "tumba"), "flags": {}, "lost": {}}, "estandarte", Vector2(0.6, 0.8)],
		"todo": [{"visited": all, "flags": {"muro_roto": true, "portaestandarte": true}, "lost": {"room": "pozo"}}, "santuario", Vector2(0.4, 0.8)],
	}
	for key in moments:
		var map := MapScreen.new()
		add_child(map)
		map.open(moments[key][0], moments[key][1], moments[key][2])
		await get_tree().create_timer(0.5).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("user://mapa_%s.png" % key)
		map.close()
	print("MAP SHOT OK")
	get_tree().quit()
