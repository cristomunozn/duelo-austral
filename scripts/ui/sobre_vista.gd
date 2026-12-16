class_name SobreVista
extends Control
## Dibujo de un sobre de cartas: envoltorio metálico con bordes sellados,
## el logo del juego y el nombre del sobre. Las propiedades de abajo sirven
## para animarlo (sacudirlo, hacerlo brillar y rasgarlo) sin mover el nodo,
## así funciona igual dentro de un contenedor.

## [color claro, color oscuro, color del borde] de cada tipo de sobre.
const COLORES := {
	"leyendas": [Color("2b4a7a"), Color("101e2b"), Color("e8b04a")],
	"dorado": [Color("f3cf6e"), Color("9a6a1c"), Color("fff1c4")],
}

var tipo := Reglas.SOBRE_BASICO
## Halo alrededor del sobre (0 a 1) y su color.
var brillo := 0.0:
	set(v):
		brillo = v
		queue_redraw()
var color_brillo := Color.WHITE
## Franja de luz que cruza el sobre en diagonal (0 a 1; fuera de ese rango no se ve).
var reflejo := -1.0:
	set(v):
		reflejo = v
		queue_redraw()
## 0 = cerrado, 1 = la tira de arriba ya salió volando.
var rasgado := 0.0:
	set(v):
		rasgado = v
		queue_redraw()
var giro := 0.0:
	set(v):
		giro = v
		queue_redraw()
var desplazamiento := Vector2.ZERO:
	set(v):
		desplazamiento = v
		queue_redraw()
var escala := 1.0:
	set(v):
		escala = v
		queue_redraw()


func _init(tipo_sobre := Reglas.SOBRE_BASICO) -> void:
	tipo = tipo_sobre
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(queue_redraw)


func _draw() -> void:
	var w := size.x
	var h := size.y
	if w < 12 or h < 12:
		return
	var colores: Array = COLORES.get(tipo, COLORES[Reglas.SOBRE_BASICO])
	var centro := size / 2
	# Todo se dibuja alrededor del centro para poder girar y escalar.
	draw_set_transform(centro + desplazamiento, giro, Vector2(escala, escala))

	if brillo > 0.0:
		for i in 6:
			var r := w * (0.62 + i * 0.09)
			draw_circle(Vector2.ZERO, r, Color(color_brillo, brillo * 0.16 * (1.0 - i / 6.0)), true, -1.0, true)

	var corte := -h * 0.5 + h * 0.15   # línea donde se rasga
	var sello := h * 0.035              # alto del borde sellado (dientes)
	var abajo := _pieza(w, corte, h * 0.5, sello, false)
	_dibujar_pieza(abajo, colores, h)
	_dibujar_franjas(w, h * 0.5 - sello * 2.4, h * 0.5 - sello * 0.6, colores)

	# Ventana con el logo y nombre del sobre.
	var logo := Arte.reverso()
	var ancho := w * 0.78
	var alto := ancho * 0.91
	var ventana := Rect2(-ancho / 2, -h * 0.5 + h * 0.22, ancho, alto)
	draw_style_box(Estilo.caja(CartaVista.FONDO_REVERSO, int(w * 0.05), maxi(2, int(w * 0.012)), colores[2]), ventana.grow(w * 0.02))
	if logo:
		draw_texture_rect(logo, ventana, false)
	Estilo.cargar_fuentes()
	var fuente := Estilo.fuente_titulo
	var nombre: String = Reglas.SOBRES[tipo]["nombre"].to_upper().trim_prefix("SOBRE DE ").trim_prefix("SOBRE ")
	var tam := int(w * 0.13)
	var y := ventana.end.y + w * 0.05 + fuente.get_ascent(tam)
	var color_texto := Color("1b1407") if tipo == "dorado" else Color.WHITE
	draw_string_outline(fuente, Vector2(-w / 2, y), nombre, HORIZONTAL_ALIGNMENT_CENTER, w, tam, maxi(2, int(tam * 0.14)), Color(colores[1], 0.7))
	draw_string(fuente, Vector2(-w / 2, y), nombre, HORIZONTAL_ALIGNMENT_CENTER, w, tam, color_texto)
	var sub := "%d CARTAS" % int(Reglas.SOBRES[tipo]["cartas"])
	draw_string(fuente, Vector2(-w / 2, y + tam * 0.95), sub, HORIZONTAL_ALIGNMENT_CENTER, w, int(tam * 0.55), Color(color_texto, 0.8))

	if reflejo > 0.0 and reflejo < 1.0:
		_dibujar_reflejo(w, h)

	# Tira de arriba: se separa y sale volando al rasgar.
	var arriba := _pieza(w, -h * 0.5, corte, sello, true)
	var mover := Vector2(w * 0.35, -h * 0.45) * rasgado
	draw_set_transform(centro + desplazamiento + mover.rotated(giro) * escala, giro + rasgado * 0.7, Vector2(escala, escala))
	var alfa := 1.0 - rasgado
	if alfa > 0.01:
		_dibujar_pieza(arriba, colores, h, alfa)
		_dibujar_franjas(w, -h * 0.5 + sello * 0.6, -h * 0.5 + sello * 2.4, colores, alfa)
	draw_set_transform(Vector2.ZERO)


