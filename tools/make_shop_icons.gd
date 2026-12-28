extends SceneTree

# Iconos pixel art de la tienda y de los botones circulares.
#  - assets/ui/shop_icons.png: tira de iconos de 16x16 (orden: catalog.gd -> ICONS)
#  - assets/ui/circle_buttons.png: 4 discos de 26x26 (normal, resaltado, bloqueado, dorado)
# Ejecutar: godot --headless --path . --script res://tools/make_shop_icons.gd

const Catalog := preload("res://interfaz/catalog.gd")
const OUTLINE := Color8(18, 14, 30)
const DISC := 26

const PALETTE := {
	"w": Color8(246, 248, 255), "l": Color8(195, 203, 220), "g": Color8(133, 144, 168), "d": Color8(78, 86, 112),
	"r": Color8(226, 58, 74), "R": Color8(148, 32, 58), "p": Color8(255, 150, 158),
	"o": Color8(255, 134, 40), "y": Color8(255, 218, 78), "Y": Color8(204, 140, 32),
	"b": Color8(158, 94, 54), "B": Color8(98, 56, 38), "t": Color8(216, 156, 94),
	"c": Color8(104, 236, 244), "C": Color8(44, 156, 200), "k": Color8(34, 92, 150),
	"v": Color8(170, 98, 242), "V": Color8(102, 52, 170),
}

