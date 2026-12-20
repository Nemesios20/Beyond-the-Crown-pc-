# Laboratorio 0.1 (prueba aparte)

**Esto NO es el juego.** Es un proyecto de Godot aparte para probar ideas de la versión 0.1
sin tocar el juego real ni la prueba de estilo (`prueba-estilo/`).

## Qué pruebas tiene

- **Parte 1 de "El inicio"** (lo que sale al pulsar **Jugar**):
  - Elián se despierta en su cuarto (arriba) con **ropa de dormir**, con la pantalla negra que se aclara.
  - **Guion con opciones A/B**: se elige con ↑ / ↓ (o W / S), con `1` / `2`, o moviéndose y pulsando F.
    Durante el guion no se puede caminar ni abrir la pausa con Esc.
  - **Misiones arriba a la izquierda** con el recuadro "¡MISIÓN!" que da un brillo al cambiar.
  - **Casa de dos alturas**: cuarto en el loft (a 1,2 m), **5 escalones** para bajar y cocina abajo.
    4 paredes altas, **techo de madera con vigas** (se oculta con la vista cenital) y dos luces cálidas.
    En interiores la cámara es **cenital fija por cuarto** (ver más abajo). Madre junto a la lumbre (con
    su luz naranja que parpadea) y padre sentado a la mesa.
  - La cocina se dispara al bajar de la escalera (no antes): madre pide un **franger** y lo manda a
    cambiarse; el padre lee la noticia del pueblo desaparecido. **Todavía no hay dinero.**
  - **Armario**: fundido a negro de medio segundo, Elián se cambia a la **ropa de salir** y vuelve la luz.
  - **Puerta**: hasta cambiarse no deja salir. Ya cambiado, al intentar salir **mamá lo detiene**
    («Pero muchacho, el dinero…»), le da **20 luntos** (aparecen junto a la moneda en el marcador) y
    Elián sigue en casa; al pulsar otra vez la puerta, fundido y aparece **en la puerta de su casa en
    Robledal** (no en mitad del pueblo).
  - **La casa de Elián por fuera en Robledal**: casa propia, distinta a las demás, con paredes blancas,
    **techo de madera a dos aguas** con caballete, **chimenea de ladrillo con humo animado**, dos
    **ventanas** con marco, alféizar y **flores de colores**, puerta con marco y pomo, escalón de piedra,
    **farol encendido** junto a la puerta, arbustos y camino de piedras hacia la plaza.
- **Parte 2 de "El inicio"** (sigue sola al salir de casa):
  - Misión **«Ve a la tienda y compra un franger»** con una pista sin dirección exacta:
    «Está junto a la plaza: pregunta por el toldo de rayas».
  - **Tienda de Vellambre** junto a la plaza, distinta a las casas: paredes de troncos, **toldo de
    rayas** rojas y crema, **cartel con un frasco** dibujado y **tarros de colores en la ventana**.
    Ya no hay vendedor en la calle.
  - Al pulsar F en la puerta se entra con un fundido corto a un **local de verdad**: mostrador al
    fondo, **don Isidro** detrás, estantes de madera con tarros y **telas colgadas**.
  - Ante el mostrador, F habla con don Isidro (guion del documento: bienvenida, franger, 15 luntos)
    y se abre el panel de la tienda, con el dinero y la moneda al lado. El **frasco de franger**
    cuesta 15: al comprarlo el marcador baja de **20 a 5 luntos**. También vende Poción (4),
    Ropa (12) y Escoba (25).
  - Al cerrar la tienda, Elián da las gracias e Isidro se despide («¡Que aproveche! Y dile a tu
    madre que la saludo.»).
  - Al salir de la tienda aparece el **encapuchado**: se queda quieto mirándolo un segundo y, al
    parpadear, ya no está. Elián: «Qué rara es la gente.». No tiene nombre.
  - La parte 2 termina con la misión **«Vuelve a casa con el franger»** y la nota de que la vuelta
    a casa, la escuela y los tutoriales llegan en la parte 3.
  - **Puerta de la casa en Robledal (paso A, probado)**: en la parte 2, al llegar a la puerta de su casa
    en la calle aparece «F: entrar en casa»; al pulsar F, fundido corto de 0,25 s y Elián entra a su
    casa (en el felpudo, con cámara cenital y sin techo). Dentro, junto a la puerta, sale «F: salir de
    casa» y al pulsar F vuelve a la puerta en Robledal. No cambia la misión («Vuelve a casa con el
    franger»), ni los 5 luntos, ni el franger de la mochila; la parte 3 sigue pendiente.
