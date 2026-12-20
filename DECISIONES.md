# Decisiones del juego de PC (Beyond the Crown)

Este archivo guarda lo que el usuario ya eligió, para que cualquiera que siga el proyecto
(una persona u otra IA) lo sepa sin preguntar de nuevo.

## Estilo visual: 3D con texturas pixeladas (elegido el 2026-12-16)

Se probó el mismo pueblo en tres estilos (carpeta `prueba-estilo/`, capturas en `prueba-estilo/capturas/`):

1. 2D tipo Minish Cap, con el tileset de Anokolisa.
2. **3D con texturas pixeladas** (como la imagen de la página de Godot): casas en 3D con texturas
   de pixel art, árboles y personas como dibujos que miran a la cámara, sombras y luces. **← ELEGIDO**
3. Estilo PS2: pocos polígonos, texturas borrosas, niebla.

Los tres se guardan como referencia ("por si acaso"); no se borran.

### Lo que pidió el usuario para el estilo elegido (hacerlo al construir el juego, no antes)
- **La cámara se tiene que poder mover** (girarla y acercarla/alejarla), no fija como en la prueba.
- **Que todo se mueva más fluido**: en la prueba el movimiento se siente algo trabado.
  Ideas: render a más resolución que 384x216 o con un SubViewport de píxeles grandes pero
  cámara y movimiento suaves (interpolación de física, `physics/common/physics_interpolation`),
  héroe con aceleración y frenado, y cámara que sigue con suavizado.
- **Menos pixelado, pero no todo** (pedido el 2026-12-16): los **personajes se quedan en pixel art**, pero
  las **estructuras** (casas, muros, castillos, terreno) deben verse más limpias. Cómo: dibujar el 3D a la
  resolución real de la pantalla (no a 384x216) para que los bordes de las casas salgan lisos; usar texturas
  de más resolución o con filtro suave en las estructuras; y dejar los personajes como dibujos de píxeles
  (Sprite3D con filtro "nearest"). Se puede elegir objeto por objeto qué se ve pixelado y qué no.

## Villanos (pedido el 2026-12-17)
- Macabros al estilo DreamWorks, **sin necesidad de que sea para niños**: el usuario es el único que va a jugar.
  Se puede hacer.

## Laboratorio de pruebas (creado el 2026-12-17)
- `pruebas/prototipo-0.1/` es un proyecto **aparte** para experimentar con lo de la versión 0.1
  (cámara movible, movimiento fluido, hablar con NPC y tienda con luntos) y para que la IA haga sus pruebas.
  **No es el juego** y no se mezcla con el juego real ni con `prueba-estilo/`.
- Tiene pruebas automáticas (`-- --prueba`) y capturas en `pruebas/prototipo-0.1/capturas/`.
- Música: todavía no tiene.

### Lo que salió de probar el laboratorio (pedido el 2026-12-17, ya corregido en el laboratorio)
- **El movimiento va según la cámara**: W siempre hacia donde mira la cámara, aunque la gires
  (antes W iba siempre al mismo lado del mundo y molestaba).
- **Dos modos de cámara** (se cambia con C o Y del mando):
  - **Libre**: la giras tú (Q/E, clic derecho o stick derecho) y haces zoom (rueda o gatillos).
  - **Sigue** (tipo Mario 64): se coloca sola detrás del héroe cuando corre, sin hacer círculos.
- **Esquive** (Shift o B del mando): dash rápido con saltito y espera corta.
- **Menú estilo PC**: menú principal (Jugar, Controles, Salir), pausa con Esc y menú de **Controles**
  donde se cambian teclas y botones del mando a gusto, con "Restablecer"; se guarda en `user://controles.cfg`.
  (Es parte de lo que ya estaba en `RESUMEN-PARA-MI.md`: menú completo con volumen, idioma, resolución
  y controles; en el laboratorio solo están los controles, falta volumen/idioma/resolución.)
- **Tiendas (para el juego real):** el mercader afuera es solo provisional del laboratorio.
  En el juego las tiendas tienen que tener **mejor diseño y ser tiendas de verdad**, como en Zelda
  (local propio, con su interior o su mostrador), no vendedores parados en la calle.
- Pruebas del laboratorio: **178 OK, 0 fallos** (Godot 4.4.1, 2026-12-18) y 29 capturas (21 de antes + 8 nuevas de la cámara cenital y la puerta de casa).