# Cada dibujo mide 14x14; el contorno oscuro se añade solo.
const ART := {
	"shop": [
		"....tb..bt....",
		"....tbttbt....",
		".....tbbt.....",
		"....yyyyyY....",
		".....tbbB.....",
		"....ttbbbB....",
		"...ttbyybbB...",
		"..ttbyyyYbbB..",
		"..tbbywyYbbB..",
		"..tbbyyyYbbB..",
		"..tbbyyYYbbB..",
		"..tbbbYYbbBB..",
		"...bbbbbbBB...",
		"....BBBBBB....",
	],
	"sword": [
		"..........wwl.",
		".........wwlg.",
		"........wwlg..",
		".......wwlg...",
		"......wwlg....",
		".....wwlg.....",
		".Y..wwlg......",
		".yYwwlg.......",
		"..yYlg........",
		"..ByYY........",
		".bB.yYY.......",
		"bB............",
		"yB............",
		"..............",
	],
	"shuriken": [
		"......w.......",
		"......wl......",
		".....wwl......",
		".....wwlg.....",
		".....wllg.....",
		"..dgglddglww..",
		"wwlllddddlwww.",
		".wwwlddddlllgg",
		"..wwlgddlggd..",
		".....gllw.....",
		".....glww.....",
		"......lww.....",
		"......lw......",
		".......w......",
	],
	"potion": [
		".....bttb.....",
		".....bbbB.....",
		"....wllllg....",
		".....l..g.....",
		".....l..g.....",
		"....l....g....",
		"...l.pp...g...",
		"..lrprrrrrrg..",
		"..lpwrrrrrRg..",
		"..lpwrrrrrRg..",
		"..lrprrrrRRg..",
		"..lrrrrrRRRg..",
		"...lrrRRRRg...",
		"....gggggg....",
	],
	"phoenix": [
		"..........yy..",
		"........yywy..",
		".......yywyo..",
		".....oyywyyo..",
		"....ooywyyo...",
		"...rooyyyoo...",
		"...rooyyoo....",
		"..rrooyooor...",
		"..rroyooor....",
		"..rrooorr.....",
		"...rorrr......",
		"...Yrr........",
		"..Y...........",
		".Y............",
	],
	"nova": [
		"......o.......",
		".....oo....r..",
		"..r..ooo......",
		".....oyoo.....",
		"....ooyyoo....",
		"...rooyyyoo...",
		"..roooyyyoor..",
		"..rooyywyyor..",
		"..rooywwwyor..",
		"..rooywwwyor..",
		"..rrooywwyor..",
		"...rroyyyor...",
		"....rroorr....",
		".....rrrr.....",
	],
	"ice": [
		"......cc......",
		"..c.c.cc.c.c..",
		"...cc.cw.cc...",
		"..cccCccCccc..",
		".....CwwC.....",
		".c.C.cwwc.C.c.",
		"cccccwwwwccccc",
		"cccccwwwwccccc",
		".c.C.cwwc.C.c.",
		".....CwwC.....",
		"..cccCccCccc..",
		"...cc.wc.cc...",
		"..c.c.cc.c.c..",
		"......cc......",
	],
	"shield": [
		"..............",
		".yyyyyyyyyyyY.",
		".yccccwCCCCkY.",
		".ycccwwwCCCkY.",
		".yccccwCCCCkY.",
		".yccccwCCCCkY.",
		".ywwwwwwwwwwY.",
		".yCCCCwCCCkkY.",
		"..yCCCwCCkkY..",
		"..yCCCwCCkkY..",
		"...yCCwCkkY...",
		"....yCwkkY....",
		".....yYYY.....",
		"......YY......",
	],
	"bolt": [
		"........yyy...",
		".......yyyo...",
		"......yywo....",
		".....yywo.....",
		"....yywo......",
		"...yywyyyyy...",
		"...yywwwyyo...",
		"...ooyywyo....",
		".....yywo.....",
		".....ywo......",
		"....ywo.......",
		"....yo........",
		"...yo.........",
		"...o..........",
	],
	"vitality": [
		"..............",
		"..rrr...rrr...",
		".rpprr.rrrrR..",
		"rpwprrrrrrrRR.",
		"rpprrrrrrrrRR.",
		"rprrrrwwrrrRR.",
		"rrrrrrwwrrrRR.",
		".rrrwwwwwwRR..",
		"..rrwwwwwwR...",
		"...rrrwwRR....",
		"....rrwwR.....",
		".....rRR......",
		"......R.......",
		"..............",
	],
	"damage": [
		"......w.......",
		".....wwl......",
		".....wwl...y..",
		".r...wwl..yyy.",
		"rrr..wwl...y..",
		".r...wwl......",
		".....wwl......",
		".....wwl......",
		".....wwl......",
		"..yyyyyYYYY...",
		"..y..bbB..Y...",
		".....bbB......",
		".....bbB......",
		".....yYY......",
	],
	"speed": [
		"..............",
		"....tttttt....",
		"....bbbbbB....",
		"w...tbbbbB....",
		"ww..tbbbbB....",
		"lww.tbbbbB....",
		".lwwtbbbbB....",
		"..lwtbbbbB....",
		"....tbbbbbb...",
		"....tbbbbbbbb.",
		"....tbbbbbbbbB",
		"....bbbbbbbbBB",
		"....yyyyyyyyyY",
		"....YY..YYYYYY",
	],
	"range": [
		".cc........www",
		".c........wwl.",
		".c.......wwl..",
		"........wwl...",
		".......wwl....",
		"......wwl.....",
		".....wwl......",
		"..y.wwl.......",
		"..yywl........",
		"...yy.......c.",
		"..bBYy......c.",
		".bB........cc.",
		"bB............",
		"y.............",
	],
	"fury": [
		"...tt.tt......",
		"..tbbtbbtt....",
		"..tbbtbbtbb...",
		"..tbbtbbtbbt..",
		"..tbbtbbtbbtb.",
		"..tbbbbbbbbtb.",
		"tt.tbbbbbbbbb.",
		"tbbtbbbbbbbbB.",
		".tbbbbbbbbbB..",
		"..tbbbbbbbbB..",
		"...tbbbbbbB...",
		"...rrrrrrrR...",
		"...yyyyyyyY...",
		"...rrrrrrrR...",
	],
	"stars": [
		"....w.........",
		"....wl........",
		"..gwllww......",
		"wwwlddlgg.....",
		".gglddllwww...",
		"...wwllg......",
		".....lw....v..",
		"......w...vv..",
		"..........vvw.",
		".......vvwVVvv",
		"......vvvVVwv.",
		"........wvv...",
		"........vv....",
		"........v.....",
	],
	"armor": [
		"..ll.....ll...",
		".lwwl...lllg..",
		"lwwlllllllllg.",
		"lwllllwlllggg.",
		"gg.lllwllgg.d.",
		"...lwwwwwlg...",
		"...lllwllgg...",
		"...lllwllgg...",
		"...yyyyyyYY...",
		"...lllwlggg...",
		"...llllgggd...",
		"...lllgggdd...",
		"....lgggdd....",
		"..............",
	],
	"magnet": [
		"..............",
		".www......lll.",
		".www......lll.",
		".rpr......rrR.",
		".rpr......rrR.",
		".rpr......rrR.",
		".rpr..yy..rrR.",
		".rpr.ywyY.rrR.",
		".rprr.yY.rrrR.",
		".rrprr..rrrRR.",
		"..rrprrrrrRR..",
		"...rrrrrrRR...",
		"....RRRRRR....",
		"..............",
	],
	"map": [
		"..............",
		".tw........wt.",
		"twwwt....twwwt",
		"twwwwtttwwwwwt",
		"twrwwwtwwwwwwt",
		"twrrwwtwwCCwwt",
		"twrwwwtwCCwwwt",
		"twBwwwtwwwwwwt",
		"twwBwwtwwwrwrt",
		"twwwBBtBBwwrwt",
		"twwwwwtwwBrwrt",
		"twwwttttwwwwwt",
		".ttt....tttwt.",
		"...........t..",
	],
	"hook": [
		".....llll.....",
		"....lg..gg....",
		"....lg..gg....",
		".....lggg.....",
		"......lg......",
		"......wl......",
		"......wl......",
		".w....wl....w.",
		"wwl...wl...wwl",
		".wl...wl...wl.",
		".wlg..wl..wlg.",
		"..wllgwlgwlg..",
		"...wlllllgg...",
		".....gggg.....",
	],
}


