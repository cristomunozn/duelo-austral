class_name CartaVista
extends Control
## Dibujo de una carta a cualquier tamaño: marco del color de su rareza,
## ilustración (o arte provisorio), costo, poder y nombre.

signal tocada(vista: CartaVista)

const PROPORCION := 1.4   # alto / ancho

var def: CartaDef
## Poder a mostrar (puede diferir del poder base por habilidades o lugares).
var poder := 0
var boca_abajo := false
var seleccionada := false
var bloqueada := false
var pendiente := false
## Dato que se entrega al arrastrar la carta (null = no se puede arrastrar).
var arrastre: Variant = null
var uid := 0

var _presionada := false
var _donde_presiono := Vector2.ZERO


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	custom_minimum_size = Vector2(100, 140)
	resized.connect(_al_cambiar_tamano)


func configurar(carta: CartaDef, poder_actual := -999) -> CartaVista:
	def = carta
	poder = carta.poder if poder_actual == -999 else poder_actual
	queue_redraw()
	return self


func _al_cambiar_tamano() -> void:
	pivot_offset = size / 2
	queue_redraw()


func _gui_input(evento: InputEvent) -> void:
	if evento is InputEventMouseButton and evento.button_index == MOUSE_BUTTON_LEFT:
		if evento.pressed:
			_presionada = true
			_donde_presiono = evento.global_position
		elif _presionada:
			_presionada = false
			# Si el dedo se movió mucho fue un desplazamiento (scroll), no un toque.
			if evento.global_position.distance_to(_donde_presiono) < 18:
				tocada.emit(self)
				accept_event()


func _notification(what: int) -> void:
	if what == NOTIFICATION_DRAG_END:
		_presionada = false


func _get_drag_data(_pos: Vector2) -> Variant:
	if arrastre == null:
		return null
	_presionada = false
	var copia := CartaVista.new().configurar(def, poder)
	copia.size = size
	copia.position = -size / 2
	copia.modulate.a = 0.9
	copia.scale = Vector2(1.08, 1.08)
	var contenedor := Control.new()
	contenedor.add_child(copia)
	set_drag_preview(contenedor)
	return arrastre


func _draw() -> void:
	var w := size.x
	var h := size.y
	if w < 12 or h < 12:
		return   # todavía sin tamaño
	var radio := w * 0.07
	if boca_abajo or def == null:
		_dibujar_reverso(w, h, radio)
		return

	var colores: Array = Estilo.COLOR_CATEGORIA.get(def.categoria, [Estilo.PANEL_CLARO, Estilo.PANEL])
	var color_rareza: Color = Estilo.COLOR_RAREZA.get(def.rareza, Color.WHITE)
	var fuente := get_theme_default_font()
	var grosor := maxf(2.0, w * 0.035)

	if seleccionada:
		draw_style_box(Estilo.caja(Estilo.ACENTO, int(radio * 1.4)), Rect2(-5, -5, w + 10, h + 10))
	draw_style_box(Estilo.caja(colores[1], int(radio), int(grosor), color_rareza), Rect2(0, 0, w, h))

	# Ilustración
	var m := grosor + w * 0.025
	var arte := Rect2(m, m, w - 2 * m, h * 0.7 - m)
	var tex := Arte.de_carta(def)
	if tex:
		_dibujar_cubriendo(tex, arte)
	else:
		_dibujar_arte_provisorio(arte, colores, fuente)

	# Nombre
	var banda := Rect2(m, arte.end.y, w - 2 * m, h - m - arte.end.y)
	var tam_nombre := int(clampf(w * 0.105, 10, 34))
	var medida := fuente.get_multiline_string_size(def.nombre, HORIZONTAL_ALIGNMENT_CENTER, banda.size.x - 4, tam_nombre, 2)
	var y := banda.position.y + (banda.size.y - medida.y) / 2 + fuente.get_ascent(tam_nombre)
	draw_multiline_string(fuente, Vector2(banda.position.x + 2, y), def.nombre, HORIZONTAL_ALIGNMENT_CENTER,
		banda.size.x - 4, tam_nombre, 2, Estilo.TEXTO)

	# Costo (arriba a la izquierda) y poder (abajo a la derecha de la ilustración)
	var r := w * 0.13
	_insignia(Vector2(m + r * 0.85, m + r * 0.85), r, Estilo.ENERGIA, str(def.costo), Color.WHITE, fuente)
	var color_poder := Color.WHITE
	if poder > def.poder:
		color_poder = Color("b8ffcf")
	elif poder < def.poder:
		color_poder = Color("ffc0c0")
	_insignia(Vector2(w - m - r * 0.85, arte.end.y - r * 0.2), r * 1.08, Estilo.PODER, str(poder), color_poder, fuente)

	# Gema de rareza
	var g := Vector2(w - m - w * 0.09, m + w * 0.09)
	var t := w * 0.055
	var rombo := PackedVector2Array([g + Vector2(0, -t), g + Vector2(t, 0), g + Vector2(0, t), g + Vector2(-t, 0)])
	draw_colored_polygon(rombo, color_rareza)
	draw_polyline(rombo + PackedVector2Array([rombo[0]]), Color(0, 0, 0, 0.6), maxf(1.0, w * 0.012), true)

	if pendiente:
		draw_rect(Rect2(0, 0, w, h), Color(0.1, 0.35, 0.5, 0.28))
		draw_style_box(_contorno(Estilo.ENERGIA, radio, 3), Rect2(0, 0, w, h))
	if bloqueada:
		draw_style_box(Estilo.caja(Color(0.03, 0.04, 0.06, 0.72), int(radio)), Rect2(0, 0, w, h))