### Partes 1 y 2 de "El inicio" en el laboratorio (hechas el 2026-12-17; parte 3 pendiente)
- La **parte 1** (casa, misiones, cambiarse de ropa y dinero) y la **parte 2** (tienda, encapuchado, dinero)
  están hechas como prueba básica y **sin animaciones ni cinemáticas**. La **parte 3** (tutoriales y lo que
  falta: vuelta a casa, escuela) se hará cuando el usuario lo diga.
- **Casa de Elián en Robledal, cámara cenital y puerta de casa (hechas el 2026-12-18, pedidas por el usuario)**:
  - La casa tiene **exterior propio en el pueblo**, en `CASA_PUEBLO = (16, 0, 22)` (fachada en z=22, mira al
    sur; ocupa x 12–20, z 16–22). Paredes blancas, **techo de madera a dos aguas** con caballete, **chimenea
    de ladrillo con humo animado**, dos ventanas con marcos, alféizares y flores de colores, puerta con marco
    y pomo, escalón de piedra, farol encendido, arbustos y camino de piedras. El interior sigue en su celda
    aparte `CASA = (200, 0, 10)`.
  - Al salir de casa Elián aparece **en la puerta de su casa en Robledal** (`CASA_PUEBLO + (0, 0, 1.1)`), no en
    mitad del pueblo; `datos.inicio` es `(16, 23.1)`. Para hacer sitio a la casa se movieron el sabio a
    (21.6, 14.2), una roca a (10.3, 19.5) y dos árboles a (23.5, 29.8) y (10.5, 32.3).
  - **Cámara cenital en interiores (hecha el 2026-12-18; ajustada el mismo día tras el aviso del usuario)**:
    dentro de la casa o de la tienda la cámara pasa a una **vista cenital fija por cuarto** (estilo Minish Cap /
    cuarto de muñecas): `PITCH_CENITAL = 1.30` (≈74,5°), `FOV_CENITAL = 34.0` (`FOV_EXTERIOR = 45.0`), yaw 0,
    centro fijo `CASA + (0, 0.6, 0.7)` con distancia 29.0 en la casa y `TIENDA_INT + (0, 0.6, 0.8)` con
    distancia 19.0 en la tienda (medido para que el cuarto entero quepa en 16:9, incluidos el loft de 1,2 m, el
    armario y el estante de 2,9 m; el ángulo se subió de 64° a 74,5° y el FOV de 32 a 34 para ver el suelo
    hasta la pared sur ahora que es alta). Se ocultan el techo y las vigas del interior activo (`techos_casa`,
    `techos_tienda`: 5 piezas en la casa y 4 en la tienda) y se vuelven a mostrar al salir. En cenital no se
    gira (Q/E, ratón, stick), no se hace zoom (rueda/gatillos), C no cambia de modo y la etiqueta dice
    «Cámara: cenital (interior)». `_a_mundo` con yaw 0 deja W = norte (−z) y D = este (+x) según la pantalla.
    La mezcla usa `camara_cenital` (0 fuera, 1 dentro) con tasa `VEL_CENITAL = 8`; `delta == 0` hace snap
    (pruebas, `_reiniciar_camara`, `_iniciar_parte_1`). Al entrar o salir hay fundido corto de 0,25 s (como la
    tienda). Dentro no hace falta raycast.
  - **Casa y tienda completas y fondo negro (pedido del usuario el 2026-12-18)**: la **pared sur** de la casa
    (donde está la puerta) y la de la tienda ya **suben hasta el techo** como las demás (antes eran bajas de
    0,55 m a propósito para que la cámara vieja viera dentro); se conserva el hueco de la puerta con su marco y
    su colisión. El gran plano verde que rodea el mapa (`suelo_afuera`, `mat_afuera`) se cambia en la vista
    cenital por un material **negro sin luz** (`mat_afuera_negro`, `COLOR_AFUERA_CENITAL = #000000`, unshaded)
    para que alrededor del cuarto se vea negro como en los juegos de cuartos; al salir vuelve el verde
    (`COLOR_AFUERA = #2f6b26`). Se comprueba en las pruebas (fondo verde fuera, negro en cenital, verde al
    volver).
  - **Personajes vistos desde arriba en la vista cenital (pedido del usuario el 2026-12-18)**: el dibujo de
    pie es una tarjeta (`AnimatedSprite3D` con billboard fijo en Y) y desde ≈74,5° se veía casi de canto
    (plano). Ahora cada persona que puede verse en un cuarto tiene además un **dibujo propio visto desde
    arriba** (pixel art original, 48×48 por cuadro, 4 cuadros por hoja, contorno negro): Elián
    (`arte/heroe_cenital/` y `arte/heroe_dormir_cenital/`: `idle_*` y `andar_*` de abajo, lado y arriba;
    `Comun.frames_heroe_cenital(carpeta)`), su madre con falda y delantal (`arte/otros/cenital_aldeana.png`),
    su padre (`cenital_aldeano.png`) y don Isidro (`cenital_tendero.png`) con
    `Comun.frames_simple_cenital(nombre)`. En `_persona` se crea `DibujoCenital` (tumbado en el suelo con
    `rotation.x = -π/2`, a `CENITAL_Y = 0,04`, sin billboard y sin sombra proyectada) y `dibujos_cenitales`
    guarda los pares [de pie, cenital]; `_actualizar_techos()` enseña uno u otro según `_en_cenital()`
    (igual que oculta techos y pone el fondo negro). `_animar_heroe` anima los dos con la misma dirección
    de pantalla y el mismo saltito del esquive (`mirando_cenital`), y `_ropa_heroe(carpeta)` cambia a la vez
    la ropa de salir y la de dormir en ambos. Los vecinos de la calle y el encapuchado no lo necesitan (en
    cenital solo se ven los de dentro). Pruebas: quién se ve fuera / dentro / en la tienda, que el cenital
    va tumbado con sus animaciones, que Elián camina con la animación de arriba, que al salir vuelven los
    dibujos de pie y que la ropa de dormir también cambia el cenital. Capturas `*_cenital` regeneradas.
  - **Dibujos cenitales v2 (rediseño pedido por el usuario el 2026-12-18)**: la primera versión se
    rechazó («parece un minion, con el cuerpo duplicado para arriba y para abajo»). Tenía dos fallos:
    (1) el escritor de hojas colocaba los cuadros en vertical pero la hoja se declaraba horizontal
    (192×48), así que cada cuadro salía cortado y repetido; ahora cada cuadro de 48×48 se copia en su
    columna (se comprueba cuadro a cuadro con `check_cenital.py`); (2) el dibujo tenía la cabeza tan
    ancha como el torso y con la cara de frente. Diseño nuevo, visto de verdad desde arriba: cabeza de
    10 px (pelo con brillo y orejas; por delante solo asoma una franja de cara con la nariz; de
    espaldas, todo pelo y la nuca; de lado, la nariz a la derecha), hombros redondeados de 20 px, torso
    de 12 px, mangas de 3 px con manos, piernas de 4 px separadas por un hueco de 4 px (se ve el suelo)
    y zapatos de 5 px; la cabeza se dibuja al final, encima de los hombros. Lucía con falda acampanada
    y delantal. Mismas 15 hojas (48×48, 4 cuadros), mismas paletas y mismos nombres; 178 OK y las 7
    capturas `*_cenital` rehechas.
  - **Cámara con colisión (solo exteriores)**: fuera, el rayo sale de la cabeza del héroe hacia la cámara y
    los sólidos de la capa 2 (`CAPA_CAMARA`) lo frenan con 0,3 m de margen (mínimo 0,7 m). La casa de Elián,
    la tienda, su interior y las casas del pueblo llevan caja que bloquea la cámara (capa 2, o capa 3 si
    también es sólida para el jugador). Se acerca rápido (tasa 26) y se aleja despacio (tasa 9). Los bordes
    del mapa, vecinos, árboles, rocas y hoguera **no** frenan la cámara. Ya no hay topes `CAMARA_CASA` ni
    `CAMARA_TIENDA` (dentro la cámara es cenital fija).
  - **Paso A: puerta de la casa de Elián en Robledal (hecho el 2026-12-18)**: en la parte 2, con etapa
    `fuera`, junto a la puerta de su casa en la calle (`CASA_PUEBLO + (0, 0, 1.1)`, radio 1,6) sale
    «F: entrar en casa»; al pulsar F hay fundido corto (0,25 s) y Elián aparece dentro de casa en
    `CASA + (-2.0, 0, 5.55)` (en el felpudo, a 0,9 de la puerta, libre de mesa y banco), con cámara cenital
    y el techo oculto. Junto a la puerta de dentro sale «F: salir de casa»; al pulsar F vuelve a
    `CASA_PUEBLO + (0, 0, 1.1)` con la cámara exterior y los techos visibles. No cambia la misión
    («Vuelve a casa con el franger»), ni los 5 luntos, ni el franger; no hay diálogos nuevos (la parte 3
    sigue pendiente).
