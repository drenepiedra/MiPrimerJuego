# La Torre de los Guardianes

Juego 2D **cenital** (estilo Soul Knight) para PC con estética de mazmorra y
bosque oscuro: empedrado agrietado con enredaderas, un anillo de ladrillo con musgo, antorchas,
samurái de sombrero verde y capa gris rasgada. El juego empieza en la **Aldea de
los Faroles**: al oeste está el **Campo de las Banderas Rotas** y al norte, la
**torre**, donde se limpia la sala, se derrota al guardián y se sube por la puerta
del fondo para pasar de piso.

## El mundo

- Salas conectadas más grandes que la pantalla: la cámara sigue al samurái. Se pasa
  de una a otra andando por las aberturas de los bordes.
- **Salas cerradas**: con enemigos sin vencer, un fuego azul tapa todas las salidas menos
  la de entrada. Al caer el último se abren y esa sala ya no vuelve a cerrarse, aunque sus
  enemigos regresen al descansar. Una flecha señala a los dos últimos.
- **La Primera Bandera**: está rasgada en tres (Trincheras, Colina de los Cuervos y el
  Capitán de los Carros). Se arma en el mástil del Santuario del Juramento y abre el
  camino al Portaestandarte.
- **Mapa** (M): un pergamino pintado con un dibujo de cada lugar. Las nubes tapan lo que aún no has pisado; tu samurái marca dónde estás y la bolsa, dónde caíste.
- **Santuarios** (aldea y Santuario del Juramento): descansar cura, guarda y hace
  volver a los enemigos. El último donde descansaste arde en azul, con sus estandartes encendidos. Al caer se reaparece en el último, y la mitad de las monedas
  se queda en un fuego azul donde caíste; si caes otra vez antes de recogerla, se pierde.
- **El Portaestandarte** es el jefe del Campo. De cerca da dos tajos; de lejos
  desenvaina (una línea avisa por dónde pasa), clava estandartes que luego estallan y
  lanza ondas que las cajas paran. A media vida lo hace todo más deprisa.
- Al vencerlo se consigue el **Garfio**, que tira de ti hasta los postes con argolla y
  cruza el barranco. También se abre un atajo.
- Hay un muro agrietado que solo cede a la espada.
- La torre recuerda en qué piso ibas. Se sale de ella por abajo, con F.
- Las partidas de antes conservan piso, monedas y mejoras, y empiezan en la aldea.

## Pantalla de inicio

- **JUGAR / CONTINUAR**: carga la última partida guardada (o empieza desde el piso 1).
- **NUEVA PARTIDA**: borra el guardado y empieza de cero.
- **MÚSICA / SONIDO**: volumen independiente; se guarda automáticamente.

## Controles

- **WASD** o **flechas** (teclado) o **stick izquierdo / cruceta** (mando): moverte en las 8 direcciones.
- **Shift**: dash (impulso rápido) hacia donde caminas, dejando una estela que se
  desvanece. Si estás quieto, sale hacia donde miras. Se recarga en 0,6 s.
- **Clic izquierdo**: atacar con el arma activa (mira hacia el ratón o al objetivo fijado).
- **Clic derecho**: también lanza, pero solo con los shuriken en mano.
- Los **shuriken se acaban** (6, en azul bajo la vida). Vuelven solos poco a poco, pero con la
  **espada** vuelven antes: uno por tajo que acierta y dos si derrota al enemigo.
- **Q**: cambiar entre **espada** (solo tajo) y **shuriken** (solo lanzar).
- **E**: fijar al enemigo más cercano (el shuriken y el ataque apuntan a él).
- **F**: hablar, leer, descansar y usar lo que tengas al lado.
- **M**: mapa. Dentro, **R** (o Y) enseña los **Recuerdos**: los objetos de la historia.
- **Espacio**: Garfio, cuando lo tengas, hacia el poste al que apuntas.
- **T**: abrir la tienda (en cualquier momento; el juego se pausa).
- **1, 2, 3, 4**: usar los poderes comprados.
- **R**: beber una poción de la mochila.
- Todo eso también se puede pulsar con el ratón en los **botones redondos** de la derecha,
  que se esconden mientras quedan enemigos.
