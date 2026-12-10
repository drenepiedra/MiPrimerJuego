# MiPrimerJuego — Prototipo de torre infinita

Prototipo 2D estilo pixel art con formas placeholder (sin sprites todavía).

## Controles

- **A / D** o **flechas izquierda/derecha**: caminar
- **Espacio / W / flecha arriba**: saltar
- **E**: fijar al enemigo más cercano (aparece una flecha amarilla)
- **Clic izquierdo**: espadazo (hacia el objetivo fijado o hacia el ratón)
- **R**: subir al siguiente piso cuando la puerta está abierta

## Bucle de juego

1. Cada piso tiene enemigos (slimes y, desde el piso 3, goblins).
2. Al morir todos, la puerta de arriba se abre y se muestra el aviso.
3. Pulsa **R** para subir. Recuperas 20 de vida.
4. Cada **5 pisos** aparece un **guardián (boss)** con mucha más vida y monedas.
5. Las monedas se acumulan en el HUD. La tienda queda para la siguiente fase.
6. Si caes, pierdes 5 monedas y reinicias el piso con la vida llena.

## Estructura

- `main.tscn` / `main.gd`: gestor de pisos, oleadas, puerta y monedas.
- `player.tscn` / `player.gd`: movimiento, fijado y ataque.
- `enemy.tscn` / `enemy.gd`: slime, goblin y boss.
- `hud.gd`: piso, monedas, vida, objetivo y barra de boss.

## Sustituir los placeholders por pixel art

Los visuales son `Polygon2D` dentro de `Body` en `player.tscn` y `enemy.tscn`.
Cuando tengas sprites, cámbialos por `Sprite2D` y mantén los scripts y las
colisiones. El proyecto ya usa filtrado **Nearest** para que el pixel art se vea
nítido.
