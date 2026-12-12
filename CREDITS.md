# Créditos de assets

Este proyecto usa los siguientes packs de la **Godot Asset Store**. Todos permiten uso comercial.

## Personaje y enemigos

**Legacy Fantasy Bundle** — Anokolisa
- Fuente: https://store.godotengine.org/asset/anokolisa/free-pixel-art-asset-pack-sidescroller-fantasy-16x16-forest-sprites/
- Licencia: Apache 2.0
- Usado: guerrero (incluido el jefe Caballero Oscuro), jabalí y abeja.
  El slime y los iconos de moneda/poción se generan proceduralmente con
  `tools/make_slime.ps1` y `tools/make_pickups.ps1`.

## Entorno

**Metroidvania Forge Assets** — Michael Games
- Fuente: https://store.godotengine.org/asset/michael-games/metroidvania-forge-assets/
- Licencia: CC0 1.0 Universal
- Usado: antorchas y fuente Alagard. La textura de ladrillos del castillo se
  genera proceduralmente con `tools/make_brick_wall.ps1`.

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
