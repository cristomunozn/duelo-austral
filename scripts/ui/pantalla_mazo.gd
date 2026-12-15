class_name PantallaMazo
extends Pantalla
## Armado del mazo: 12 cartas distintas de tu colección.

var _mazo: Array[String] = []
var _grilla_mazo := GridContainer.new()
var _grilla_coleccion := GridContainer.new()
var _resumen: Label


func _ready() -> void:
	_mazo = Juego.progreso.mazo.duplicate()
	var raiz := VBoxContainer.new()
	raiz.add_theme_constant_override("separation", 12)
	var m := Estilo.margen(raiz, 24)
	add_child(m)
	m.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	raiz.add_child(encabezado("Tu mazo", false))

	_resumen = Estilo.etiqueta("", 22, Estilo.TEXTO_SUAVE)
	raiz.add_child(_resumen)
	_grilla_mazo.columns = 6
	_grilla_mazo.add_theme_constant_override("h_separation", 8)
	_grilla_mazo.add_theme_constant_override("v_separation", 8)
	raiz.add_child(_grilla_mazo)

	raiz.add_child(Estilo.etiqueta("Tu colección · toca una carta para agregarla o quitarla", 20, Estilo.TEXTO_SUAVE))
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_grilla_coleccion.columns = 5
	_grilla_coleccion.add_theme_constant_override("h_separation", 10)
	_grilla_coleccion.add_theme_constant_override("v_separation", 10)
	scroll.add_child(_grilla_coleccion)
	raiz.add_child(scroll)
	_dibujar()


func _dibujar() -> void:
	for g in [_grilla_mazo, _grilla_coleccion]:
		for hijo in g.get_children():
			hijo.queue_free()
	var cat := Juego.catalogo
	var en_mazo: Array[CartaDef] = []
	for id in _mazo:
		en_mazo.append(cat.carta(id))
	en_mazo.sort_custom(func(a: CartaDef, b: CartaDef) -> bool: return a.costo < b.costo)
	var costo_total := 0
	for def in en_mazo:
		costo_total += def.costo
		var v := _vista(def, Vector2(104, 104 * CartaVista.PROPORCION))
		v.tocada.connect(func(_v: CartaVista) -> void: _alternar(def.id))
		_grilla_mazo.add_child(v)
	for i in range(en_mazo.size(), Reglas.TAMANO_MAZO):
		var hueco := Panel.new()
		hueco.custom_minimum_size = Vector2(104, 104 * CartaVista.PROPORCION)
		hueco.add_theme_stylebox_override("panel", Estilo.caja(Estilo.PANEL, 10, 2, Estilo.BORDE))
		_grilla_mazo.add_child(hueco)

	var promedio := float(costo_total) / maxi(1, en_mazo.size())
	_resumen.text = "%d de %d cartas · costo promedio %.1f" % [_mazo.size(), Reglas.TAMANO_MAZO, promedio]
	_resumen.add_theme_color_override("font_color", Estilo.BIEN if _mazo.size() == Reglas.TAMANO_MAZO else Estilo.ACENTO)

	var propias := Juego.progreso.cartas_propias(cat)
	propias.sort_custom(func(a: CartaDef, b: CartaDef) -> bool: return a.costo < b.costo if a.costo != b.costo else a.nombre < b.nombre)
	for def in propias:
		var v := _vista(def, Vector2(124, 124 * CartaVista.PROPORCION))
		v.mouse_filter = Control.MOUSE_FILTER_PASS
		if def.id in _mazo:
			v.seleccionada = true
			v.modulate = Color(0.6, 0.6, 0.65)
		v.tocada.connect(func(_v: CartaVista) -> void: _alternar(def.id))
		_grilla_coleccion.add_child(v)


func _vista(def: CartaDef, tam: Vector2) -> CartaVista:
	var v := CartaVista.new().configurar(def)
	v.custom_minimum_size = tam
	return v


func _alternar(id: String) -> void:
	if id in _mazo:
		_mazo.erase(id)
	elif _mazo.size() < Reglas.TAMANO_MAZO:
		_mazo.append(id)
	else:
		Dialogo.mostrar(self, "Mazo completo", "Quita una carta del mazo (arriba) antes de agregar otra.", [["OK", null, true]])
		return
	_dibujar()


func atras() -> void:
	if _mazo.size() == Reglas.TAMANO_MAZO:
		Juego.progreso.mazo = _mazo
		Juego.guardar()
		ir_a.emit("menu")
		return
	Dialogo.mostrar(self, "Faltan cartas", "Tu mazo necesita exactamente %d cartas (tiene %d)." % [Reglas.TAMANO_MAZO, _mazo.size()], [
		["Seguir editando", null, true],
		["Descartar cambios", func() -> void: ir_a.emit("menu")],
	])