func _initialize() -> void:
	var icons := Image.create_empty(16 * Catalog.ICONS.size(), 16, false, Image.FORMAT_RGBA8)
	for i in Catalog.ICONS.size():
		_draw_icon(icons, i * 16, ART[Catalog.ICONS[i]])
	var err := icons.save_png("res://assets/ui/shop_icons.png")

	var discs := Image.create_empty(DISC * 4, DISC, false, Image.FORMAT_RGBA8)
	_draw_disc(discs, 0, Color8(112, 124, 140), Color8(34, 29, 54))
	_draw_disc(discs, 1, Color8(120, 250, 235), Color8(48, 58, 88))
	_draw_disc(discs, 2, Color8(62, 62, 78), Color8(24, 21, 36))
	_draw_disc(discs, 3, Color8(236, 180, 68), Color8(56, 38, 58))
	err += discs.save_png("res://assets/ui/circle_buttons.png")
	print("SHOP ICONS OK: ", err)
	quit()


func _draw_icon(img: Image, x0: int, rows: Array) -> void:
	var filled := {}
	for y in rows.size():
		for x in rows[y].length():
			var key: String = rows[y][x]
			if PALETTE.has(key):
				filled[Vector2i(x + 1, y + 1)] = PALETTE[key]
	for y in 16:
		for x in 16:
			var p := Vector2i(x, y)
			if filled.has(p):
				img.set_pixel(x0 + x, y, filled[p])
				continue
			for side in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
				if filled.has(p + side):
					img.set_pixel(x0 + x, y, OUTLINE)
					break


func _draw_disc(img: Image, index: int, border: Color, fill: Color) -> void:
	var center := (DISC - 1) * 0.5
	for y in DISC:
		for x in DISC:
			var d := Vector2(x - center, y - center).length()
			if d > 13.0:
				continue
			var color := fill
			if d > 12.0:
				color = OUTLINE
			elif d > 10.4:
				# Borde con luz arriba a la izquierda.
				var light := float(x + y) < DISC - 5
				color = border.lightened(0.3) if light else border.darkened(0.15)
			elif d > 9.4:
				color = fill.darkened(0.4)
			elif y < 9:
				color = fill.lightened(0.07)
			img.set_pixel(index * DISC + x, y, color)
