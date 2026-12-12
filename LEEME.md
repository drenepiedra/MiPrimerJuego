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
- **Caminar hasta la puerta abierta** (a la derecha, subiendo las escaleras)
  para pasar al siguiente piso.

## Bucle de juego

1. Cada piso tiene enemigos (jabalíes, caracoles y abejas).
2. Al morir todos, la puerta de salida se abre.
3. Sube las escaleras y entra en el portal para subir de piso. Recuperas 20 de vida.
4. Cada **5 pisos** aparece un guardián distinto:
   - Piso 5: **Gollux** (golem)
   - Piso 10: **Rey Jabalí** (embestidas)
   - Piso 15: **Caracol Ancestral** (lento y resistente)
   - Piso 20: **Reina Abeja** (vuela y hace picados)
   - Y se repiten con más vida como **II, III...**
5. Las monedas se acumulan en el HUD. La tienda queda para una siguiente fase.
6. Si caes, pierdes 5 monedas y reinicias el piso con la vida llena.
7. **Guardado automático**: al empezar cada piso se guarda la partida en el
   punto de guardado (gema verde junto al inicio). "CONTINUAR" retoma ahí.

## Estructura

- `start_menu.tscn` / `start_menu.gd`: pantalla de inicio y ajustes.
- `main.tscn` / `main.gd`: pisos, oleadas, puerta, guardado, monedas y jefes.
- `player.tscn` / `player.gd`: movimiento, fijado, ataque y sonidos.
- `enemy.tscn` / `enemy.gd`: enemigos normales y los cuatro tipos de jefe.
- `hud.gd`: piso, monedas, vida, objetivo, barra de jefe y aviso de guardado.
- `game_state.gd` (autoload **GameState**): partida guardada y acciones de input.
- `audio_manager.gd` (autoload **Audio**): música, efectos y volúmenes.
- `tools/`: generadores de sprites, pared de ladrillos y audio.
- `tests/`: pruebas automáticas y capturas.

## Ejecutar pruebas

```powershell
godot --headless --path . res://tests/smoke.tscn
godot --headless --path . res://tests/climb_check.tscn
godot --headless --path . res://tests/save_check.tscn
```

Capturas (sin `--headless`):

```powershell
godot --path . res://tests/verify_fix.tscn
godot --path . res://tests/menu_shot.tscn
```

## Regenerar assets

```powershell
# Hojas de sprites -> assets/generated/*.tres
godot --headless --path . --script res://tools/build_sprite_frames.gd

# Música y efectos -> assets/audio/*.wav
godot --headless --path . --script res://tools/make_audio.gd

# Pared de ladrillos -> assets/environment/brick_wall.png
powershell -NoProfile -ExecutionPolicy Bypass -File tools/make_brick_wall.ps1
```

El proyecto usa filtrado **Nearest** para que el pixel art se vea nítido y
Godot 4.7 con el renderizador de compatibilidad.