- **Dinero en pantalla**: el número con la **moneda de luna puntiaguda** (`lunto_cobre.png`) al lado,
  arriba a la derecha, y también en el panel de la tienda.
- Pueblo 3D del mismo mapa de `prueba-estilo`, con **estructuras más limpias** (filtro suave)
  y personas, árboles y rocas en **pixel art** (filtro nearest).
- **Menú estilo PC** al abrir: **Jugar**, **Controles**, **Salir**. Con **Esc** dentro del juego se abre
  la **pausa** (Reanudar, Controles, Volver al menú principal, Salir).
- **Controles que se pueden cambiar**: en el menú Controles eliges una acción y pulsas una tecla
  o un botón del mando. Se guarda en `user://controles.cfg` (no se sube a GitHub) y hay un botón
  **Restablecer** para dejarlo como al principio.
- **Movimiento relativo a la cámara y fluido**: W siempre va hacia donde mira la cámara, aunque la gires;
  acelera y frena con inercia.
- **Dos modos de cámara**:
  - **Libre**: la giras tú con Q / E, el stick derecho o manteniendo pulsado el botón derecho del ratón;
    la rueda del ratón o los gatillos acercan y alejan.
  - **Sigue** (tipo Mario 64): la cámara se coloca sola detrás de hacia dónde corres. El héroe no hace
    círculos raros mientras la cámara gira. Se cambia con **C** (o Y del mando).
- **Cámara cenital en interiores**: dentro de su casa o de la tienda la cámara pasa a una vista
  **cenital fija por cuarto** (estilo cuarto de muñecas, mira desde arriba con ángulo empinado de ≈74,5°
  y FOV 34): el cuarto entero cabe en pantalla, se ocultan el techo y las vigas del interior, y no se gira
  (Q/E, ratón, stick), no se hace zoom (rueda/gatillos), C no cambia de modo y el HUD dice «Cámara:
  cenital (interior)». W va al norte de la pantalla y D al este. Al entrar o salir hay un fundido corto de
  0,25 s. La casa y la tienda tienen **las 4 paredes completas hasta el techo** (también la pared de la
  puerta, que antes era baja) y, alrededor del cuarto en cenital, el suelo exterior se ve **negro** (fuera
  vuelve a verse el verde del campo).
- **Dibujo visto desde arriba en cenital**: dentro de casa o de la tienda las personas no usan el dibujo de
  pie (que desde arriba se veía plano), sino un **dibujo de pixel art visto desde arriba**, tumbado en el
  suelo: Elián (con ropa de salir y con ropa de dormir), su madre (con falda y delantal), su padre y don
  Isidro. Elián tiene 4 direcciones al caminar (abajo, lado y arriba, como los de pie); los demás,
  quietos, respiran y parpadean. Fuera del cuarto se sigue usando el dibujo de pie de siempre.
  Rehecho el 2026-12-18 (v2): silueta de persona vista desde arriba (cabeza de 10 px, hombros de 20,
  torso de 12, mangas con manos, piernas separadas con hueco y zapatos; el pelo va encima de los
  hombros y la cara solo asoma por delante) y hojas bien armadas (cada cuadro de 48×48 en su columna).
- **Cámara con colisión en exteriores**: fuera, la cámara sigue al héroe y no atraviesa las casas ni la
  tienda (raycast con margen de 0,3 m y mínimo de 0,7 m): se acerca rápido al chocar y se aleja despacio
  al quedar libre. Los vecinos, árboles, rocas y bordes del mapa **no** la frenan.
- **Esquive**: **Shift** (o B del mando). Dash rápido en la dirección en que te mueves (o hacia donde
  miras si estás quieto), con un saltito, y una espera corta antes de poder repetirlo.
- **Hablar con NPC** (en el pueblo, cuando sales de la casa): al acercarte aparece "F: hablar con ..."
  y te muestran 2 frases.

## Archivos de las partes 1 y 2

- `datos/inicio.json`: los guiones de "El inicio": "despertar" (con las opciones A/B), "cocina",
  "dinero" (los 20 luntos en la puerta), "tienda", "tras_franger" y "encapuchado".
- `datos/pueblo.json`: mapa, casas, vecinos (Marta, el sabio y el caballero) y la tienda
  (ahora con el frasco de franger a 15).
- `arte/heroe_dormir/`: los 6 dibujos del héroe en ropa de dormir (mismos nombres que `arte/heroe/`).
- `arte/otros/aldeano.png`: el padre; `arte/otros/tendero.png`: don Isidro (recoloreado de
  `aldeano.png`); `arte/otros/encapuchado.png`: el encapuchado (recoloreado de `mago.png`).
  Los tres son provisionales.
