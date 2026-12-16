# Chilean TCG

Juego de cartas coleccionables para móvil con **leyendas, próceres y personajes populares de Chile**. Partidas rápidas contra la computadora en tres lugares de Chile, cartas con rarezas, sobres y armado de mazos. Hecho en **Godot 4** con **GDScript**.

**Jugar en el navegador:** https://cristomunozn.github.io/duelo-austral/
**APK para Android:** [chilean-tcg.apk](https://cristomunozn.github.io/duelo-austral/chilean-tcg.apk) (versión de prueba: Android pide permitir la instalación desde fuentes desconocidas)

| Menú | Partida | Colección | Detalle de carta |
|---|---|---|---|
| ![Menú](docs/capturas/menu.jpg) | ![Partida](docs/capturas/partida.jpg) | ![Colección](docs/capturas/coleccion.jpg) | ![Detalle](docs/capturas/detalle.jpg) |

> Las cartas aún usan arte provisorio (colores de su categoría e iniciales). Las ilustraciones se agregan dejando la imagen en `arte/cartas/` sin tocar código: ver [COMO_AGREGAR_CARTAS.md](COMO_AGREGAR_CARTAS.md).

## Cómo se juega

- Cada partida dura **6 turnos** y se juega en **3 lugares de Chile** elegidos al azar. En los turnos 1, 2 y 3 se revela un lugar nuevo, cada uno con su efecto (en Chiloé los mitos son más fuertes, en Rapa Nui solo caben 2 cartas, en el Valle del Elqui las habilidades se activan dos veces…).
- En cada turno tienes tanta **energía** como el número del turno. Juegas cartas boca abajo mientras te alcance.
- Al terminar el turno se revelan las cartas: **primero las de quien va ganando**, así que el orden importa.
- Gana quien tenga más poder en **2 de los 3 lugares**; si empatan, quien sume más poder total.
- Cada partida da **lucas** para abrir **sobres**: el Sobre de Leyendas (100 lucas, 4 cartas, la última Rara o mejor) o el Sobre Dorado (250 lucas, 5 cartas, la última Épica o mejor). Las repetidas se cambian por lucas.

## Contenido

- **48 cartas** en 4 categorías: Mitos (Trauco, Pincoya, Caleuche…), Históricos (Lautaro, Javiera Carrera, Gabriela Mistral…), Populares (El Huaso, La Tía del Completo, El Micrero…) y Androides (René Puente, Lad Cobra, JB The Voice…).
- **4 rarezas**: Común, Rara, Épica y Legendaria.
- **18 habilidades** (al revelar, constantes y de fin de turno) y **15 lugares** con 12 efectos distintos.
- Rival con **IA** que prueba combinaciones de cartas y zonas simulando la jugada.
- Colección, editor de mazo de 12 cartas, tienda de sobres y progreso guardado en el dispositivo.
- **Música y efectos de sonido originales**, sintetizados con `herramientas/generar_sonidos.py` (sin archivos de terceros). Se pueden apagar en Opciones.

## Agregar personajes

Las cartas y lugares están en `datos/cartas.json` y `datos/lugares.json`. Para agregar un personaje se copia un bloque, se cambian sus datos y se deja su imagen en `arte/cartas/<id>.png`. Si algo está mal escrito, el juego omite esa carta y muestra el error exacto al abrirse.

Guía completa, plantilla y lista de habilidades: **[COMO_AGREGAR_CARTAS.md](COMO_AGREGAR_CARTAS.md)**.

## Estructura

```
datos/            Cartas y lugares (JSON editable)
arte/             Ilustraciones de cartas y lugares
sonidos/          Música y efectos (generados por herramientas/generar_sonidos.py)
scripts/nucleo/   Reglas del juego, sin interfaz: partida, IA, catálogo, sobres, progreso
scripts/ui/       Pantallas y componentes (la carta se dibuja con _draw y escala a cualquier tamaño)
tests/            Tests de reglas, datos, economía y partidas simuladas
herramientas/     Simulador de balance, generador de sonidos e instalación de Godot para la CI
```

La lógica del juego (`scripts/nucleo/`) no depende de nodos ni de la interfaz: una partida es un objeto que se puede copiar, simular y probar. La IA usa esas copias para evaluar cada jugada posible, y los tests juegan partidas completas sin abrir ventanas.

## Ejecutar

1. Instala [Godot 4.7](https://godotengine.org/download) (versión estándar, no la de .NET).
2. Abre Godot, importa la carpeta del proyecto y presiona **F5**.

### Tests

```bash
godot --headless --path . -s res://tests/ejecutar_tests.gd
```

27 tests: reglas de cada habilidad y lugar, validación de los datos, probabilidades de los sobres, guardado del progreso y 140 partidas simuladas (incluye que la IA le gane a un jugador que juega al azar en al menos el 75 % de las partidas).

La CI además juega una partida completa **usando la interfaz** (seleccionar carta, tocar zona, terminar turno, pantalla de resultado), sin ventana:

```bash
godot --headless -- --pantalla=partida --autojugar=1 --captura=no.png
```

### Balance

```bash
godot --headless --path . -s res://herramientas/balance.gd -- --partidas=600
```

Simula partidas IA contra IA con mazos al azar y muestra el porcentaje de victorias de cada carta. Se usó para ajustar las cartas más débiles (con 800 partidas, todas quedan entre 45 % y 59 %).

## Exportar

| Destino | Cómo |
|---|---|
| Web | `godot --headless --export-release "Web" build/web/index.html` |
| Android | Proyecto → Exportar → Android (requiere el SDK de Android y JDK 17) |

La CI de GitHub Actions corre los tests, exporta la versión web y un **APK de Android** (firmado para pruebas) y publica ambos en GitHub Pages.

## Licencias

- Fuentes [Nunito](https://github.com/googlefonts/nunito) y [Lilita One](https://fonts.google.com/specimen/Lilita+One): SIL Open Font License (`fuentes/`).
- Personajes de mitología y figuras históricas chilenas de dominio público. Las ilustraciones que se agreguen deben tener permiso de uso.

## Autor

**Cristóbal Muñoz Neira** · [GitHub](https://github.com/cristomunozn) · [Portafolio](https://cristomunozn.github.io/portafolio/)