- El juego enseña cada tecla abajo a la izquierda cuando hace falta, hasta que la usas una vez.
- **Subir a la puerta del fondo** cuando se abra para pasar de piso.

### Mando (gamepad)

Se puede jugar indistintamente con teclado/ratón o con mando (Xbox/PlayStation genérico):

- **Stick izquierdo / D-pad**: moverte.
- **A**: atacar con el arma activa (como clic izquierdo).
- **B**: hablar o usar lo que tengas al lado; si no hay nada, lanzar, solo con los
  shuriken en mano (como clic derecho).
- **Back/Select**: mapa. **RB**: Garfio, cuando lo tengas (LB sigue fijando objetivo).
- **X**: cambiar de arma (como Q).
- **Y** o **Start**: abrir la tienda (como T).
- **RT**: usar el poder elegido. **LT**: pasar al siguiente poder.
- **R3** (pulsar el stick derecho): beber una poción.
- **L3** (pulsar el stick izquierdo): dash (como Shift).
- **LB**: fijar el objetivo más cercano (como E). **RB** hace lo mismo hasta que tengas el Garfio, y siempre en la torre.
- **Stick derecho**: apuntar (si no lo mueves, se apunta hacia donde caminas o miras).
- **Menús y tienda**: D-pad/stick para moverte, **A** para aceptar o comprar, **B** para cancelar o cerrar.

## Armas

- **Espada**: golpe cuerpo a cuerpo en un arco corto al frente, más daño. El
  alcance coincide con el arco visual del espadazo (unos 58 px + el cuerpo del
  enemigo); el upgrade **Espada larga** lo aumenta.
- **Shuriken**: proyectil a distancia, gira y atraviesa el aire; ideal para magos.
- Las **cajas** paran todos los disparos, los tuyos y los de los enemigos:
  ponte detrás de una para cubrirte.
- Cada golpe enseña la vida que quita. Uno de cada cinco espadazos, al azar, es
  **crítico**: quita la mitad más y su número sale grande, dorado y con "!".
  Se ajusta en `jugador/player.gd` (`crit_chance` y `crit_multiplier`), y el
  aspecto del número en `efectos/numero.tscn`.
- El arma activa se guarda en la partida.

## Enemigos normales

Los enemigos normales se rediseñaron con pixel art propio (skill **Codixel**)
para ir acorde con la mazmorra oscura y los jefes:

- **Cieno ácido**: slime violeta con núcleo tóxico; persigue y se abalanza a
  saltos sobre el jugador.
- **Trasgo cuchillero**: goblin encapuchado con daga; zigzaguea al acercarse y
  corta en arco.
- **Cultista arcano**: mago con máscara de hueso y bastón; dispara un abanico de
  tres orbes y se teletransporta por un portal si te le acercas demasiado.
- **Murciélago sombrío**: vuela alrededor del jugador batiendo las alas y se
  lanza en picado.

Los enemigos **no bloquean ni empujan** al jugador: las colisiones físicas son
solo contra muros y cajas, y el daño por contacto/ataque depende de la
distancia. Los golpes de espada tampoco los empujan; solo los aturden un
instante.

## Tienda, poderes y mejoras

La tienda no ocupa sitio en la arena: se abre con la **bolsa** de la columna de
botones redondos de la derecha, con **T** o con **Y**. Cada artículo es un icono
con su precio. Gris: no te alcanza. Dorado: ya está al máximo. Pulsar en la
columna un poder u objeto que no tienes abre la tienda en ese artículo.

**Poderes** (3 niveles; cada nivel los hace más fuertes):

- **Nova de fuego** (1): explosión alrededor del jugador.
- **Ráfaga de hielo** (2): congela a los enemigos cercanos (a los jefes, la mitad de tiempo).
- **Escudo de luz** (3): nada te hace daño durante unos segundos.
- **Rayo en cadena** (4): salta entre los enemigos más cercanos.

**Mejoras** (permanentes):

