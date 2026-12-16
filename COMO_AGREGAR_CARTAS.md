# Cómo agregar personajes (cartas)

Todas las cartas están en **`datos/cartas.json`** y sus imágenes en **`arte/cartas/`**. No hay que tocar código.

## En 3 pasos

1. **Copia un bloque** de `datos/cartas.json`, pégalo al final de la lista (antes del `]`) y separa los bloques con una coma.
2. **Cambia sus datos**: id, nombre, categoría, rareza, costo, poder y habilidad.
3. **Agrega la imagen** en `arte/cartas/` con el mismo nombre que el id: `arte/cartas/la_llorona.png` (también sirve `.jpg` o `.webp`).

Abre el juego y ve a **Colección**: la carta nueva aparece ahí. Para usarla en el mazo antes de que te salga en un sobre, usa **Opciones → Desbloquear todas las cartas**.

### Plantilla

```json
{"id": "la_llorona", "nombre": "La Llorona", "categoria": "mito", "rareza": "rara", "costo": 3, "poder": 3, "habilidad": "debilitar_rivales_aqui", "valor": 1, "frase": "Se escucha su llanto cerca de los esteros."}
```

## Campos

| Campo | Obligatorio | Qué poner |
|---|---|---|
| `id` | Sí | Único, en minúsculas, con números y `_` (sin espacios ni tildes): `el_trauco`, `abuela_2` |
| `nombre` | Sí | Como se ve en la carta: `"El Trauco"` |
| `categoria` | Sí | `mito`, `historico`, `popular` o `androide` |
| `rareza` | Sí | `comun`, `rara`, `epica` o `legendaria` |
| `costo` | Sí | Energía necesaria para jugarla, de 1 a 6 |
| `poder` | Sí | Poder base, de 0 a 30 |
| `habilidad` | No | Una de la tabla de abajo. Si no tiene, `"ninguna"` |
| `valor` | Si hay habilidad | El número de la habilidad (el `N` de la tabla) |
| `frase` | No | Texto de ambientación que se ve al ampliar la carta |
| `imagen` | No | Otro nombre de archivo, si no quieres usar el id: `"trauco_v2.png"` |
| `texto` | No | Reemplaza el texto automático de la habilidad (la regla sigue siendo la de `habilidad`) |

## Habilidades disponibles

**Al revelar** (se activan una vez, cuando la carta se da vuelta):

| habilidad | Qué hace |
|---|---|
| `potenciar_aliados_aqui` | Tus otras cartas en esta zona ganan +N de poder |
| `potenciar_aliados_otras` | Tus cartas en las otras zonas ganan +N |
| `potenciar_todos_aliados` | Todas tus otras cartas en juego ganan +N |
| `potenciar_categoria` | Tus otras cartas de la misma categoría ganan +N |
| `debilitar_rivales_aqui` | Las cartas rivales en esta zona pierden N |
| `debilitar_rival_mas_fuerte` | La carta rival más fuerte de esta zona pierde N |
| `robar` | Robas N cartas |
| `energia_extra` | Tienes +N de energía el próximo turno |
| `crecer_si_sola` | Si es tu única carta en esta zona, gana +N |
| `crecer_por_aliado` | Gana +N por cada otra carta tuya en esta zona |
| `crecer_por_rival` | Gana +N por cada carta rival en esta zona |
| `crecer_si_perdiendo` | Si vas perdiendo en esta zona, gana +N |

**Constantes** (funcionan mientras la carta está en juego):

| habilidad | Qué hace |
|---|---|
| `aura_aliados_aqui` | Tus otras cartas en esta zona tienen +N |
| `aura_rivales_aqui` | Las cartas rivales en esta zona tienen −N |
| `aura_categoria` | Tus otras cartas de la misma categoría tienen +N (en todas las zonas) |
| `aura_todos_aliados` | Todas tus otras cartas tienen +N |
| `fuerte_si_lleno` | +N si llenas la zona con cartas tuyas |

**Fin de turno**:

| habilidad | Qué hace |
|---|---|
| `crecer_cada_turno` | Gana +N al final de cada turno |

¿Quieres una habilidad nueva? Se agrega en `scripts/nucleo/reglas.gd` (nombre y texto) y en `scripts/nucleo/partida.gd` (qué hace).

## Imágenes

- Formatos: **PNG, JPG o WebP**.
- Tamaño recomendado: **800 × 800 px** (cuadrada) o vertical 3:4. La imagen se recorta para llenar el recuadro de la carta, así que deja la cara del personaje **en el centro o en la mitad de arriba**.
- Sin imagen, la carta usa un arte provisorio con los colores de su categoría y las iniciales del nombre, así que puedes agregar personajes primero y las imágenes después.
- Si usas imágenes de internet o hechas con IA, revisa que puedas usarlas (licencia o derechos), sobre todo si vas a publicar el juego.

Los lugares funcionan igual: `datos/lugares.json` y sus imágenes (opcionales) en `arte/lugares/<id>.png`.

## Efectos de lugares

| efecto | Qué hace |
|---|---|
| `ninguno` | Sin efecto |
| `bono_categoria` | Las cartas de la `categoria` indicada tienen +N aquí |
| `bono_costo_alto` | Las cartas de costo 5 o más tienen +N aquí |
| `bono_costo_bajo` | Las cartas de costo 1 o 2 tienen +N aquí |
| `al_jugar_modificar` | Las cartas jugadas aquí ganan N (o pierden, si N es negativo) |
| `al_jugar_robar` | Al jugar una carta aquí, robas una carta |
| `capacidad` | Solo caben N cartas por jugador |
| `cierra_tras_turno` | No se puede jugar aquí después del turno N |
| `doble_revelar` | Las habilidades «Al revelar» de las cartas jugadas aquí se activan dos veces |
| `fin_turno_poder` | Al final de cada turno, las cartas aquí ganan N (o pierden, si N es negativo) |
| `al_revelar_todos_roban` | Al revelarse el lugar, ambos jugadores roban N cartas |
| `energia_por_zona` | Al final de cada turno, quien gane aquí tiene +N de energía el próximo turno |

## Si algo está mal

Si una carta tiene un error (por ejemplo, una rareza mal escrita), **el juego la omite y muestra un aviso al abrirse** con el problema exacto, por ejemplo:

> Carta «la_llorona»: la rareza debe ser una de: comun, rara, epica, legendaria.

Los tests también revisan los datos: `godot --headless --path . -s res://tests/ejecutar_tests.gd`.

## ¿Quedó muy fuerte o muy débil?

Como referencia, una carta sin habilidad tiene más o menos **poder = costo × 1,5 + 0,5** (costo 1 → 2, costo 3 → 5). Con habilidad, el poder baja según lo buena que sea.

Para comprobarlo, simula cientos de partidas y mira qué tan seguido gana cada carta (lo ideal es entre 45 % y 55 %; las legendarias pueden quedar algo más arriba):

```bash
godot --headless --path . -s res://herramientas/balance.gd -- --partidas=600
```
