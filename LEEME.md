# La Torre de los Guardianes

Juego 2D **cenital** (estilo Soul Knight) para PC con estética de mazmorra y
bosque oscuro: suelo morado con musgo, ruinas de piedra verde, antorchas,
héroe encapuchado con capa cian y magia neón. Limpia la sala, derrota al
guardián y sube por la puerta del fondo para pasar de piso.

## Pantalla de inicio

- **JUGAR / CONTINUAR**: carga la última partida guardada (o empieza desde el piso 1).
- **NUEVA PARTIDA**: borra el guardado y empieza de cero.
- **MÚSICA / SONIDO**: volumen independiente; se guarda automáticamente.

## Controles

- **WASD** o **flechas**: moverte en las 8 direcciones.
- **Clic izquierdo**: atacar con el arma activa (mira hacia el ratón o al objetivo fijado).
- **Clic derecho**: lanzar shuriken directamente.
- **Q**: cambiar entre **espada** y **shuriken**.
- **E**: fijar al enemigo más cercano (el shuriken y el ataque apuntan a él).
- **T**: abrir la tienda junto al mercader.
- **Subir a la puerta del fondo** cuando se abra para pasar de piso.

## Armas

- **Espada**: golpe cuerpo a cuerpo en un arco, más daño.
- **Shuriken**: proyectil a distancia, gira y atraviesa el aire; ideal para magos.
- El arma activa se guarda en la partida.

## Tienda y mejoras

Junto al inicio de cada piso hay un mercader. Pulsa **T** cerca de él:

- **Corazón de hierro**: +20 vida máxima.
- **Filo afilado**: +10 daño de espada.
- **Botas ligeras**: +8% velocidad.
- **Espada larga**: +15 alcance.
- **Guantes de duelo**: -15% recarga de ataque.
- **Estrellas**: +8 daño de shuriken.
- **Poción**: cura 40 de vida al momento.

Las mejoras se guardan con la partida y se aplican al continuar.

## Bucle de juego

1. Cada piso es una arena cerrada con muros, columnas y una puerta arriba.
2. Los enemigos te persiguen en todas las direcciones; los **magos** atacan a distancia.
3. Al morir todos, la puerta de arriba se abre y hay que subir hasta ella.
4. Cada **5 pisos** aparece un guardián distinto:
   - Piso 5: **Cranial Beast** (aplastamiento + orbes mágicos)
   - Piso 10: **Rey Goblin** (embestida)
   - Piso 15: **Caballero Oscuro** (espada)
   - Piso 20: **Reina Abeja** (picado)
   - Piso 25: **Archimago** (orbes en abanico)
   - Piso 30: **Espectro** (teletransporte + golpe)
   - Y se repiten con más vida como **II, III...**
5. Los enemigos sueltan **monedas** y, a veces, **pociones** de vida.
6. Si caes, pierdes 5 monedas y reinicias el piso con la vida llena.
7. **Guardado automático** al empezar cada piso (gema verde junto al inicio).

## Estructura

- `start_menu.tscn` / `start_menu.gd`: pantalla de inicio y ajustes.
- `main.tscn` / `main.gd`: escena principal; la arena, muros y puerta se construyen en código.
- `shop.tscn` / `shop.gd`: tienda de mejoras.
- `pickup.tscn` / `pickup.gd`: monedas y pociones.
- `projectile.tscn` / `projectile.gd`: shuriken del jugador y orbes enemigos.
- `player.tscn` / `player.gd`: caballero blanco cenital (4 direcciones y espadazo de 3 frames), armas, mejoras y vida.
- `enemy.tscn` / `enemy.gd`: enemigos 2D (goblins, slimes, magos) y 6 jefes.
- `hud.gd`: piso, monedas, vida, arma, objetivo, barra de jefe y guardado.
- `game_state.gd` (autoload **GameState**): partida guardada y acciones de input.
- `audio_manager.gd` (autoload **Audio**): música, efectos y volúmenes.
- `tools/`: generadores de assets (cenital, slime, drops, suelo, pared y audio).
- `tests/`: pruebas automáticas y capturas.

## Ejecutar pruebas

```powershell
godot --headless --path . res://tests/smoke.tscn
godot --headless --path . res://tests/shop_check.tscn
godot --headless --path . res://tests/save_check.tscn
```

Capturas (sin `--headless`):

```powershell
godot --path . res://tests/verify_fix.tscn
godot --path . res://tests/menu_shot.tscn
godot --path . res://tests/shop_shot.tscn
```

## Regenerar assets

```powershell
# Heroe cenital, mago, shuriken y orbes
powershell -NoProfile -ExecutionPolicy Bypass -File tools/make_topdown.ps1

# Entorno oscuro: suelo, muros, ruinas, puerta de rejas, antorchas, glow,
# vineta, hojas, goblin y Cranial Beast
powershell -NoProfile -ExecutionPolicy Bypass -File tools/make_dark_env.ps1

# Parche de ruinas con musgo (se genera con Godot)
godot --headless --path . --script res://tools/make_ruin_patch.gd

# Hojas de sprites -> assets/generated/*.tres (incluye hero_top, mage, goblin, beast)
godot --headless --path . --script res://tools/build_sprite_frames.gd

# Música y efectos -> assets/audio/*.wav
godot --headless --path . --script res://tools/make_audio.gd

# Slime -> assets/enemies/slime/*.png
powershell -NoProfile -ExecutionPolicy Bypass -File tools/make_slime.ps1

# Moneda y poción -> assets/pickups/*.png
powershell -NoProfile -ExecutionPolicy Bypass -File tools/make_pickups.ps1

# (Legacy) Pared de ladrillos claros -> assets/environment/brick_wall.png
powershell -NoProfile -ExecutionPolicy Bypass -File tools/make_brick_wall.ps1
```

El proyecto usa filtrado **Nearest** para que el pixel art se vea nítido y
Godot 4.7 con el renderizador de compatibilidad.