- **Corazón de hierro**: +20 vida máxima.
- **Filo afilado**: +10 daño de espada.
- **Botas ligeras**: +8% velocidad.
- **Espada larga**: +15 alcance.
- **Guantes de duelo**: -15% recarga de ataque.
- **Estrellas**: +8 daño de shuriken y uno más para lanzar.
- **Armadura**: -8% daño recibido.
- **Imán**: atrae las monedas desde más lejos.

**Objetos** (se gastan al usarlos):

- **Poción**: cura 40 de vida; puedes llevar 5.
- **Pluma de fénix**: si caes, revives al instante con media vida; puedes llevar 1.

Los poderes, las mejoras y los objetos se guardan con la partida y se aplican al continuar.

## Bucle de juego

1. Cada piso es una arena cerrada con muros, cajas y una puerta arriba. Las
   **cajas** salen en sitios distintos en cada piso (y al reintentarlo), sin
   tapar la puerta, la tienda ni el punto de inicio.
2. Los enemigos te persiguen en todas las direcciones; los **magos** atacan a distancia.
3. Al morir todos, la puerta de arriba se abre y hay que subir hasta ella.
4. Cada **5 pisos** aparece un guardián distinto y se enfrenta **en solitario**
   (sin esbirros). Cada uno tiene su propia hoja de sprites (reposo, caminar,
   ataque, recibir daño y morir) y ataques con efectos visuales propios:
   - Piso 5: **Espectro Arcano**: abre portales violetas, desaparece y sale por
     otro punto del terreno disparando un abanico de energía arcana; también
     lanza voleas dirigidas y, alternando, hace caer orbes arcanos al piso.
   - Piso 10: **Bestia Voraz**: muerde con embestidas y golpea el suelo para
     abrir grietas de fuego que erupcionan y escupen bolas de fuego caóticas
     (de trayectoria ondulante) por todos lados.
   - Piso 15: **Luna Maldita**: desata oleadas de charcos tóxicos por toda la
     arena (anillo alrededor del jugador, uno bajo sus pies y otros aleatorios);
     primero avisan con un círculo y luego dañan al pisarlos. Alterna con una lluvia de pequeñas lunas.
   - Piso 20: **Esqueleto Espectral**: de cerca gira la guadaña en 360° y embiste
     girando. De lejos alterna tres ataques: **lanza la guadaña** (va y vuelve
     como un bumerán), clava el asta y hace brotar una **hilera de huesos** hacia
     ti (la grieta roja avisa) o **salta** sobre la diana roja. Rechaza todos los
     shuriken mientras gira o embiste y uno de cada tres cuando camina hacia ti,
     y entonces contraataca; la guadaña en vuelo también desvía los que toca. Con media vida ataca más seguido y los huesos salen en abanico.
     Las cajas paran la guadaña y los huesos.
   - Piso 25: **Ángel Celestial**: vuela por toda la arena batiendo las alas y
     desata una lluvia de **espadas de luz** doradas: cada una marca un pasillo
     antes de tajar (difícil de esquivar, pero se puede).
   - Piso 30: **Gólem Cristalino**: golpea el suelo y provoca una gran erupción
     de cristales alrededor del jugador; se mueve más rápido y cubre más área.
     Alterna con una lluvia de rocas.
   - Los ataques que **caen al piso** (orbes, lunas y rocas) avisan con una diana
     roja un segundo antes: solo dañan a quien siga dentro.
   - Y se repiten con más vida y variantes más duras como **II, III...**
5. Los enemigos sueltan **monedas** y, a veces, **pociones** de vida. Derrotar a tres o más seguidos
   sin que te toquen es una **racha**: al acabar paga una moneda por enemigo.
6. En la torre, si caes pierdes 5 monedas y reinicias el piso con la vida llena.
7. **Guardado automático** al empezar cada piso (gema verde junto al inicio).

## Estructura

Cada carpeta junta las escenas (`.tscn`) y los scripts (`.gd`) de un mismo tema:

