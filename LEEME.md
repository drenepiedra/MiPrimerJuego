# La Torre de los Guardianes

Juego 2D pixel art de torre infinita: limpia cada piso, derrota al guardián
y sube caminando hasta la puerta para continuar.

## Pantalla de inicio

- **JUGAR / CONTINUAR**: carga la última partida guardada (o empieza desde el piso 1).
- **NUEVA PARTIDA**: borra el guardado y empieza de cero.
- **MÚSICA / SONIDO**: volumen independiente; se guarda automáticamente.

## Controles

- **A / D** o **flechas izquierda/derecha**: caminar
- **Espacio / W / flecha arriba**: saltar
- **E**: fijar al enemigo más cercano (aparece una flecha amarilla)
- **Clic izquierdo**: espadazo (hacia el objetivo fijado o hacia el ratón)
- **T**: abrir la tienda junto al mercader
- **Caminar hasta la puerta abierta** (a la derecha, subiendo las escaleras)
  para pasar al siguiente piso.

## Tienda y mejoras

Junto al inicio de cada piso hay un mercader. Pulsa **T** cerca de él para
comprar con monedas:

- **Corazón de hierro**: +20 vida máxima.
- **Filo afilado**: +10 daño de espada.
- **Botas ligeras**: +8% velocidad.
- **Espada larga**: +15 alcance.
- **Guantes de duelo**: -15% recarga de ataque.
- **Resortes**: +6% altura de salto.
- **Poción**: cura 40 de vida al momento.

Las mejoras se guardan con la partida y se aplican al continuar.

## Bucle de juego

1. Cada piso tiene enemigos (jabalíes, slimes y abejas).
2. Al morir todos, la puerta de salida se abre.
3. Sube las escaleras y entra en el portal para subir de piso. Recuperas 20 de vida.
4. Cada **5 pisos** aparece un guardián distinto:
   - Piso 5: **Rey Slime** (salta y aplasta)
   - Piso 10: **Rey Jabalí** (embestidas)
   - Piso 15: **Caballero Oscuro** (espada)
   - Piso 20: **Reina Abeja** (vuela y hace picados)
   - Y se repiten con más vida como **II, III...**
5. Los enemigos sueltan **monedas** y, a veces, **pociones** de vida.
6. Las monedas se gastan en la **tienda** junto al mercader.
7. Si caes, pierdes 5 monedas y reinicias el piso con la vida llena.
8. **Guardado automático**: al empezar cada piso se guarda la partida en el
   punto de guardado (gema verde junto al inicio). "CONTINUAR" retoma ahí.

## Estructura

- `start_menu.tscn` / `start_menu.gd`: pantalla de inicio y ajustes.
- `main.tscn` / `main.gd`: pisos, oleadas, puerta, tienda, drops y monedas.
- `shop.tscn` / `shop.gd`: tienda de mejoras.
- `pickup.tscn` / `pickup.gd`: monedas y pociones que sueltan los enemigos.
- `player.tscn` / `player.gd`: movimiento, fijado, ataque y mejoras.
- `enemy.tscn` / `enemy.gd`: enemigos normales y los cuatro tipos de jefe.
- `hud.gd`: piso, monedas, vida, objetivo, barra de jefe y aviso de guardado.
- `game_state.gd` (autoload **GameState**): partida guardada y acciones de input.
- `audio_manager.gd` (autoload **Audio**): música, efectos y volúmenes.
- `tools/`: generadores de sprites, slime, drops, pared y audio.
- `tests/`: pruebas automáticas y capturas.

## Ejecutar pruebas

```powershell
godot --headless --path . res://tests/smoke.tscn
godot --headless --path . res://tests/climb_check.tscn
godot --headless --path . res://tests/stair_check.tscn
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
# Hojas de sprites -> assets/generated/*.tres
godot --headless --path . --script res://tools/build_sprite_frames.gd

# Música y efectos -> assets/audio/*.wav
godot --headless --path . --script res://tools/make_audio.gd

# Slime -> assets/enemies/slime/*.png
powershell -NoProfile -ExecutionPolicy Bypass -File tools/make_slime.ps1

# Moneda y poción -> assets/pickups/*.png
powershell -NoProfile -ExecutionPolicy Bypass -File tools/make_pickups.ps1

# Pared de ladrillos -> assets/environment/brick_wall.png
powershell -NoProfile -ExecutionPolicy Bypass -File tools/make_brick_wall.ps1
```

El proyecto usa filtrado **Nearest** para que el pixel art se vea nítido y
Godot 4.7 con el renderizador de compatibilidad.
