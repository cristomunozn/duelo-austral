class_name PantallaColeccion
extends Pantalla
## Todas las cartas del juego: las que tienes en color y las que faltan oscurecidas.

const FILTROS := [["Todas", ""], ["Mitos", "mito"], ["Históricos", "historico"], ["Populares", "popular"], ["Androides", "androide"]]
const ORDEN_RAREZA := {"comun": 0, "rara": 1, "epica": 2, "legendaria": 3}

var _grilla := GridContainer.new()
var _contador: Label
var _filtro := ""
var _botones: Array[Button] = []


func _ready() -> void:
	var raiz := VBoxContainer.new()
	raiz.add_theme_constant_override("separation", 14)
	var m := Estilo.margen(raiz, 24)
	add_child(m)
	m.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	raiz.add_child(encabezado("Colección"))

	var propias := Juego.progreso.cartas_propias(Juego.catalogo).size()
	_contador = Estilo.etiqueta("Tienes %d de %d cartas" % [propias, Juego.catalogo.cartas.size()], 22, Estilo.TEXTO_SUAVE)
	raiz.add_child(_contador)

	var filtros := HBoxContainer.new()
	filtros.add_theme_constant_override("separation", 8)
	for f in FILTROS:
		var b := Button.new()
		b.text = f[0]
		b.toggle_mode = true
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.custom_minimum_size.y = 54
		b.add_theme_font_size_override("font_size", 20)
		var valor: String = f[1]
		b.pressed.connect(func() -> void: _filtrar(valor))
		filtros.add_child(b)
		_botones.append(b)
	raiz.add_child(filtros)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_grilla.columns = 4
	_grilla.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_grilla.add_theme_constant_override("h_separation", 12)
	_grilla.add_theme_constant_override("v_separation", 12)
	scroll.add_child(_grilla)
	raiz.add_child(scroll)
	_filtrar("")


func _filtrar(categoria: String) -> void:
	_filtro = categoria
	for i in _botones.size():
		_botones[i].button_pressed = FILTROS[i][1] == categoria
	for hijo in _grilla.get_children():
		hijo.queue_free()
	var cartas := Juego.catalogo.todas().filter(func(d: CartaDef) -> bool: return categoria == "" or d.categoria == categoria)
	cartas.sort_custom(func(a: CartaDef, b: CartaDef) -> bool:
		if a.costo != b.costo:
			return a.costo < b.costo
		if a.rareza != b.rareza:
			return ORDEN_RAREZA[a.rareza] < ORDEN_RAREZA[b.rareza]
		return a.nombre < b.nombre)
	for def in cartas:
		var v := CartaVista.new().configurar(def)
		v.custom_minimum_size = Vector2(156, 156 * CartaVista.PROPORCION)
		v.mouse_filter = Control.MOUSE_FILTER_PASS
		v.bloqueada = not Juego.progreso.coleccion.has(def.id)
		v.tocada.connect(func(_v: CartaVista) -> void:
			var nota := "Aún no la tienes: puede salir en un sobre." if v.bloqueada else ""
			CartaDetalle.mostrar(self, def, -999, nota))
		_grilla.add_child(v)
