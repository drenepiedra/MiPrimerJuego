extends RefCounted

# Hojas de efectos. Lo escribe tools/export_fx.mjs: no editar a mano.

const SHEETS := {
	"hit": {"tex": preload("res://assets/fx/hit.png"), "cell": Vector2(108,65), "pivot": Vector2(21,35), "frames": 15, "cols": 15, "fps": 30.0, "loop": false},
	"hurt": {"tex": preload("res://assets/fx/hurt.png"), "cell": Vector2(108,65), "pivot": Vector2(21,35), "frames": 15, "cols": 15, "fps": 30.0, "loop": false},
	"zap": {"tex": preload("res://assets/fx/zap.png"), "cell": Vector2(110,72), "pivot": Vector2(74,36), "frames": 17, "cols": 17, "fps": 24.0, "loop": false},
	"poof": {"tex": preload("res://assets/fx/poof.png"), "cell": Vector2(81,78), "pivot": Vector2(37,62), "frames": 20, "cols": 20, "fps": 20.0, "loop": false},
	"orb_pink": {"tex": preload("res://assets/fx/orb_pink.png"), "cell": Vector2(102,49), "pivot": Vector2(81,23), "frames": 12, "cols": 12, "fps": 15.0, "loop": true},
	"orb_violet": {"tex": preload("res://assets/fx/orb_violet.png"), "cell": Vector2(103,49), "pivot": Vector2(82,23), "frames": 12, "cols": 12, "fps": 15.0, "loop": true},
	"orb_green": {"tex": preload("res://assets/fx/orb_green.png"), "cell": Vector2(100,48), "pivot": Vector2(81,22), "frames": 12, "cols": 12, "fps": 15.0, "loop": true},
	"orb_blue": {"tex": preload("res://assets/fx/orb_blue.png"), "cell": Vector2(104,50), "pivot": Vector2(82,24), "frames": 12, "cols": 12, "fps": 15.0, "loop": true},
	"orb_pink_pop": {"tex": preload("res://assets/fx/orb_pink_pop.png"), "cell": Vector2(108,65), "pivot": Vector2(21,35), "frames": 15, "cols": 15, "fps": 30.0, "loop": false},
	"orb_violet_pop": {"tex": preload("res://assets/fx/orb_violet_pop.png"), "cell": Vector2(108,65), "pivot": Vector2(21,35), "frames": 15, "cols": 15, "fps": 30.0, "loop": false},
	"orb_green_pop": {"tex": preload("res://assets/fx/orb_green_pop.png"), "cell": Vector2(108,65), "pivot": Vector2(21,35), "frames": 15, "cols": 15, "fps": 30.0, "loop": false},
	"orb_blue_pop": {"tex": preload("res://assets/fx/orb_blue_pop.png"), "cell": Vector2(108,65), "pivot": Vector2(21,35), "frames": 15, "cols": 15, "fps": 30.0, "loop": false},
	"thrust": {"tex": preload("res://assets/fx/thrust.png"), "cell": Vector2(158,58), "pivot": Vector2(8,29), "frames": 15, "cols": 12, "fps": 30.0, "loop": false},
	"sweep": {"tex": preload("res://assets/fx/sweep.png"), "cell": Vector2(241,96), "pivot": Vector2(104,63), "frames": 21, "cols": 8, "fps": 30.0, "loop": false},
	"dagger": {"tex": preload("res://assets/fx/dagger.png"), "cell": Vector2(116,87), "pivot": Vector2(46,51), "frames": 14, "cols": 14, "fps": 30.0, "loop": false},
	"acid": {"tex": preload("res://assets/fx/acid.png"), "cell": Vector2(110,64), "pivot": Vector2(54,42), "frames": 29, "cols": 18, "fps": 24.0, "loop": false},
	"charge": {"tex": preload("res://assets/fx/charge.png"), "cell": Vector2(104,85), "pivot": Vector2(45,75), "frames": 24, "cols": 19, "fps": 15.0, "loop": true},
	"vortex": {"tex": preload("res://assets/fx/vortex.png"), "cell": Vector2(116,70), "pivot": Vector2(58,35), "frames": 45, "cols": 17, "fps": 15.0, "loop": true},
	"crystal_ring": {"tex": preload("res://assets/fx/crystal_ring.png"), "cell": Vector2(253,118), "pivot": Vector2(126,88), "frames": 38, "cols": 8, "fps": 50.0, "loop": false},
	"crystal": {"tex": preload("res://assets/fx/crystal.png"), "cell": Vector2(242,154), "pivot": Vector2(115,124), "frames": 35, "cols": 8, "fps": 46.0, "loop": false},
	"portal": {"tex": preload("res://assets/fx/portal.png"), "cell": Vector2(117,115), "pivot": Vector2(59,95), "frames": 36, "cols": 17, "fps": 15.0, "loop": true},
	"portal_big": {"tex": preload("res://assets/fx/portal_big.png"), "cell": Vector2(224,223), "pivot": Vector2(112,176), "frames": 36, "cols": 9, "fps": 15.0, "loop": true},
	"light_cut": {"tex": preload("res://assets/fx/light_cut.png"), "cell": Vector2(210,58), "pivot": Vector2(8,29), "frames": 15, "cols": 9, "fps": 30.0, "loop": false},
	"nova": {"tex": preload("res://assets/fx/nova.png"), "cell": Vector2(196,103), "pivot": Vector2(98,62), "frames": 40, "cols": 10, "fps": 24.0, "loop": false},
	"ice_spike": {"tex": preload("res://assets/fx/ice_spike.png"), "cell": Vector2(240,154), "pivot": Vector2(113,124), "frames": 35, "cols": 8, "fps": 30.0, "loop": false},
	"shield": {"tex": preload("res://assets/fx/shield.png"), "cell": Vector2(142,144), "pivot": Vector2(71,124), "frames": 45, "cols": 14, "fps": 15.0, "loop": true},
}
