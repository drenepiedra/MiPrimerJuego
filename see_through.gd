class_name SeeThrough
extends Node

# Hace que un dibujo se aclare mientras tapa al jugador, y vuelva a verse entero
# cuando deja de taparlo. Vale para cualquier Sprite2D de cualquier escena:
#
#   SeeThrough.attach(sprite)
#   SeeThrough.attach(sprite, self)  # si quien se ordena por altura es otro nodo
#
# El mundo lo pone solo en todo lo que sale de PROPS (overworld.gd). Mira el
# dibujo y no su recuadro: pasar junto a una bandera sin que tape no la aclara.
# Usa self_modulate, asi que la luz y el humo que cuelgan del dibujo no cambian.

const FADED := 0.45
const FADE_RATE := 3.0  # opacidad por segundo
# Puntos del cuerpo del jugador que se miran, respecto a su origen.
const BODY_X := [-12, -6, 0, 6, 12]
const BODY_Y := [-32, -19, -6, 7, 20]
const BODY := Rect2(-12, -32, 24, 52)
const MIN_COVERED := 4  # de 25: basta un poste delante, no el borde de una tela

static var _masks := {}  # silueta de cada fotograma, compartida entre copias

var _sprite: Sprite2D
var _sorter: Node2D
var _mask: BitMap  # la del dibujo al empezar: si siguiera a la tela que ondea, parpadearia


static func attach(sprite: Sprite2D, sorter: Node2D = null) -> void:
	var node := SeeThrough.new()
	node._sprite = sprite
	node._sorter = sorter if sorter else sprite
	node._mask = _mask_of(sprite)
	sprite.add_child(node)


static func _mask_of(sprite: Sprite2D) -> BitMap:
	var key := "%d#%dx%d#%d" % [sprite.texture.get_rid().get_id(), sprite.hframes, sprite.vframes, sprite.frame]
	if not _masks.has(key):
		var image := sprite.texture.get_image()
		if image.is_compressed():
			image.decompress()
		var cell := Vector2i(image.get_width() / sprite.hframes, image.get_height() / sprite.vframes)
		var mask := BitMap.new()
		mask.create_from_image_alpha(image.get_region(Rect2i(sprite.frame_coords * cell, cell)), 0.3)
		_masks[key] = mask
	return _masks[key]


func _process(delta: float) -> void:
	var player := get_tree().get_first_node_in_group("player") as Node2D
	var goal := FADED if player and covers(player.global_position) else 1.0
	if _sprite.self_modulate.a != goal:
		_sprite.self_modulate.a = move_toward(_sprite.self_modulate.a, goal, delta * FADE_RATE)


# Si tapa a un personaje que este en ese punto.
func covers(at: Vector2) -> bool:
	if not _sprite.is_visible_in_tree() or at.y >= _sorter.global_position.y:
		return false
	var rect := _sprite.get_rect()
	var to_local := _sprite.global_transform.affine_inverse()
	if not rect.intersects(to_local * Rect2(at + BODY.position, BODY.size)):
		return false
	var size := _mask.get_size()
	var covered := 0
	for y in BODY_Y:
		for x in BODY_X:
			var p := Vector2i((to_local * (at + Vector2(x, y)) - rect.position).floor())
			if p.x < 0 or p.y < 0 or p.x >= size.x or p.y >= size.y:
				continue
			if _sprite.flip_h:
				p.x = size.x - 1 - p.x
			if _mask.get_bitv(p):
				covered += 1
	return covered >= MIN_COVERED