| Carpeta | Qué hay | Para verlo en la vista 2D, abrir |
| --- | --- | --- |
| `inicio/` | Portada y ajustes | `start_menu.tscn` |
| `mundo/salas/` | Las 22 salas, por zona: `campo`, `bosque`, `forjas` y `cumbres` | cualquiera, por ejemplo `campo/aldea.tscn` |
| `mundo/piezas/` | Lo que se coloca en una sala: escenario, enemigos, salidas, cofres... | se arrastran a una sala |
| `mundo/` | `overworld`: construye y mueve la partida fuera de la torre (hereda de `torre/main.gd`) | `overworld.tscn` |
| `mundo/datos/` | Lista de salas, caminos, fichas del escenario, diálogos y objetos de la historia | |
| `mundo/objetos/` | Lo que funciona dentro de una sala: trampas, telarañas, muro secreto, monedas, puzle de la bandera | `pickup.tscn` |
| `mundo/ambiente/` | Flores, matas, agua, hojas y luz de cada sala; los colores de cada zona están en `estilos.gd` | `ambiente.tscn` |
| `torre/` | La torre por pisos y su arena | `main.tscn`, `arena.tscn` |
| `jugador/` | Samurái, armas y poderes | `player.tscn` |
| `enemigos/` | Enemigos de la torre, del Campo y de las zonas | `galeria.tscn` (todos juntos) |
| `enemigos/jefes/` | Jefes del mundo y sus ataques. Los 6 de la torre están en `enemy.gd` | cada jefe |
| `efectos/` | Disparos, peligros de los jefes, y pausa, sacudida y destellos de los golpes | `projectile.tscn` |
| `interfaz/` | Marcador, racha, consejos, botones, tienda, diálogos y mapa | `hud.tscn`, `shop.tscn`, `dialogue.tscn` |
| `sistema/` | Partida guardada (`GameState`) y sonido (`Audio`) | |
| `assets/` | Dibujos, música y letra | |
| `tools/` | Generadores de los dibujos y sonidos | |
| `tests/` | Pruebas automáticas y capturas | |

### Cambiar una sala en Godot

1. Abre su escena en `mundo/salas/` y pulsa **2D**. Con una pieza elegida, **F** la centra.
2. Mueve, duplica (Ctrl+D) o borra piezas. Lo que cambies y guardes es lo que sale en el juego.
3. En el Inspector, `Dibujo` o `Tipo` cambian de qué pieza se trata. Para añadir otra,
   arrastra su escena desde `mundo/piezas/` a la sala.
4. **F6** juega solo esa sala, sin tocar la partida guardada.

- Las cajas al azar y las luces solo salen al jugar.
- `Suelo`, en la raíz de la sala, elige el estilo (colores, flores y agua): `lily`, `dusk`, `village`,
  `silk`, `forge` o `snow`. Después de cambiarlo hay que volver a pintar el suelo.
- Las salidas se pegan solas al borde. Si mueves una salida, un barranco, un muro o el hielo, hay que
  volver a pintar el suelo, que lleva dibujados los caminos: `tools/make_room_grounds.gd`
  (los caminos están en `mundo/datos/ground_plan.gd` y `zone_rooms.gd`).
- Para una sala nueva, sigue los pasos del principio de `mundo/datos/rooms.gd`.
- El mapa (M) y el puzle de la bandera se dibujan por código: no tienen escena.
- Si al abrir Godot tras un cambio de carpetas salen errores de archivos que no encuentra, ciérralo, borra
  `.godot/uid_cache.bin` y vuelve a abrir.

## Ejecutar pruebas

```powershell
godot --headless --path . res://tests/smoke.tscn
godot --headless --path . res://tests/boss_check.tscn
godot --headless --path . res://tests/skeleton_check.tscn
godot --headless --path . res://tests/enemy_check.tscn
godot --headless --path . res://tests/pad_check.tscn
godot --headless --path . res://tests/combat_check.tscn
godot --headless --path . res://tests/crate_check.tscn
godot --headless --path . res://tests/shop_check.tscn
godot --headless --path . res://tests/save_check.tscn
godot --headless --path . res://tests/powers_check.tscn
godot --headless --path . res://tests/dash_check.tscn
godot --headless --path . res://tests/world_check.tscn
godot --headless --path . res://tests/lock_check.tscn
godot --headless --path . res://tests/scenes_check.tscn
godot --headless --path . res://tests/muestra_check.tscn
```

Capturas (sin `--headless`):

