extends RefCounted

# Hojas de los enemigos y jefes de las zonas nuevas: celda y, por animacion,
# [primer fotograma, ultimo, por segundo, en bucle]. Siempre 8 columnas.
# Las dibujan make_zone_enemies.gd y make_zone_bosses.gd, y build_zone_frames.gd
# las convierte en assets/generated/<nombre>_frames.tres.

const COLS := 8
const DIR := "res://assets/enemies/zonas/"
const SHEETS := {
	"arana": {"cell": Vector2i(120, 80), "anims": {
		"idle": [0, 3, 6.0, true], "walk": [4, 11, 16.0, true], "windup": [12, 13, 7.0, false], "leap": [14, 15, 7.0, false],
		"hit": [16, 16, 8.0, false], "dead": [17, 22, 11.0, false]}},
	"marioneta": {"cell": Vector2i(168, 152), "anims": {
		"idle": [0, 5, 7.0, true], "walk": [6, 11, 9.0, true], "windup": [12, 14, 7.0, false], "spin": [15, 20, 18.0, true],
		"hit": [21, 21, 8.0, false], "dead": [22, 28, 12.0, false]}},
	"ascua": {"cell": Vector2i(88, 96), "anims": {
		"idle": [0, 5, 10.0, true], "walk": [6, 13, 15.0, true], "windup": [14, 19, 8.0, false],
		"hit": [20, 20, 8.0, false], "dead": [21, 25, 10.0, false]}},
	"herrero": {"cell": Vector2i(232, 184), "anims": {
		"idle": [0, 5, 6.0, true], "walk": [6, 13, 9.0, true], "windup": [14, 17, 6.0, false], "smash": [18, 20, 12.0, false],
		"hit": [21, 21, 8.0, false], "dead": [22, 28, 12.0, false]}},
	"yuki": {"cell": Vector2i(112, 112), "anims": {
		"fly": [0, 7, 9.0, true], "windup": [8, 10, 5.0, false], "cast": [11, 12, 8.0, false],
		"hit": [13, 13, 8.0, false], "dead": [14, 19, 11.0, false]}},
	"guardia": {"cell": Vector2i(216, 160), "anims": {
		"idle": [0, 5, 6.0, true], "walk": [6, 13, 10.0, true], "windup": [14, 16, 6.0, false], "slash": [17, 19, 12.0, false],
		"hit": [20, 20, 8.0, false], "dead": [21, 27, 12.0, false]}},
	"madre_seda": {"cell": Vector2i(352, 288), "anims": {
		"idle": [0, 5, 7.0, true], "walk": [6, 13, 13.0, true], "windup": [14, 16, 7.0, false], "stab": [17, 19, 12.0, false],
		"raise": [20, 23, 7.0, false], "throw": [24, 25, 8.0, false], "crouch": [26, 27, 5.0, false], "leap": [28, 29, 6.0, false],
		"hit": [30, 30, 8.0, false], "dead": [31, 38, 7.0, false]}},
	"maestro_yunque": {"cell": Vector2i(368, 304), "anims": {
		"idle": [0, 5, 6.0, true], "walk": [6, 13, 9.0, true], "windup": [14, 17, 6.0, false], "smash": [18, 20, 11.0, false],
		"pull": [21, 23, 7.0, false], "swing": [24, 26, 12.0, false], "roar": [27, 30, 6.0, false],
		"hit": [31, 31, 8.0, false], "dead": [32, 39, 7.0, false]}},
	"dama_nieve": {"cell": Vector2i(288, 280), "anims": {
		"idle": [0, 7, 8.0, true], "raise": [8, 11, 7.0, false], "blow": [12, 15, 7.0, false], "sweep": [16, 18, 11.0, false],
		"vanish": [19, 22, 12.0, false], "appear": [23, 26, 12.0, false],
		"hit": [27, 27, 8.0, false], "dead": [28, 35, 7.0, false]}},
}