- Ahora **Jugar** arranca la parte 1 y sigue sola con la parte 2; para pruebas y capturas viejas del pueblo
  quedó `_modo_pueblo()`.
- **Interior de la casa de Elián** (en su celda aparte, `CASA = (200, 0, 10)`; el exterior está en Robledal):
  cocina abajo (altura 0); cuarto/loft arriba a 1,2 m; **5 escalones** en el lado este para bajar.
  4 paredes altas (hasta 4,6 m), incluida la **pared sur de la puerta** (ya no es baja), **techo de madera
  con vigas** y dos luces cálidas; en interiores la cámara es cenital fija y el techo se oculta (ver arriba).
  Muebles con cajas de colores simples: cama, mesita con vela, armario (donde se cambia), ventana, alfombra;
  en la cocina: lumbre de ladrillo con luz naranja que parpadea, mesa, banco, periódico y estante con tarros.
  Madre (`aldeana`) junto a la lumbre y padre (`aldeano`, provisional recoloreado de `aldeana.png`) sentado a la mesa.
- **Etapas**: `despertar` → `bajar` (misión "Baja a la cocina") → `cambiar` (misión "Ve a tu cuarto y cámbiate")
  → `salir` (misión "Ve a la tienda y compra un franger") → `fuera` (en Robledal; dentro de la tienda se
  controla con `en_tienda`).
