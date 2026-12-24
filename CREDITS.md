# Créditos de assets

Este proyecto usa los siguientes packs de la **Godot Asset Store**. Todos permiten uso comercial.

## Personaje y enemigos

**Legacy Fantasy Bundle** — Anokolisa
- Fuente: https://store.godotengine.org/asset/anokolisa/free-pixel-art-asset-pack-sidescroller-fantasy-16x16-forest-sprites/
- Licencia: Apache 2.0
- Usado: arte de los antiguos jefes Caballero Oscuro y Reina Abeja y de los
  antiguos enemigos normales (slime, goblin y mago), hoy reemplazados y
  conservados por si se reutilizan. El héroe cenital (pícaro encapuchado), el
  Cranial Beast, el entorno oscuro, la moneda/poción y los proyectiles se
  generan proceduralmente con los scripts de `tools/`.

## Personaje jugador (samurái)

Dibujo proporcionado por el usuario: figura negra con sombrero cónico verde,
adornos blancos colgando, capa gris rasgada y espada envainada. Se recuperó a su resolución
nativa sin el fondo ni el reflejo (`assets/characters/samurai/samurai_base.png`,
54×61) y `tools/make_samurai.gd` lo separa en piezas y monta los 51 frames de
`samurai.png` (reposo, caminar, tajo y lanzar, en 3 vistas; celda 160×160).

## Portada

`tools/make_cover.gd` dibuja en código `assets/cover/`: el campo de batalla con la
torre en ruinas, los estandartes rotos animados (emblemas inventados) y el samurái
con la capa al viento, montado con las piezas de su dibujo.

## Personaje jugador anterior (caballero blanco)

Ya no se usa en el juego; se conserva por si se reutiliza.


Hoja de sprites proporcionada por el usuario como referencia: caballero de
sombrero/casco blanco con capa roja y espada, en 4 direcciones (abajo, arriba,
derecha, izquierda) y espadazo de 3 frames con arco. Se procesó con la skill
**Codixel** (quitar fondo, cuantizar, reducir a resolución nativa, alinear en
lienzo 76×48 y empaquetar) y se guarda en
`assets/characters/hero_knight/hero_knight.png` (19 frames, celda 76×48).
Los 9 frames de lanzar shuriken (`hero_knight_throw.png`) se derivan de esa hoja
con `tools/make_hero_throw.gd`.

## Entorno

**Metroidvania Forge Assets** — Michael Games
- Fuente: https://store.godotengine.org/asset/michael-games/metroidvania-forge-assets/
- Licencia: CC0 1.0 Universal
- Usado: fuente Alagard. Las texturas de suelo, muros, ruinas, puerta, antorchas
  y efectos de luz del tema oscuro se generan proceduralmente con
  `tools/make_dark_env.ps1`, `tools/make_ruin_floor.gd` y `tools/make_ground_strike.gd`.

## Enemigos normales (cieno ácido, trasgo cuchillero, cultista arcano y murciélago sombrío)

Arte original dibujado en código con el núcleo de la skill **Codixel**
(`core/pixel.js`): render vectorial sombreado a 3x con paletas de hue-shift,
reducción a pixel art nativo de 64×64, contorno selectivo y animaciones
cuadro a cuadro (reposo, caminar/volar, ataque, daño y muerte). El generador es
`tools/build_normal_enemies.js` y las hojas quedan en
`assets/enemies/<nombre>/<nombre>.png`; los recursos de animación se crean con
`tools/build_sprite_frames.gd`. Reemplazan a los antiguos slime, goblin y mago
(arte anterior conservado en el proyecto por si se reutiliza).

## Jefes (hoja de monstruos pixel art)

Hoja de sprites proporcionada por el usuario como referencia: seis jefes
(Espectro Arcano, Bestia Voraz, Luna Maldita, Esqueleto Espectral, Ángel
Celestial y Gólem Cristalino), cada uno con sus animaciones de reposo, caminar,
atacar, recibir daño y morir. Se procesó con la skill **Codixel** (separar
componentes, quitar fondo negro, alinear cada jefe por su ancla, lienzo
transparente de 150 px de alto y empaquetar en cuadrícula) y se guarda en
`assets/enemies/<jefe>/<jefe>.png` (los recursos de animación se generan con
`tools/build_sprite_frames.gd`). Los efectos de ataque
se describen más abajo.
El fuego de la Bestia (bolas, estallido, llamaradas y grietas de lava) es pixel
art animado generado con `tools/make_beast_fire.gd`. El propio jefe Bestia Voraz ya
no usa la hoja de referencia: se dibuja con `tools/make_beast_boss.gd`. Tampoco el
Ángel Celestial (`tools/make_angel_boss.gd`), el Espectro Arcano
(`tools/make_specter_boss.gd`) ni el Esqueleto Espectral
(`tools/make_skeleton_boss.gd` y `tools/make_skeleton_fx.gd`).

El Gólem Cristalino (`tools/make_golem_boss.gd`) y la Luna Maldita
(`tools/make_luna_boss.gd`) también se dibujan ya en código.

## Enemigos dibujados en código

Los de la torre (cieno, trasgo, cultista y murciélago) salen de
`tools/make_tower_enemies.gd`; los soldados y el cuervo del Campo, de
`tools/make_field_enemies.gd`. El Portaestandarte, el ronin, el arquero y el
mastín son pixel art a tamaño nativo, ampliado x2: `tools/pixel/*.js`, que
usan la skill **Codixel** (https://github.com/mankidev/codixel, MIT) para
guardar las hojas.

## Efectos de ataque

**pixelfx**, de Patch
- Fuente: https://github.com/patch-gg/pixelfx
- Licencia: MIT (`assets/licenses/pixelfx-MIT.txt`); algunos efectos adaptan
  obras de otros autores, citados en `.claude/skills/pixelfx/NOTICE.md`.
- Usado: las hojas de `assets/fx/`, exportadas con paletas y medidas propias con
  `tools/export_fx.mjs`. Las reproduce `fx.gd`.

La espada de luz del Ángel es propia (`tools/make_light_sword.gd`).

## Boss (arte anterior)

**Admurin's Freebies** — Admurin
- Fuente: https://store.godotengine.org/asset/admurin/admurins-freebies/
- Licencia: Apache 2.0
- Usado: Gollux (boss). Actualmente el arte del golem no se usa en el juego;
  se conserva por si se reutiliza. Los jefes antiguos (Cranial Beast, Rey
  Goblin, Caballero Oscuro, Reina Abeja, Archimago y Espectro) fueron
  reemplazados por los seis jefes nuevos; sus recursos siguen en el proyecto
  por si se reutilizan.

## Notas

La música y los efectos de sonido se generan proceduralmente con
`tools/make_audio.gd` (no requieren licencia de terceros). Los textos completos
de las licencias están en `assets/licenses/`. Si publicas el juego, conserva
este archivo y las licencias junto al proyecto.