func _insignia(centro: Vector2, r: float, color: Color, texto: String, color_texto: Color, _fuente: Font) -> void:
	Estilo.cargar_fuentes()
	var fuente := Estilo.fuente_titulo
	draw_circle(centro, r + maxf(1.5, r * 0.12), Color(0, 0, 0, 0.55), true, -1.0, true)
	draw_circle(centro, r, color, true, -1.0, true)
	var tam := int(r * 1.25)
	var base := centro.y + (fuente.get_ascent(tam) - fuente.get_descent(tam)) / 2
	var pos := Vector2(centro.x - r, base)
	draw_string_outline(fuente, pos, texto, HORIZONTAL_ALIGNMENT_CENTER, r * 2, tam, maxi(2, int(r * 0.18)), Color(0, 0, 0, 0.6))
	draw_string(fuente, pos, texto, HORIZONTAL_ALIGNMENT_CENTER, r * 2, tam, color_texto)


func _dibujar_cubriendo(tex: Texture2D, destino: Rect2) -> void:
	var ts := tex.get_size()
	var proporcion := destino.size.x / destino.size.y
	var region: Rect2
	if ts.x / ts.y > proporcion:
		var ancho := ts.y * proporcion
		region = Rect2((ts.x - ancho) / 2, 0, ancho, ts.y)
	else:
		var alto := ts.x / proporcion
		region = Rect2(0, (ts.y - alto) * 0.25, ts.x, alto)
	draw_texture_rect_region(tex, destino, region)


func _dibujar_arte_provisorio(arte: Rect2, colores: Array, fuente: Font) -> void:
	var claro: Color = colores[0]
	var oscuro: Color = colores[1]
	var esquinas := PackedVector2Array([arte.position, Vector2(arte.end.x, arte.position.y), arte.end, Vector2(arte.position.x, arte.end.y)])
	draw_polygon(esquinas, PackedColorArray([claro.lightened(0.15), claro, oscuro.lightened(0.1), oscuro.lightened(0.25)]))
	var centro := arte.get_center() + Vector2(0, arte.size.y * 0.04)
	draw_circle(centro, arte.size.x * 0.34, Color(1, 1, 1, 0.08), true, -1.0, true)
	draw_arc(centro, arte.size.x * 0.34, 0, TAU, 48, Color(1, 1, 1, 0.18), maxf(1.0, arte.size.x * 0.012), true)
	fuente = Estilo.fuente_titulo
	var texto := Arte.iniciales(def.nombre)
	var tam := int(arte.size.x * 0.3)
	var base := centro.y + (fuente.get_ascent(tam) - fuente.get_descent(tam)) / 2
	draw_string(fuente, Vector2(arte.position.x, base), texto, HORIZONTAL_ALIGNMENT_CENTER, arte.size.x, tam, Color(1, 1, 1, 0.85))


## Color del fondo del logo (arte/reverso.jpg), para que se funda con la carta.
const FONDO_REVERSO := Color("101e2b")


func _dibujar_reverso(w: float, h: float, radio: float) -> void:
	var grosor := maxf(2.0, w * 0.035)
	var logo := Arte.reverso()
	var fondo := FONDO_REVERSO if logo else Color("1c2233")
	draw_style_box(Estilo.caja(fondo, int(radio), int(grosor), Estilo.ACENTO.darkened(0.35)), Rect2(0, 0, w, h))
	var dentro := Rect2(w * 0.08, w * 0.08, w * 0.84, h - w * 0.16)
	draw_style_box(_contorno(Estilo.ACENTO.darkened(0.45), radio * 0.6, maxi(1, int(w * 0.012))), dentro)
	var c := Vector2(w / 2, h / 2)
	if logo:
		# Rombos dorados arriba y abajo, y el logo centrado.
		var g := w * 0.045
		for y in [dentro.position.y + w * 0.1, dentro.end.y - w * 0.1]:
			var p := Vector2(c.x, y)
			draw_colored_polygon(PackedVector2Array([p + Vector2(0, -g), p + Vector2(g, 0), p + Vector2(0, g), p + Vector2(-g, 0)]),
				Estilo.ACENTO.darkened(0.3))
		var ts := logo.get_size()
		var ancho := w * 0.8
		var alto := ancho * ts.y / ts.x
		draw_texture_rect(logo, Rect2(c.x - ancho / 2, c.y - alto / 2, ancho, alto), false)
		return
	var t := w * 0.2
	var rombo := PackedVector2Array([c + Vector2(0, -t * 1.3), c + Vector2(t, 0), c + Vector2(0, t * 1.3), c + Vector2(-t, 0)])
	draw_colored_polygon(rombo, Estilo.COPIHUE.darkened(0.2))
	draw_polyline(rombo + PackedVector2Array([rombo[0]]), Estilo.ACENTO.darkened(0.2), maxf(1.0, w * 0.02), true)


func _contorno(color: Color, radio: float, ancho: int) -> StyleBoxFlat:
	var s := Estilo.caja(Color.TRANSPARENT, int(radio), ancho, color)
	s.draw_center = false
	return s
