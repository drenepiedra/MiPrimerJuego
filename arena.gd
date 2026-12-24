extends RefCounted

# Tamaño de la sala en la que se juega. La torre usa siempre 1280x720; las salas
# del mundo pueden ser mayores (ver overworld.gd).

const TOWER_SIZE := Vector2(1280, 720)

static var size := TOWER_SIZE


# La sala sin sus bordes.
static func inner(left: float, top: float, right: float, bottom: float) -> Rect2:
	return Rect2(left, top, size.x - left - right, size.y - top - bottom)


# Donde puede estar un personaje: por dentro de los muros.
static func keep_inside(pos: Vector2) -> Vector2:
	return pos.clamp(Vector2(62, 62), size - Vector2(62, 62))