- **Guion** en `datos/inicio.json` (claves "despertar" con opciones A/B, "cocina", "dinero", "tienda",
  "tras_franger" y "encapuchado"), interpretado por una cola de pasos
  (quién habla, texto, efecto opcional y opciones con sus ramas). Efectos: `levantarse` y `luntos` (20).
  Se elige con ↑ / ↓ o W / S, con `1` / `2`, o con F; durante el guion Esc no abre la pausa.
- **Misiones** arriba a la izquierda con "¡MISIÓN!" que brilla un momento al cambiar; la ayuda larga del HUD baja
  a la izquierda debajo. **Noticia** temporal arriba en el centro (se conserva el sistema, pero ya no se
  usa al salir de casa: se quitó el "FIN DE LA PARTE 1").
- **Cambiarse de ropa**: fundido a negro (0,4 s), cambia a los dibujos de `arte/heroe/` (ropa de salir),
  espera 0,25 s y fundido de vuelta (0,5 s). La ropa de dormir son 6 PNG en `arte/heroe_dormir/`.
- **Bloqueos antes de tiempo**: la puerta antes de cambiarse dice una línea de Elián ("Primero voy a ver qué quiere mamá"
  o "Todavía estoy en ropa de dormir..."); el armario antes de ver a mamá también.
- **Corrección del dinero (pedido por el usuario)**: los 20 luntos ya **no** se dan en la cocina. Elián sube,
  se cambia y, cuando intenta salir por la puerta, **mamá lo detiene** con el guion "dinero" («Pero muchacho,
  el dinero. Toma: 20 luntos…» y la nota de los 20 luntos en el marcador). Tras ese diálogo sigue en casa
  y con el control; al pulsar F otra vez en la puerta sale al pueblo. Hasta entonces `luntos = 0`.
- **Al salir**: fundido a negro, teletransporte a la **puerta de su casa en Robledal** (`CASA_PUEBLO + (0, 0, 1.1)`;
  `datos.inicio` = (16, 23.1)) y misión «Ve a la tienda y compra un franger» con la pista «Está junto a la plaza:
  pregunta por el toldo de rayas».
- **Dos ajustes al hacerlo**:
  - La **cocina** se dispara al pie de la escalera (z local entre 1,9 y 5,5, altura 0), no delante de la puerta
    (antes, al acercarse a la puerta de salida saltaba el diálogo de mamá).
  - Los **aldeanos ya no flotan**: `_persona` usaba 30 px de alto para ellos y ahora usa 15 (afecta a los del pueblo
    y a la madre).
