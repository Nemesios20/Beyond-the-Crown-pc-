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

## Otras decisiones ya tomadas
- Motor: Godot 4.4.1. Moneda: "luntos" (cobre, plata y oro).
- La Segunda Piel se llama **Resonancia**. La Coronación necesita otro nombre (pendiente).
- Magias: 3 propias (Ctrl+1/2/3) y 3 aprendidas (Shift+1/2/3); con mando LB/RB + X/Y/B.
  Libro de magias en el menú de objetos para cambiarlas en cualquier momento.
- Hay que visitar los 5 reinos (Aurenmark, Valderach, Isla Brumosa, Cenizal, Mareluz).
- Skills aprobadas: ver `.claude/skills/LEEME.md`. Arte gratis de Anokolisa en `assets/`.