```powershell
godot --path . res://tests/verify_fix.tscn
godot --path . res://tests/boss_shot.tscn
godot --path . res://tests/enemy_shot.tscn
godot --path . res://tests/menu_shot.tscn
godot --path . res://tests/shop_shot.tscn
godot --path . res://tests/world_shot.tscn
godot --path . res://tests/map_shot.tscn
godot --path . res://tests/lock_shot.tscn
godot --path . res://tests/estilo_shot.tscn
```

## Regenerar assets

```powershell
# Enemigos normales (cieno, trasgo, cultista y murciélago) -> assets/enemies/<nombre>/<nombre>.png
# Usa el nucleo de la skill Codixel (core/pixel.js)
node tools/build_normal_enemies.js

# Heroe cenital y orbes de colores (los antiguos magos/slime ya no se usan)
powershell -NoProfile -ExecutionPolicy Bypass -File tools/make_topdown.ps1

# Entorno oscuro: suelo, muros, ruinas, puerta de rejas, antorchas, glow,
# vineta, hojas, goblin y Cranial Beast
powershell -NoProfile -ExecutionPolicy Bypass -File tools/make_dark_env.ps1

# Iconos de la tienda y botones redondos -> assets/ui/shop_icons.png y circle_buttons.png
godot --headless --path . --script res://tools/make_shop_icons.gd

# Aldea: casas, farolas, santuario, estandartes, arces y plantas -> assets/world/
# (con "-- shrine lantern" al final solo se rehacen esas hojas)
godot --headless --path . --script res://tools/make_village.gd
# Hana, Tobei y la gata -> assets/characters/aldea/
godot --headless --path . --script res://tools/make_villagers.gd
# Suelo de cada sala del mundo -> assets/world/grounds/<sala>.png. Repetir si en una sala
# cambian las salidas, los pozos, los muros o el escenario (los caminos: ground_plan.gd)
godot --headless --path . --script res://tools/make_room_grounds.gd

# Suelo de ruinas en dos capas -> assets/environment/ruin_floor.png y ruin_moss.png
godot --headless --path . --script res://tools/make_ruin_floor.gd

# Ataques que caen al piso: diana, proyectiles y estallido
godot --headless --path . --script res://tools/make_ground_strike.gd

# Parche de ruinas con musgo (se genera con Godot; el juego ya no lo usa)
godot --headless --path . --script res://tools/make_ruin_patch.gd

# Cajas de mazmorra (3 variantes de 60x60) -> assets/environment/crates.png
godot --headless --path . --script res://tools/make_crates.gd

# Samurái (el jugador) -> assets/characters/samurai/samurai.png
godot --headless --path . --script res://tools/make_samurai.gd

# (Legacy) Caballero lanzando shuriken -> assets/characters/hero_knight/hero_knight_throw.png
godot --headless --path . --script res://tools/make_hero_throw.gd

# Jefe Bestia Voraz -> assets/enemies/bestia/bestia.png
godot --headless --path . --script res://tools/make_beast_boss.gd
# Ángel Celestial -> assets/enemies/angel/angel.png
godot --headless --path . --script res://tools/make_angel_boss.gd
# Espectro Arcano -> assets/enemies/espectro/espectro.png
godot --headless --path . --script res://tools/make_specter_boss.gd
# Esqueleto Espectral -> assets/enemies/esqueleto/esqueleto.png, y sus efectos
# (guadaña lanzada, tajo del giro y huesos)
godot --headless --path . --script res://tools/make_skeleton_boss.gd
godot --headless --path . --script res://tools/make_skeleton_fx.gd
# Mundo: Portaestandarte, tropa del Campo y vecinos, y escenario con sus efectos
godot --headless --path . --script res://tools/make_standard_bearer_boss.gd
godot --headless --path . --script res://tools/make_field_enemies.gd
godot --headless --path . --script res://tools/make_field_props.gd
godot --headless --path . --script res://tools/make_world_map.gd
godot --headless --path . --import

# Hojas de sprites -> assets/generated/*.tres (incluye hero_top, knight, mage,
# goblin, beast y los 6 jefes: boss_espectro, boss_bestia, boss_luna,
# boss_esqueleto, boss_angel y boss_golem)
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