- `arte/tienda/cartel_frasco.png`: el cartel del frasco de la tienda (dibujado a mano en pixel art).
- `arte/ui/monedas/`: los luntos de cobre, plata y oro (los tres con luna puntiaguda) y `vista_monedas.png`.
- Todo lo demás de la casa y de la tienda está dentro de `scripts/prototipo.gd` (`_casa_interior`,
  `_casa_elian_pueblo`, `_animar_humo`, `_altura_suelo`, `_iniciar_guion`, `_cambiarse_de_ropa`,
  `_salir_de_casa`, `_poner_mision`, `_tienda_edificio`, `_tienda_interior`, `_entrar_tienda`,
  `_salir_de_tienda`, `_distancia_libre_camara`...).

## Cómo abrirlo

1. Abre **Godot 4.4.1** (el normal, no .NET).
2. Pulsa **Importar** y elige `pruebas/prototipo-0.1/project.godot`.
3. Pulsa **F5**.

Controles de fábrica: WASD o flechas para mover · Q / E o clic derecho giran la cámara · rueda del ratón
hace zoom · C cambia el modo de cámara · Shift esquiva · F habla (o pasa de frase) · Esc pausa / cerrar.
En las opciones del guion: ↑ / ↓ o W / S para elegir, `1` / `2` para elegir directo, F para aceptar.

Con mando: stick izquierdo mueve · stick derecho gira la cámara · gatillos hacen zoom · A habla ·
B esquiva · Y cambia la cámara.

## Pruebas automáticas

```sh
Godot_v4.4.1-stable_win64_console.exe --headless --path pruebas/prototipo-0.1 -- --prueba
```

Comprueba el menú, los controles que se cambian y se guardan, la parte 1 entera (guion, opciones A y B,
misiones, alturas de la casa, cocina, cambiarse, el dinero en la puerta y la salida al pueblo),
la parte 2 entera (tienda por fuera y por dentro, don Isidro, compra del franger de 20 a 5,
despedida, encapuchado y misión de volver a casa), que Elián sale por la puerta de su casa del pueblo
y que la casa tiene techo, chimenea y humo, el movimiento relativo a la cámara, la **cámara cenital**
interior (casa y tienda: fija por cuarto, sin techo, sin giro/zoom, controles según pantalla, etiqueta
y vuelta a la normal al salir, el **dibujo visto desde arriba** en cenital: quién lo usa, tumbado
en el suelo, animación al caminar, ropa de dormir y vuelta a los dibujos de pie) y la **colisión de cámara en exteriores** (la casa de Elián frena la
cámara fuera y la plaza abierta no), el **paso A** (aviso y F para entrar en casa en Robledal, aviso y
F para salir, cámara y techos, misión, luntos y franger intactos), el modo de cámara que sigue, el
esquive, la pausa, el diálogo y el panel de la tienda.
Al final imprime `PRUEBAS: 178 OK, 0 FALLOS`.

## Capturas

```sh
Godot_v4.4.1-stable_win64_console.exe --path pruebas/prototipo-0.1 -- --escena=parte2_tienda_fuera --captura=capturas/parte2_tienda_fuera.png
```

Escenas: sin escena (inicio), `menu`, `controles`, `pausa`, `girada`, `seguir`, `esquive`, `hablando`, `tienda`,
`parte1_dormitorio`, `parte1_opciones`, `parte1_cocina`, `parte1_armario`, `parte1_cambiada`, `parte1_salida`,
`parte2_salida_casa`, `parte2_casa_fuera`, `parte2_tienda_fuera`, `parte2_tienda_dentro`, `parte2_compra`
y `parte2_encapuchado`. (`parte1_salida` y `parte2_salida_casa` son la misma salida: Elián en la puerta
de su casa en Robledal.)

Escenas nuevas de la **cámara cenital** y del **paso A** (capturas `*_cenital.png`, `parte2_puerta_casa.png`):
`parte1_dormitorio_cenital`, `parte1_cocina_cenital`, `parte1_armario_cenital`, `parte1_cambiada_cenital`,
`parte2_tienda_dentro_cenital`, `parte2_compra_cenital`, `parte2_puerta_casa` y `parte2_casa_dentro_cenital`.
Las capturas `parte1_*` y `parte2_tienda_dentro`/`parte2_compra` que ya estaban son el **antes** (cámara
vieja); las que acaban en `_cenital` y las de la puerta son el **después**. En total hay 29 capturas.
Las capturas `*_cenital` se regeneraron además con el **dibujo visto desde arriba** en cenital (v2 rehecha el 2026-12-18).

## Música

Sin música todavía. La música del juego de PC la hará la IA, pero no con BeepBox y
pidiendo permiso antes de usar la skill de música.
