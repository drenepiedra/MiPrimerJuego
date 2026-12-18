# Créditos de assets

Este proyecto usa los siguientes packs de la **Godot Asset Store**. Todos permiten uso comercial.

## Personaje y enemigos

**Legacy Fantasy Bundle** — Anokolisa
- Fuente: https://store.godotengine.org/asset/anokolisa/free-pixel-art-asset-pack-sidescroller-fantasy-16x16-forest-sprites/
- Licencia: Apache 2.0
- Usado: guerrero (jefe Caballero Oscuro) y abeja (jefa Reina Abeja). El héroe
  cenital (pícaro encapuchado), el mago, el slime, el goblin, el Cranial Beast,
  el entorno oscuro, la moneda/poción y los proyectiles se generan
  proceduralmente con los scripts de `tools/`.

## Personaje jugador (caballero blanco)

Hoja de sprites proporcionada por el usuario como referencia: caballero de
sombrero/casco blanco con capa roja y espada, en 4 direcciones (abajo, arriba,
derecha, izquierda) y espadazo de 3 frames con arco. Se procesó con la skill
**Codixel** (quitar fondo, cuantizar, reducir a resolución nativa, alinear en
lienzo 76×48 y empaquetar) y se guarda en
`assets/characters/hero_knight/hero_knight.png` (19 frames, celda 76×48).

## Entorno

**Metroidvania Forge Assets** — Michael Games
- Fuente: https://store.godotengine.org/asset/michael-games/metroidvania-forge-assets/
- Licencia: CC0 1.0 Universal
- Usado: fuente Alagard. Las texturas de suelo, muros, ruinas, puerta, antorchas
  y efectos de luz del tema oscuro se generan proceduralmente con
  `tools/make_dark_env.ps1` y `tools/make_ruin_patch.gd`.

## Boss

**Admurin's Freebies** — Admurin
- Fuente: https://store.godotengine.org/asset/admurin/admurins-freebies/
- Licencia: Apache 2.0
- Usado: Gollux (boss). Actualmente el arte del golem no se usa en el juego;
  se conserva por si se reutiliza.

## Notas

La música y los efectos de sonido se generan proceduralmente con
`tools/make_audio.gd` (no requieren licencia de terceros). Los textos completos
de las licencias están en `assets/licenses/`. Si publicas el juego, conserva
este archivo y las licencias junto al proyecto.