- **Parte 2 en el laboratorio** (hecha el 2026-12-17, también sin animaciones ni cinemáticas):
  - **Tienda de Vellambre** en Robledal, en la fachada que mira al sur frente a la plaza: centro de la fachada
    `TIENDA_POS = (24, 0, 13.2)` (ocupa x 20–28, z 7,2–13,2). Fachada distinta: paredes de troncos, techo de
    madera, **toldo de rayas rojas y crema**, **cartel con un frasco** (`arte/tienda/cartel_frasco.png`) y
    **tarros de colores en la ventana**. Se quitó el mercader provisional de la calle (ya no hay vendedor
    en la calle) y se movieron al sabio y dos árboles que quedaban pegados a la tienda.
  - **Interior de la tienda** en un local aparte (`TIENDA_INT = (240, 0, 10)`): mostrador al fondo,
    **don Isidro** detrás (`arte/otros/tendero.png`, recoloreado de `aldeano.png`), estantes de madera con
    tarros de colores, estante lateral y **telas colgadas** en la pared izquierda, luz cálida. Al pulsar F
    en la puerta exterior se entra con un fundido corto; en el felpudo de dentro, F sale.
  - **Don Isidro y la compra**: ante el mostrador, F inicia el guion "tienda" (textos del documento) y al
    terminar se abre el **panel de la tienda** (título "Tienda de Vellambre") con el dinero y la moneda.
    Artículos: Poción (4), Ropa (12), Escoba (25) y **Frasco de franger (15)**. Al comprar el franger el
    marcador baja de 20 a 5; no deja comprar un segundo frasco. Al cerrar el panel, guion "tras_franger"
    («Elián toma el frasco y da las gracias.» / «¡Que aproveche! Y dile a tu madre que la saludo.»).
  - **Encapuchado**: al salir de la tienda con el franger aparece en la plaza (`ENCAPUCHADO_POS = (21.1, 0, 15.7)`,
    `arte/otros/encapuchado.png`, recoloreado de `mago.png`), quieto; guion "encapuchado": se ve mientras sale
    la narración y desaparece al pasar a «Qué rara es la gente.». No tiene nombre; solo sale una vez.
  - **Fin de la parte 2**: misión «Vuelve a casa con el franger» con la nota «La vuelta a casa, la escuela y
    los tutoriales llegan en la parte 3.».
  - **Dinero en el HUD**: el número con la **moneda de cobre** (`lunto_cobre.png`) al lado, arriba a la
    derecha; también en el panel de la tienda. El texto de las etiquetas es solo el número ("20", "5"...).
  - Los textos de la tienda, Isidro y el encapuchado se tomaron del guion `guiones/el-inicio.docx` (v2);
    el usuario puede corregirlos. Los vecinos nuevos del guion (unos 5 por la calle) no se añadieron aún.
- **Pendientes de las partes 1 y 2**: que el usuario mire las capturas nuevas (`parte1_*` y `parte2_*`) y
  diga qué ajustar; el padre, don Isidro y el encapuchado son provisionales; la ropa de dormir es una copia
  recoloreada del héroe (sin animación nueva).

