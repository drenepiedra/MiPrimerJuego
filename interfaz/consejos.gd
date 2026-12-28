@tool
extends Control

# Enseña cada tecla en el momento en que hace falta, y deja de salir en cuanto se
# usa una vez. Lo aprendido va en la partida (world_data["consejos"]).

const FONT := preload("res://assets/fonts/alagard.ttf")
const INK := Color8(10, 8, 24)
const CAP := Color8(232, 238, 255)
const LINGER := 9.0  # los que no piden ninguna tecla se dan por leidos
# id: [teclado, mando, texto]. Salen por este orden si se cumple su momento.
const TIPS := {
	"mover": ["W A S D", "STICK", "Muévete"],
	"atacar": ["CLIC", "A", "Golpea con la espada"],
	"dash": ["SHIFT", "L3", "Esquiva con un impulso"],
	"pocion": ["R", "R3", "Bebe una poción"],
	"recarga": ["", "", "Golpea con la espada para recuperar shuriken"],
	"arma": ["Q", "X", "Cambia entre espada y shuriken"],
	"garfio": ["ESPACIO", "RB", "Lánzate a un poste con el Garfio"],
	"tienda": ["T", "Y", "Gasta tus monedas en la tienda"],
	"mapa": ["M", "BACK", "Mira el mapa"],
}

var showing := ""

var _main = null
var _player = null
var _hud = null
var _alpha := 0.0
var _time := 0.0
var _moved := 0.0


func setup(main, player, hud) -> void:
	_main = main
	_player = player
	_hud = hud
	player.weapon_changed.connect(func(_weapon: String) -> void: learn("arma"))
	player.star_recovered.connect(func() -> void:
		if showing == "recarga":
			learn("recarga"))


func knows(id: String) -> bool:
	return id in _main.world_data.get("consejos", [])


func learn(id: String) -> void:
	if not _main.world_data.has("consejos"):
		_main.world_data["consejos"] = []
	if not knows(id):
		_main.world_data["consejos"].append(id)


func _wanted(id: String) -> bool:
	var fighting: bool = not _hud.calm
	match id:
		"mover":
			return true
		"atacar":
			return fighting and _player.weapon == "sword"
		"dash":
			return fighting and knows("atacar")
		"pocion":
			return _player.item_count("potion") > 0 and _player.health < _player.max_health * 0.55
		"recarga":
			return fighting and _player.stars <= 1
		"arma":
			return fighting and knows("dash")
		"garfio":
			return _main.has_method("hook_ready") and _main.hook_ready()
		"tienda":
			return not fighting and _main.coins >= 8
		"mapa":
			return not fighting and _main.has_method("open_map") and _main.world_data.get("visited", []).size() > 2
	return false


func _watch(delta: float) -> void:
	if _player.velocity.length() > 60.0:
		_moved += delta
	if _moved > 0.6:
		learn("mover")
	if _player._attack_timer > 0.0 and _player.weapon == "sword":
		learn("atacar")
	if _player._dash_timer > 0.0:
		learn("dash")
	if _main.shop_open:
		learn("tienda")


func _process(delta: float) -> void:
	if _player == null:
		return
	_watch(delta)
	var next := ""
	if not _player.dead and not _main.transitioning:
		for id in TIPS:
			if not knows(id) and _wanted(id):
				next = id
				break
	if next != showing and _alpha > 0.0:
		_alpha = maxf(0.0, _alpha - delta * 5.0)
	else:
		if next != showing:
			_time = 0.0
		showing = next
		_alpha = move_toward(_alpha, 1.0 if next != "" else 0.0, delta * 4.0)
	_time += delta
	if showing == "recarga" and _time > LINGER:
		learn("recarga")
	modulate.a = _alpha
	queue_redraw()


func _draw() -> void:
	var tip: Array = TIPS.get(showing, TIPS["dash"] if Engine.is_editor_hint() else [])
	if tip.is_empty():
		return
	var key: String = tip[1] if _player != null and _player._using_pad else tip[0]
	var plain := ThemeDB.fallback_font
	var cap := plain.get_string_size(key, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x + 18.0 if key != "" else 0.0
	var text := FONT.get_string_size(tip[2], HORIZONTAL_ALIGNMENT_LEFT, -1, 22).x
	var gap := 12.0 if key != "" else 0.0
	var x := 16.0
	draw_rect(Rect2(x - 16.0, 0, cap + gap + text + 32.0, 40.0), Color(INK, 0.78))
	draw_rect(Rect2(x - 16.0, 38.0, cap + gap + text + 32.0, 2.0), Color(0.45, 0.98, 0.92, 0.8))
	if key != "":
		var press := 2.0 if fmod(_time, 1.0) > 0.75 else 0.0
		draw_rect(Rect2(x, 8.0, cap, 25.0), Color(0.42, 0.46, 0.62))
		draw_rect(Rect2(x, 6.0 + press, cap, 23.0), CAP)
		draw_string(plain, Vector2(x + 9.0, 23.0 + press), key, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, INK)
	draw_string(FONT, Vector2(x + cap + gap, 27.0), tip[2], HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color(0.94, 0.95, 1.0))
