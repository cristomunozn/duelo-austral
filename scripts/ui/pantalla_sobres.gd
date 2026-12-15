class_name PantallaSobres
extends Pantalla
## Tienda de sobres: se pagan con lucas y se revelan carta por carta.

var _raiz := VBoxContainer.new()
var _zona := VBoxContainer.new()
var _lucas: Label
var _abriendo := false


func _ready() -> void:
	_raiz.add_theme_constant_override("separation", 18)
	var m := Estilo.margen(_raiz, 24)
	add_child(m)
	m.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var barra := encabezado("Sobres")
	_lucas = barra.get_node("Lucas")
	_raiz.add_child(barra)
	_zona.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_zona.alignment = BoxContainer.ALIGNMENT_CENTER
	_zona.add_theme_constant_override("separation", 20)
	_raiz.add_child(_zona)
	_mostrar_tienda()


func _limpiar() -> void:
	for hijo in _zona.get_children():
		hijo.queue_free()


func _mostrar_tienda() -> void:
	_limpiar()
	_lucas.text = "%s lucas" % Estilo.lucas(Juego.progreso.lucas)
	var sobre := CartaVista.new()
	sobre.boca_abajo = true
	sobre.custom_minimum_size = Vector2(300, 420)
	sobre.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	sobre.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_zona.add_child(sobre)
	_zona.add_child(Estilo.titulo("Sobre de Leyendas", 40, Estilo.ACENTO))
	_zona.add_child(Estilo.etiqueta("%d cartas · la última es Rara o mejor" % Reglas.CARTAS_POR_SOBRE, 22, Estilo.TEXTO_SUAVE, HORIZONTAL_ALIGNMENT_CENTER))

	var prob := PackedStringArray()
	for r in Reglas.RAREZAS:
		prob.append("%s %d%%" % [Reglas.NOMBRE_RAREZA[r], Reglas.PROBABILIDAD_SOBRE[r]])
	_zona.add_child(Estilo.etiqueta(" · ".join(prob), 19, Estilo.TEXTO_SUAVE.darkened(0.15), HORIZONTAL_ALIGNMENT_CENTER))

	var alcanza := Juego.progreso.lucas >= Reglas.PRECIO_SOBRE
	var abrir := Estilo.boton("Abrir sobre · %d lucas" % Reglas.PRECIO_SOBRE, true)
	abrir.disabled = not alcanza
	abrir.custom_minimum_size = Vector2(440, 76)
	abrir.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	abrir.pressed.connect(_abrir)
	_zona.add_child(abrir)
	if not alcanza:
		var falta := Reglas.PRECIO_SOBRE - Juego.progreso.lucas
		_zona.add_child(Estilo.parrafo("Te faltan %d lucas. Juega partidas para ganar más: %d por victoria, %d por derrota." % [
			falta, Reglas.PREMIO["victoria"], Reglas.PREMIO["derrota"]], 21, Estilo.TEXTO_SUAVE, HORIZONTAL_ALIGNMENT_CENTER))
	_zona.add_child(Estilo.parrafo("Las cartas repetidas se cambian por lucas.", 19, Estilo.TEXTO_SUAVE.darkened(0.15), HORIZONTAL_ALIGNMENT_CENTER))


func _abrir() -> void:
	if _abriendo:
		return
	var cartas := Juego.progreso.abrir_sobre(Juego.catalogo, Juego.rng)
	if cartas.is_empty():
		return
	Juego.guardar()
	_abriendo = true
	_limpiar()
	_zona.add_child(Estilo.titulo("¡Toca las cartas para darlas vuelta!", 30, Estilo.TEXTO))

	var grilla := GridContainer.new()
	grilla.columns = 2
	grilla.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	grilla.add_theme_constant_override("h_separation", 24)
	grilla.add_theme_constant_override("v_separation", 12)
	_zona.add_child(grilla)
	var pendientes := [cartas.size()]
	for r in cartas:
		var celda := VBoxContainer.new()
		celda.add_theme_constant_override("separation", 6)
		var v := CartaVista.new().configurar(r["carta"])
		v.boca_abajo = true
		v.custom_minimum_size = Vector2(230, 230 * CartaVista.PROPORCION)
		celda.add_child(v)
		var etiqueta := Estilo.etiqueta(" ", 21, Estilo.TEXTO, HORIZONTAL_ALIGNMENT_CENTER)
		celda.add_child(etiqueta)
		grilla.add_child(celda)
		v.tocada.connect(func(vista: CartaVista) -> void:
			if vista.boca_abajo:
				_dar_vuelta(vista, etiqueta, r)
				pendientes[0] -= 1
				if pendientes[0] == 0:
					_terminar_apertura()
			else:
				CartaDetalle.mostrar(self, vista.def))

	var todas := Estilo.boton("Revelar todas")
	todas.custom_minimum_size = Vector2(320, 60)
	todas.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	todas.pressed.connect(func() -> void:
		for celda in grilla.get_children():
			var v: CartaVista = celda.get_child(0)
			if v.boca_abajo:
				v.tocada.emit(v))
	todas.name = "RevelarTodas"
	_zona.add_child(todas)


func _dar_vuelta(v: CartaVista, etiqueta: Label, r: Dictionary) -> void:
	var def: CartaDef = r["carta"]
	var t := v.create_tween()
	t.tween_property(v, "scale:x", 0.0, 0.12)
	t.tween_callback(func() -> void:
		v.boca_abajo = false
		v.queue_redraw())
	t.tween_property(v, "scale:x", 1.0, 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if def.rareza in ["epica", "legendaria"]:
		t.tween_property(v, "scale", Vector2(1.08, 1.08), 0.12)
		t.tween_property(v, "scale", Vector2.ONE, 0.18)
	if r["nueva"]:
		etiqueta.text = "¡Nueva! · %s" % def.nombre_rareza()
		etiqueta.add_theme_color_override("font_color", Estilo.COLOR_RAREZA[def.rareza].lightened(0.2))
	else:
		etiqueta.text = "Repetida · +%d lucas" % r["lucas"]
		etiqueta.add_theme_color_override("font_color", Estilo.TEXTO_SUAVE)


func _terminar_apertura() -> void:
	_abriendo = false
	_lucas.text = "%s lucas" % Estilo.lucas(Juego.progreso.lucas)
	var boton := _zona.get_node_or_null("RevelarTodas")
	if boton:
		boton.queue_free()
	var fila := HBoxContainer.new()
	fila.alignment = BoxContainer.ALIGNMENT_CENTER
	fila.add_theme_constant_override("separation", 16)
	var otro := Estilo.boton("Abrir otro", true)
	otro.custom_minimum_size.x = 260
	otro.disabled = Juego.progreso.lucas < Reglas.PRECIO_SOBRE
	otro.pressed.connect(_abrir)
	fila.add_child(otro)
	var mazo := Estilo.boton("Armar mazo")
	mazo.custom_minimum_size.x = 260
	mazo.pressed.connect(func() -> void: ir_a.emit("mazo"))
	fila.add_child(mazo)
	_zona.add_child(fila)
	var volver := Button.new()
	volver.text = "Volver a la tienda"
	volver.flat = true
	volver.pressed.connect(_mostrar_tienda)
	_zona.add_child(volver)
