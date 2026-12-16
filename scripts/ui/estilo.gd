class_name Estilo
extends RefCounted
## Colores, tamaños y estilos compartidos por todas las pantallas.

const FONDO := Color("10131a")
const PANEL := Color("1a1f2b")
const PANEL_CLARO := Color("252c3b")
const BORDE := Color("323b4e")
const TEXTO := Color("eef1f6")
const TEXTO_SUAVE := Color("9aa4b5")
const ACENTO := Color("e8b04a")       # dorado
const COPIHUE := Color("d6334a")      # rojo copihue
const BIEN := Color("5ccf8a")
const MAL := Color("ef6a6a")
const ENERGIA := Color("2fb5a6")
const PODER := Color("df6d3a")

const COLOR_RAREZA := {
	"comun": Color("a3acb8"),
	"rara": Color("4ea3ff"),
	"epica": Color("b26cff"),
	"legendaria": Color("ffc94d"),
}
## Capa de dibujo de las ventanas (detalle de carta, diálogos): por encima de
## cualquier carta que se eleve con z_index durante una animación.
const Z_VENTANAS := 100

## [color claro, color oscuro] del fondo de cada categoría.
const COLOR_CATEGORIA := {
	"mito": [Color("2a8a8f"), Color("0d2f3a")],
	"historico": [Color("a5453f"), Color("3b1519")],
	"popular": [Color("c98a2e"), Color("47290c")],
	"androide": [Color("6d7fa8"), Color("1b2236")],
}


static var fuente_texto: Font
static var fuente_titulo: Font


## Nunito (texto) y Lilita One (títulos y números), ambas con licencia OFL.
static func cargar_fuentes() -> void:
	if fuente_texto:
		return
	var nunito := FontVariation.new()
	nunito.base_font = load("res://fuentes/Nunito.ttf")
	nunito.variation_opentype = {TextServerManager.get_primary_interface().name_to_tag("wght"): 650}
	fuente_texto = nunito
	fuente_titulo = load("res://fuentes/LilitaOne-Regular.ttf")


static func caja(fondo: Color, radio := 14, borde := 0, color_borde := BORDE, margen := 0) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = fondo
	s.set_corner_radius_all(radio)
	s.set_border_width_all(borde)
	s.border_color = color_borde
	s.set_content_margin_all(margen)
	s.anti_aliasing = true
	return s


static func tema() -> Theme:
	cargar_fuentes()
	var t := Theme.new()
	t.default_font = fuente_texto
	t.default_font_size = 24
	t.set_color("font_color", "Label", TEXTO)

	var normal := caja(PANEL_CLARO, 14, 2, BORDE, 14)
	var hover := caja(PANEL_CLARO.lightened(0.08), 14, 2, ACENTO.darkened(0.3), 14)
	var presionado := caja(PANEL_CLARO.darkened(0.15), 14, 2, ACENTO, 14)
	var desactivado := caja(PANEL.darkened(0.1), 14, 2, PANEL_CLARO, 14)
	t.set_stylebox("normal", "Button", normal)
	t.set_stylebox("hover", "Button", hover)
	t.set_stylebox("pressed", "Button", presionado)
	t.set_stylebox("hover_pressed", "Button", presionado)
	t.set_stylebox("disabled", "Button", desactivado)
	t.set_stylebox("focus", "Button", StyleBoxEmpty.new())
	t.set_color("font_color", "Button", TEXTO)
	t.set_color("font_hover_color", "Button", TEXTO)
	t.set_color("font_pressed_color", "Button", ACENTO)
	t.set_color("font_disabled_color", "Button", TEXTO_SUAVE.darkened(0.3))
	t.set_font_size("font_size", "Button", 24)

	t.set_stylebox("panel", "PanelContainer", caja(PANEL, 16, 1, BORDE, 16))
	t.set_stylebox("panel", "Panel", caja(PANEL, 16, 1, BORDE))
	return t


## Botón destacado (dorado) para la acción principal de una pantalla.
static func boton(texto: String, principal := false) -> Button:
	var b := Button.new()
	b.text = texto
	b.custom_minimum_size = Vector2(0, 64)
	if principal:
		b.add_theme_stylebox_override("normal", caja(ACENTO, 14, 0, ACENTO, 14))
		b.add_theme_stylebox_override("hover", caja(ACENTO.lightened(0.1), 14, 0, ACENTO, 14))
		b.add_theme_stylebox_override("pressed", caja(ACENTO.darkened(0.15), 14, 0, ACENTO, 14))
		b.add_theme_stylebox_override("hover_pressed", caja(ACENTO.darkened(0.15), 14, 0, ACENTO, 14))
		b.add_theme_stylebox_override("disabled", caja(ACENTO.darkened(0.6), 14, 0, ACENTO, 14))
		for estado in ["font_color", "font_hover_color", "font_pressed_color"]:
			b.add_theme_color_override(estado, Color("1b1407"))
		b.add_theme_color_override("font_disabled_color", Color("1b1407").lightened(0.3))
	return b


static func etiqueta(texto: String, tam := 24, color := TEXTO, alineacion := HORIZONTAL_ALIGNMENT_LEFT) -> Label:
	var l := Label.new()
	l.text = texto
	l.horizontal_alignment = alineacion
	l.add_theme_font_size_override("font_size", tam)
	l.add_theme_color_override("font_color", color)
	return l


## Etiqueta con la fuente de títulos.
static func titulo(texto: String, tam := 40, color := TEXTO, alineacion := HORIZONTAL_ALIGNMENT_CENTER) -> Label:
	cargar_fuentes()
	var l := etiqueta(texto, tam, color, alineacion)
	l.add_theme_font_override("font", fuente_titulo)
	return l


## Etiqueta de varias líneas que se ajusta al ancho disponible.
static func parrafo(texto: String, tam := 22, color := TEXTO_SUAVE, alineacion := HORIZONTAL_ALIGNMENT_LEFT) -> Label:
	var l := etiqueta(texto, tam, color, alineacion)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size.x = 10
	return l


static func margen(hijo: Control, m := 24) -> MarginContainer:
	var c := MarginContainer.new()
	for lado in ["margin_left", "margin_right", "margin_top", "margin_bottom"]:
		c.add_theme_constant_override(lado, m)
	c.add_child(hijo)
	return c


## Formatea un número de lucas: 1500 -> "1.500".
static func lucas(n: int) -> String:
	var s := str(absi(n))
	var partes: Array[String] = []
	while s.length() > 3:
		partes.push_front(s.substr(s.length() - 3))
		s = s.substr(0, s.length() - 3)
	partes.push_front(s)
	return ("-" if n < 0 else "") + ".".join(partes)
