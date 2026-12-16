# Beyond the Crown: mi resumen

*Para leerlo con calma y apuntar ideas nuevas. Hecho el 16 de diciembre de 2026.*

---

## 1. Lo que ya tengo

**El juego de Android está terminado (versión 1.0.0).**

- Es un juego de pelea de lado, en pixel art.
- Hay dos apps: la de mis amigos y la mía de pruebas ("BtC Pruebas"). La de pruebas tiene "Ver escenas", "Probar una etapa" e "Historia a mi gusto".
- La historia tiene 11 capítulos, 3 escuelas, 22 magias, 15 Magic Canes, 8 varas malditas y 5 reinos con su propia música.
- Hay jefes, las dos manos del villano (Garran y Sorel), el villano final y muchos finales distintos.
- Hay un tráiler de 53 segundos.
- Todo está explicado en `DOCUMENTO-JUEGO-ANDROID.md` (en el repositorio de Android).

**El juego de PC está empezando.**

- Tengo una prueba de estilo: el mismo pueblo en 2D, en 3D pixelado y en estilo PS2.
- **Elegí el 3D pixelado.**
- Tengo 73 skills instaladas y el paquete de arte gratis de Anokolisa.

**Dónde está cada cosa (en GitHub):**

| Repositorio | Qué hay |
|---|---|
| `beyond-the-crown-pc-y-android` | El juego de Android. El trabajo está en la rama `claude/project-thread-bafnin`. |
| `Beyond-the-Crown-pc-` | El juego de PC: la prueba de estilo, las skills, el arte y las decisiones. |

**Lo que guardo yo (NO está en GitHub):**

- `claves-android.zip`: la llave para firmar la app y su contraseña. **No la pierdas**: sin ella no se puede actualizar la app que ya tienen mis amigos.
- El tráiler y las apps (`.apk`).

---

## 2. El mundo (para recordar)

- **5 reinos** con banderas inventadas, cada uno inspirado en un lugar real:

  | Reino | Inspirado en | Capital |
  |---|---|---|
  | Aurenmark | Madrid y Castilla | — |
  | Valderach | Alpes suizos | Cumbrealta |
  | Isla Brumosa | Irlanda | — |
  | Cenizal | Nápoles y el volcán Vesubio | Ascuaria |
  | Mareluz | Zona Colonial de Santo Domingo | Puerto Coral |

- **La historia del mundo:** hubo una guerra entre los reinos y luego un tratado de paz. Los primeros 5 Visionarios Divinos fueron los 5 reyes. Se puede cruzar a otro reino en paz, pero no para pelear.
- **3 escuelas:** Easton, Walkis y Saint Ars.
- **Las líneas mágicas** van de 1 a 3:
  - Todos tienen una vara.
  - Una **Magic Cane** es una de las 15 varas legendarias, y solo elige a alguien con 3 líneas.
  - Las **8 varas malditas** nacieron del sufrimiento de la guerra.
- **El villano** es un Visionario Divino que traiciona a los demás. Ninguna Magic Cane le hizo caso, así que creó una maldita y prepara un hechizo para que las 15 le obedezcan.

---

## 3. El juego de PC: lo que ya decidí

- **Estilo: 3D con texturas pixeladas**, como la imagen de la página de Godot.
  - La cámara **se podrá mover**: girar, acercar y alejar.
  - El movimiento será **más fluido**, porque en la prueba se sentía trabado.
  - **Menos pixelado, pero no todo:** los personajes siguen en pixel art, y las casas, los muros y el terreno se ven más limpios.
- **Motor:** Godot 4.4.1. Se juega con teclado y con mando, y todos los botones se pueden cambiar.
- **6 magias equipadas:** 3 de mi propia magia y 3 elegidas entre 6 que me enseñan. Sirven para puzles y para llegar a zonas nuevas.
  - Mi magia: **Ctrl + 1, 2, 3**.
  - La magia aprendida: **Shift + 1, 2, 3**.
  - Con mando: **LB + X/Y/B** y **RB + X/Y/B**.
  - En el menú de objetos hay un **libro de magias** para cambiarlas cuando quiera.
- **Moneda: los luntos.** Hay de cobre, plata y oro, con una luna.
- **"Segunda Piel" ahora se llama "Resonancia".**
- **Tiendas que funcionan:** ropa, medicinas, mejoras y escobas mejores.
- **Relaciones:** lo que pasa depende de con quién hable. Hay que hablar con la gente del pueblo.
- **Visitar los 5 reinos**, cada uno por un motivo distinto.
- **Nacer en cualquiera de los 5 reinos** y poder entrar a una academia de otro reino.
- **Descubrir mi magia y mi varita** en una prueba.
- **Un mapa muy grande:** cada historia dura **7 u 8 horas como mínimo**.
- **Villanos macabros al estilo DreamWorks**, pero para niños.
- **Logros tipo platino:** de 30 a 40, pocos y difíciles.
- Un menú de configuración completo: volumen, idioma, resolución y controles.
- Una introducción buena, pero corta.
- La IA me enseña a hacer el juego desde cero, con una lección en cada versión.
- La IA hace la música, **pero no con BeepBox**. Tiene que pedirme permiso antes de usar la skill de música.

---

## 4. Lo que todavía tengo que decidir

- [ ] **Un nombre nuevo para la "Coronación"** (el poder de la Magic Cane). No me gustaron Teofanía, Epifanía, Manifestación ni El Clamor del Dios.
- [ ] **Por qué hay que ir a cada uno de los 5 reinos.**
- [ ] **Las academias.** Propuesta: Easton en Aurenmark, Walkis en Valderach y Saint Ars en Mareluz. Isla Brumosa sería para la prueba de magia y vara, y Cenizal para forjar varas.
- [ ] **Cómo se desbloquean las habilidades de la magia.** Propuesta: con **pergaminos** que se ganan en pruebas y mazmorras, y el nivel solo sube la fuerza.
- [ ] **El combate.** Como en Zelda, con esquivas, las 6 magias y jefes con ataques propios. La IA propondrá algo parecido al capítulo 17 de Black Clover.
- [ ] **Cuándo empezar la versión 0.1.** Por ejemplo: un pueblo 3D con cámara libre, hablar con la gente y una tienda con luntos.

---

## 5. Mis ideas nuevas

*(Apunto aquí lo que se me ocurra para dárselo a la IA.)*

-
-
-

---

## 6. Cómo empezar con la otra IA

1. Conecto los dos repositorios de GitHub.
2. Le digo: **"Lee el archivo TRASPASO.md y sigue con el juego de PC."**
3. Para que empiece una versión, digo **"comienza"** y el número. Por ejemplo: **"comienza 0.1"**.
4. Si solo quiero planear, digo **"organiza"** o **"dime si entendiste"**. Así no programa todavía.
5. Si me habla en inglés, le recuerdo que me hable en español.

**Para abrir el juego en mi PC:**

1. Descargo **Godot 4.4.1** (la versión normal, no la ".NET") de godotengine.org.
2. Abro Godot, pulso **"Importar"** y elijo el archivo `project.godot` del juego.
   - La prueba de estilo está en `prueba-estilo/project.godot`.
   - El juego de Android está en `pelea-android/project.godot`.
3. Pulso **F5** para jugar.