## Guion e historia (2026-12-17)
- Los guiones los escribe el usuario en Word, en su carpeta `Documents\gabriel\juego Beyond the Crown\PC\Guion\`.
  La IA **no toca esos originales**: solo hace una **copia** corregida en `guiones/` del repo
  (el usuario avisa cuando termina un guion y la IA lo copia/actualiza allí).
- **Escena "El inicio"** (prólogo / hora 1, 10–15 min): versión corregida en `guiones/el-inicio.docx`
  y copia para leer/editar en `PC\Guion\el inicio - corregido v2.docx`. Es una escena de una versión futura,
  no de la 0.1. Estructura: despertarse → cocina (encargo del franger) → subir a cambiarse → dinero →
  paseo por el pueblo → tienda de Vellambre → encapuchado al salir → volver a casa → los amigos esperan
  frente a la escuela. (La v1 `el inicio - corregido.docx` quedó vieja y estaba abierta en Word; se usa la v2.)
- **Nombres ya fijados** (algunos normales y otros raros, mundo mágico; los eligió la IA porque el usuario lo pidió):
  - Pueblo: **Robledal**.
  - Protagonista (13 años): **Elián Corvalán** (puede quedar como nombre de ejemplo si el jugador escribe el suyo).
  - Padre: **Ramiro Corvalán**. Madre: **Lucía Corvalán**.
  - Tendero: **Isidro Vellambre** ("don Isidro"); su tienda es "la tienda de Vellambre".
  - Amigos: **Mateo Ardenval** (impulsivo, hablador) y **Alba Monteluna** (tranquila, lista).
  - El encapuchado: sin nombre hasta que la historia lo revele.
  - El **franger** es una raíz seca y picante, condimento típico de Robledal.
- **Reglas de juego de la escena (pedidas el 2026-12-17)**:
  - **El control siempre es del jugador**: cada vez que haya que ir a un lugar o hacer algo, el jugador
    camina, entra, abre y elige. No se resuelve con texto ni con pantalla negra automática.
  - **Cambiarse**: el jugador sube al cuarto, va al armario, pulsa F, pantalla negra un instante y aparece
    con la ropa de salir.
  - **Misión arriba a la izquierda**: mini mensaje cada vez que cambia el objetivo. Misiones:
    1) Baja a la cocina · 2) Ve a tu cuarto y cámbiate · 3) Ve a la tienda y compra un franger ·
    4) Vuelve a casa con el franger · 5) Ve a la escuela con tus amigos.
  - **Tutoriales**: el juego se pausa, muestra una imagen o mini vídeo de demostración (moverse, cámara,
    hablar), se vuelve al juego y el jugador lo hace. Salen una vez y se pueden repetir desde Controles.
  - **Pueblo**: unas 5 personas por la calle (ni vacío ni saturado) + tendero y familia; cada una con algo que decir.
  - **Tienda**: aspecto distinto a las demás casas (toldo de rayas, cartel del frasco, tarros en la ventana),
    local de verdad con mostrador y estantes. La indicación de dónde está es aproximada a propósito
    ("junto a la plaza") para que el jugador explore. Todas las casas deberían tener algo que las distinga.
  - **Dinero en pantalla**: el número con el dibujo de la moneda al lado (en el laboratorio: la moneda de
    cobre a la izquierda del número, arriba a la derecha, y también en el panel de la tienda).
    Monedas (diseño en `pruebas/prototipo-0.1/arte/ui/monedas/`):
    **las tres llevan una luna en el centro** (porque se llaman luntos) y se distinguen por el color:
    cobre, plata y oro. Había **dos versiones de la luna**; el usuario dejó solo la **más puntiaguda**
    (borró la subcarpeta `luna_puntiaguda/` y las tres monedas actuales son las de la luna puntiaguda).
    **Diseño confirmado como definitivo.**
    (En el Word de "El inicio" queda una línea que dice "cobre con hoja, plata con luna, oro con corona":
    hay que cambiarla a "luna en las tres" la próxima vez que se toque el guion.)
  - **Introducción (idea)**: darla en una clase, con un maestro o maestra explicando cómo se creó el mundo,
    la guerra, el tratado, los 5 reinos y los Visionarios.
- **Ideas canónicas de la escena**: el periódico que lee Ramiro menciona que desapareció un pueblo entero
  en el reino del norte (siembra del villano); la madre da 20 luntos, el frasco cuesta 15 y sobran 5;
  la tienda es un local con mostrador y estantes.
- **Quién escribe los diálogos**: el usuario escribe lo importante (familia, historia, encapuchado);
  la IA puede escribir los secundarios (vecinos, tendero, avisos) y el usuario corrige.
- **Guiones del pueblo (creados el 2026-12-19)**: en `PC\Guion\` (copias en `guiones\`) hay 8 documentos nuevos
  con el mismo formato que `la-escuela.docx` (recuadros amarillos para lo que falta por escribir):
  `robledal-mapa-del-pueblo.docx` (índice de lugares y personajes), `la-casa-de-elian-lugar.docx`,
  `la-calle-y-los-vecinos.docx`, `las-otras-casas-del-pueblo.docx`, `la-plaza-y-la-hoguera.docx`,
  `la-tienda-de-vellambre.docx`, `el-encapuchado-y-las-pistas.docx` y `robledal-misiones-y-avisos.docx`.
  No se tocaron los originales (`el inicio.docx`, `la escuela.docx`).
- **Desafíos de los pergaminos (idea del usuario, 2026-12-19; respuestas del mismo día)**:
  cada habilidad se desbloquea con un **pergamino** que se gana **en la misma prueba** (no se encuentra
  antes). Hay **50 magias x 6 habilidades = 300 desafíos** en total (Fuego 54, Agua 54, Tierra 60, Aire 48,
  Espíritu 84). **Los diseña la IA** (el usuario no los escribe). En una partida solo se cargan los **6 de
  la magia sorteada**; los otros 294 no existen en esa partida.
  - **Santuarios**: 6 por partida: **1 en la misma prueba donde desbloqueas tu magia** (la habilidad
    básica), **2 en tu pueblo natal** (en la historia de Elián, Robledal) y **3 repartidos en los demás
    reinos**, uno por reino, para obligar a explorar (los 3 se eligen cuando se decida el reino de
    Robledal: serán los que no sean el suyo ni Isla Brumosa, que es donde está la prueba de magia).
    El contenido del santuario se adapta a la magia que te tocó; el lugar es fijo.
  - **La Magia Común** (6 habilidades fijas) **no va con santuarios**: se gana con **pruebas normales en la
    escuela** (6 pruebas fijas, iguales para todos). Así el Grimorio de Vínculo junta 6 + 6 = 12.
  - **Bloqueo por orden**: si llegas a un santuario de una habilidad que aún no te toca (por ejemplo, el 6
    sin tener las anteriores), una **voz** te dice que eres muy débil para estar ahí todavía y no te deja
    pasar. La voz **es el propio santuario**, imbuido por una magia protectora para alejar a las personas
    malas; no es un personaje aparte. Sus frases cambian según el estado (te falta una habilidad / te toca
    / ya la tienes) y puede tener variaciones por raíz, pero no hace falta escribir 300 voces distintas.
  - **Pistas de los NPC**: los vecinos y la gente del mundo dan pistas de **dónde están los santuarios**
    (lugares, no magias: ellos no saben qué magia te tocó). Las pistas se actualizan según la siguiente
    habilidad que te falta.
  - Propuesta de la IA: no hacer 300 puzzles desde cero, sino **salas de prueba adaptadas a la magia** con
    piezas comunes por raíz y por tipo de habilidad (básica, movilidad/utilidad, defensa/control, zona,
    avanzada, definitiva) y variaciones por magia. La magia protectora del santuario es **magia antigua**
    (confirmado el 2026-12-19), distinta de las 50 jugables. Pendiente: decidir si los 300 se documentan uno
    a uno o con plantillas; y cuáles son los 3 reinos de los santuarios del mundo.
- **Enemigos según la magia sorteada (idea del usuario, 2026-12-19)**: muchas magias funcionan distinto
  contra distintos enemigos, así que el juego debe mostrar enemigos que encajen con la magia que te tocó.
  Propuesta de la IA para que sea viable: **5 familias por raíz** (Fuego, Agua, Tierra, Aire, Espíritu),
  cada una con varios tipos y variantes, más **enemigos neutros comunes** para todas las partidas; en una
  partida se cargan los de tu raíz + los neutros (no los de las otras raíces). La **Antimagia** (1%) se
  trata aparte: sus enemigos son seres mágicos a los que puede anular. La **Magia Común** es neutra y sirve
  contra todos, pero pega menos. Pendiente: decidir cuántos tipos por familia y si los enemigos de otras
  raíces aparecen alguna vez como jefes.
- **Villano y magia antigua (idea del usuario, 2026-12-19)**: el villano ahora quiere usar una **magia
  antigua** para destruir el mundo (el motivo se decide después). Mientras Elián recorre los reinos por
  misiones y santuarios, va descubriendo el plan; el **último reino** de la historia es donde se descubre.
  Conexión natural: la misma **magia antigua** que protege los santuarios (la voz que rechaza a los
  débiles) es la que el villano busca; así los santuarios sirven para las habilidades y para la trama.
  **Orden de los 5 reinos: fijo** (confirmado el 2026-12-19): el último reino de la historia es siempre el
  mismo, así el descubrimiento se escribe una sola vez; dentro de cada reino el jugador puede explorar
  libremente. **Los santuarios se debilitan** (idea del usuario, 2026-12-19): como el villano busca la
  misma magia antigua que los protege, van perdiendo fuerza; a decidir cómo se nota (la voz más débil, la
  puerta que falla, la luz que se apaga) y si afecta a las pruebas. Pendiente: el motivo del villano.
  - **Final (decidido por la IA a petición del usuario, 2026-12-19)**: **3 finales principales + 1 secreto**,
    atados a las decisiones del jugador y a los santuarios completados. Se mantiene la estructura del juego
    de Android (las dos manos del villano y el jefe final) pero con contenido nuevo adaptado al PC (la magia
    sorteada, el Grimorio y los santuarios); no se copian escenas tal cual. Se leyó el documento del juego
    de Android (`DOCUMENTO-JUEGO-ANDROID.md`, 2026-12-19): tiene 9 finales base + 8 de Visionario Divino
    (17 en total); en PC se reducen a 3 + 1 para poder hacerlos bien. Pendiente: escribir los finales.
- **Visión de los santuarios y final secreto (idea del usuario, 2026-12-19; decidido el mismo día)**: al
  completar cada santuario sale una **imagen o visión** con su historia (quién lo construyó, qué magia
  antigua lo protege), como un recuerdo; el santuario no es solo la recompensa de la habilidad. El **final
  secreto** pide **las dos cosas a la vez**: (1) las **6 visiones completas** (cada una tiene una parte
  opcional que hay que descubrir en su santuario: una inscripción, un eco, hablar con la voz antes de
  salir) y (2) la **decisión final de devolver la magia antigua** en vez de quedártela. Los otros 3 finales
  no dependen de esto. Las pistas de los NPC y la voz del santuario pueden ayudar con las partes opcionales,
  sin decirlo todo. Pendiente: cómo se completa cada visión y cómo se presenta la decisión final.
## Otras decisiones ya tomadas
- **Paleta (aprobada el 2026-12-18)**: la propuesta de `PC\Diseno\Paleta de colores - propuesta.docx`
  con el **azul de Elián cambiado a la opción B (índigo)**: base #4B5DAA, luz #7C8FE0, sombra #2E3B78.
  Copia en `diseno\paleta-de-colores-propuesta.docx`. Pendiente: probarla con Elián en una captura al programar.
- **Magias (aclarado el 2026-12-18)**: cada magia tiene **6 habilidades**. El **Grimorio de Vínculo**
  guarda **12 habilidades**: las 6 de tu magia propia + las 6 de la magia básica que te enseñaron.
  En juego, sin abrir el menú, solo se pueden usar **6**: 3 de tu magia propia (Ctrl+1/2/3) y 3 de la
  magia aprendida (Shift+1/2/3); las demás se cambian desde el libro en el menú. Hasta **50 magias**
  en total (propuesta: 21 que ya existían + 29 nuevas, incluida Antimagia) en `PC\Magia\Las
  50 magias - 6 habilidades (propuesta).docx`; copia en `diseno\las-50-magias-propuesta.docx`. Se
  organizan en 5 raíces (Fuego, Agua, Tierra, Aire, Espíritu).
  **Sorteo de tu magia (18/12/2026)**: al descubrir tu magia propia, las **49 magias normales tienen la
  misma probabilidad** (≈2,02% cada una) y la **Antimagia es la única con menos: 1%**. La **magia básica**
  que se enseña es la misma
  en todas las escuelas y es la **Magia Común**: neutra, sin raíz, con 6 habilidades propias (Chispazo Común,
  Mano de Maná, Escudito, Onda de Empuje, Farol de Maná, Torrente de Maná); está fuera del cupo de las 50
  magias de raíces. La **raíz Agua** se revisó el 18/12/2026
  porque Bruma, Lluvia y Burbuja se sentían repetidas: se cambiaron por Elixir, Aceite y Miel (quedan
  Marea, Escarcha, Veneno, Sangre, Coral, Tinta, Elixir, Aceite y Miel).
- **Cámara de interiores (2026-12-18, pendiente de programar)**: como en Mario Odyssey: al entrar a
  una tienda o cuarto, la cámara se queda fija en la puerta mirando hacia dentro (un plano por cuarto),
  en vez de cenital desde arriba. Así se usan los sprites normales de pie y no hacen falta los dibujos
  desde arriba.
- Hay que visitar los 5 reinos (Aurenmark, Valderach, Isla Brumosa, Cenizal, Mareluz).
- Skills aprobadas: ver `.claude/skills/LEEME.md`. Arte gratis de Anokolisa en `assets/`.