## Contorno de una parte del sobre entre y0 e y1 (coordenadas desde el centro).
## El borde exterior lleva dientes (sellado) y el corte, un zigzag fino.
func _pieza(w: float, y0: float, y1: float, sello: float, es_arriba: bool) -> PackedVector2Array:
	var puntos := PackedVector2Array()
	var dientes := 18
	var x0 := -w / 2
	# Borde superior
	for k in dientes + 1:
		var x := x0 + w * k / dientes
		if es_arriba:
			puntos.append(Vector2(x, y0 + (0.0 if k % 2 == 0 else sello)))
		else:
			puntos.append(Vector2(x, y0 + (0.0 if k % 2 == 0 else sello * 0.35)))
	# Borde inferior (de derecha a izquierda)
	for k in range(dientes, -1, -1):
		var x := x0 + w * k / dientes
		if es_arriba:
			puntos.append(Vector2(x, y1 + (0.0 if k % 2 == 0 else sello * 0.35)))
		else:
			puntos.append(Vector2(x, y1 - (0.0 if k % 2 == 0 else sello)))
	return puntos


func _dibujar_pieza(puntos: PackedVector2Array, colores: Array, h: float, alfa := 1.0) -> void:
	var tonos := PackedColorArray()
	for p in puntos:
		var t := clampf((p.y + h * 0.5) / h, 0.0, 1.0)
		var c: Color = (colores[0] as Color).lerp(colores[1], t)
		tonos.append(Color(c, alfa))
	draw_polygon(puntos, tonos)
	var cerrado := puntos.duplicate()
	cerrado.append(puntos[0])
	draw_polyline(cerrado, Color(colores[2], 0.85 * alfa), maxf(1.5, size.x * 0.01), true)


## Rayas horizontales del borde sellado.
func _dibujar_franjas(w: float, y0: float, y1: float, colores: Array, alfa := 1.0) -> void:
	for i in 4:
		var y := lerpf(y0, y1, i / 3.0)
		draw_line(Vector2(-w * 0.47, y), Vector2(w * 0.47, y), Color(colores[2], 0.35 * alfa), maxf(1.0, w * 0.006), true)


func _dibujar_reflejo(w: float, h: float) -> void:
	var x := lerpf(-w * 0.9, w * 0.9, reflejo)
	var ancho := w * 0.18
	var y0 := -h * 0.42
	var y1 := h * 0.42
	var inclinacion := w * 0.35
	var lim := w * 0.48
	var p := PackedVector2Array([
		Vector2(clampf(x + inclinacion, -lim, lim), y0), Vector2(clampf(x + inclinacion + ancho, -lim, lim), y0),
		Vector2(clampf(x + ancho, -lim, lim), y1), Vector2(clampf(x, -lim, lim), y1)])
	if absf(p[0].x - p[1].x) < 1.0 and absf(p[2].x - p[3].x) < 1.0:
		return
	draw_colored_polygon(p, Color(1, 1, 1, 0.16))
