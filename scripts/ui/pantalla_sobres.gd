class_name PantallaSobres
extends Pantalla
## Tienda de sobres: se pagan con lucas. Al abrir uno, el sobre se sacude,
## brilla con el color de la mejor carta que trae y se rasga; las cartas
## salen volando a su lugar y se dan vuelta tocándolas.

var _raiz := VBoxContainer.new()
var _zona := VBoxContainer.new()
var _lucas: Label
var _abriendo := false
var _tipo := Reglas.SOBRE_BASICO
## Animación del sobre en curso (se puede saltar tocando la pantalla).
var _intro: Control
var _intro_tween: Tween
var _sonido_sacudir: AudioStreamPlayer
var _celdas: Array = []          # [{"vista", "etiqueta", "marco", "r"}]
var _titulo_apertura: Label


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


# --- Tienda ---------------------------------------------------------------------

func _mostrar_tienda() -> void:
	_limpiar()
	_lucas.text = "%s lucas" % Estilo.lucas(Juego.progreso.lucas)
	var fila := HBoxContainer.new()
	fila.alignment = BoxContainer.ALIGNMENT_CENTER
	fila.add_theme_constant_override("separation", 16)
	var falta_alguno := false
	for tipo in Reglas.SOBRES:
		fila.add_child(_tarjeta_sobre(tipo))
		if Juego.progreso.lucas < int(Reglas.SOBRES[tipo]["precio"]):
			falta_alguno = true
	_zona.add_child(fila)
	if falta_alguno:
		_zona.add_child(Estilo.parrafo("Gana lucas jugando: %d por victoria, %d por derrota." % [
			Reglas.PREMIO["victoria"], Reglas.PREMIO["derrota"]], 21, Estilo.TEXTO_SUAVE, HORIZONTAL_ALIGNMENT_CENTER))
	_zona.add_child(Estilo.parrafo("Las cartas repetidas se cambian por lucas.", 19, Estilo.TEXTO_SUAVE.darkened(0.15), HORIZONTAL_ALIGNMENT_CENTER))


func _tarjeta_sobre(tipo: String) -> Control:
	var datos: Dictionary = Reglas.SOBRES[tipo]
	var precio: int = datos["precio"]
	var panel := PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 10)
	panel.add_child(col)

	var sobre := SobreVista.new(tipo)
	sobre.custom_minimum_size = Vector2(200, 290)
	sobre.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	col.add_child(sobre)
	# Reflejo que cruza el sobre cada tanto.
	var t := sobre.create_tween().set_loops()
	t.tween_interval(1.2 if tipo == Reglas.SOBRE_BASICO else 2.0)
	t.tween_property(sobre, "reflejo", 1.0, 0.9).from(0.0).set_trans(Tween.TRANS_SINE)
	t.tween_property(sobre, "reflejo", -1.0, 0.0)

	var color_titulo := Estilo.ACENTO if tipo == Reglas.SOBRE_BASICO else Color("ffd97a")
	col.add_child(Estilo.titulo(datos["nombre"], 30, color_titulo))
	var minimo: String = Reglas.NOMBRE_RAREZA[datos["minimo_ultima"]]
	col.add_child(Estilo.parrafo("%d cartas · la última es %s o mejor" % [datos["cartas"], minimo], 19,
		Estilo.TEXTO_SUAVE, HORIZONTAL_ALIGNMENT_CENTER))
	var prob: Dictionary = datos["probabilidad"]
	var lineas := "%s %d%% · %s %d%%\n%s %d%% · %s %d%%" % [
		Reglas.NOMBRE_RAREZA["comun"], prob["comun"], Reglas.NOMBRE_RAREZA["rara"], prob["rara"],
		Reglas.NOMBRE_RAREZA["epica"], prob["epica"], Reglas.NOMBRE_RAREZA["legendaria"], prob["legendaria"]]
	col.add_child(Estilo.etiqueta(lineas, 17, Estilo.TEXTO_SUAVE.darkened(0.15), HORIZONTAL_ALIGNMENT_CENTER))

	var abrir := Estilo.boton("%d lucas" % precio, true)
	abrir.disabled = Juego.progreso.lucas < precio
	if abrir.disabled:
		abrir.text = "Faltan %d lucas" % (precio - Juego.progreso.lucas)
	abrir.pressed.connect(func() -> void: _abrir(tipo))
	col.add_child(abrir)
	return panel


# --- Apertura ---------------------------------------------------------------------

func _abrir(tipo: String) -> void:
	if _abriendo:
		return
	var cartas := Juego.progreso.abrir_sobre(Juego.catalogo, Juego.rng, tipo)
	if cartas.is_empty():
		return
	Juego.guardar()
	_abriendo = true
	_tipo = tipo
	_limpiar()
	_celdas.clear()

	_titulo_apertura = Estilo.titulo("¡Toca las cartas para darlas vuelta!", 30, Estilo.TEXTO)
	_titulo_apertura.modulate.a = 0.0
	_zona.add_child(_titulo_apertura)

	# 4 cartas: 2 + 2. 5 cartas: 3 + 2.
	var ancho := 230.0 if cartas.size() <= 4 else 196.0
	var por_fila := 2 if cartas.size() <= 4 else 3
	var filas := VBoxContainer.new()
	filas.add_theme_constant_override("separation", 10)
	_zona.add_child(filas)
	var fila: HBoxContainer
	for i in cartas.size():
		if i % por_fila == 0:
			fila = HBoxContainer.new()
			fila.alignment = BoxContainer.ALIGNMENT_CENTER
			fila.add_theme_constant_override("separation", 20)
			filas.add_child(fila)
		fila.add_child(_celda(cartas[i], Vector2(ancho, ancho * CartaVista.PROPORCION)))

	var todas := Estilo.boton("Revelar todas")
	todas.custom_minimum_size = Vector2(320, 60)
	todas.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	todas.name = "RevelarTodas"
	todas.modulate.a = 0.0
	todas.disabled = true
	todas.pressed.connect(func() -> void: _revelar_todas(todas))
	_zona.add_child(todas)

	_animar_sobre(tipo, _mejor_rareza(cartas))


## Lugar de una carta: un marco fijo (para que el contenedor no se mueva) con
## la carta adentro, que sí se puede animar libremente.
func _celda(r: Dictionary, medida: Vector2) -> Control:
	var celda := VBoxContainer.new()
	celda.add_theme_constant_override("separation", 6)
	var marco := Control.new()
	marco.custom_minimum_size = medida
	marco.mouse_filter = Control.MOUSE_FILTER_IGNORE
	celda.add_child(marco)
	var v := CartaVista.new().configurar(r["carta"])
	v.boca_abajo = true
	v.custom_minimum_size = medida
	v.size = medida
	v.modulate.a = 0.0
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE   # hasta que termine de llegar
	v.z_index = 2   # por encima de los rayos de las cartas vecinas (z 1)
	marco.add_child(v)
	var etiqueta := Estilo.etiqueta(" ", 20, Estilo.TEXTO, HORIZONTAL_ALIGNMENT_CENTER)
	etiqueta.z_index = 2
	celda.add_child(etiqueta)
	var datos := {"vista": v, "etiqueta": etiqueta, "marco": marco, "r": r}
	_celdas.append(datos)
	v.tocada.connect(func(vista: CartaVista) -> void:
		if vista.boca_abajo:
			_dar_vuelta(datos)
		else:
			CartaDetalle.mostrar(self, vista.def))
	return celda


func _mejor_rareza(cartas: Array) -> String:
	var mejor := 0
	for r in cartas:
		mejor = maxi(mejor, Reglas.RAREZAS.find(r["carta"].rareza))
	return Reglas.RAREZAS[mejor]


## El sobre aparece, se sacude cada vez más fuerte brillando con el color de la
## mejor carta, se rasga con un destello y desaparece.
func _animar_sobre(tipo: String, mejor: String) -> void:
	_intro = Control.new()
	_intro.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_intro)
	_intro.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_intro.gui_input.connect(func(e: InputEvent) -> void:
		if e is InputEventMouseButton and e.pressed:
			_terminar_intro())
	var fondo := ColorRect.new()
	fondo.color = Color(0, 0, 0, 0)
	fondo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_intro.add_child(fondo)
	fondo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var sobre := SobreVista.new(tipo)
	var medida := Vector2(300, 435)
	sobre.size = medida
	sobre.position = (size - medida) / 2
	sobre.color_brillo = Estilo.COLOR_RAREZA[mejor]
	sobre.escala = 0.5
	_intro.add_child(sobre)
	var destello := ColorRect.new()
	destello.color = Color(1, 1, 1, 0)
	destello.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_intro.add_child(destello)
	destello.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var aviso := Estilo.etiqueta("Toca para saltar", 18, Estilo.TEXTO_SUAVE.darkened(0.2), HORIZONTAL_ALIGNMENT_CENTER)
	aviso.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_intro.add_child(aviso)
	aviso.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	aviso.position.y -= 90

	# Más tensión si viene algo bueno.
	var sacudida := 1.0 + Reglas.RAREZAS.find(mejor) * 0.35
	var t := _intro.create_tween()
	_intro_tween = t
	t.tween_property(fondo, "color:a", 0.6, 0.25)
	t.parallel().tween_property(sobre, "escala", 1.0, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_callback(func() -> void: _sonido_sacudir = Sonido.tocar("sobre_sacudir"))
	t.tween_method(func(p: float) -> void:
		var fuerza := p * p * sacudida
		sobre.giro = sin(p * 46.0) * 0.05 * fuerza
		sobre.desplazamiento = Vector2(sin(p * 61.0) * 7.0, cos(p * 53.0) * 4.0) * fuerza
		sobre.brillo = p, 0.0, 1.0, 1.1)
	t.tween_callback(func() -> void:
		sobre.giro = 0.0
		sobre.desplazamiento = Vector2.ZERO)
	t.tween_callback(func() -> void: Sonido.tocar("sobre_rasgar"))
	t.tween_property(sobre, "rasgado", 1.0, 0.4).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	t.parallel().tween_property(destello, "color:a", 0.85, 0.07)
	t.parallel().tween_property(destello, "color:a", 0.0, 0.4).set_delay(0.07)
	t.parallel().tween_property(sobre, "escala", 1.2, 0.35).set_delay(0.1)
	t.parallel().tween_property(sobre, "modulate:a", 0.0, 0.3).set_delay(0.15)
	t.parallel().tween_property(fondo, "color:a", 0.0, 0.35).set_delay(0.15)
	t.tween_callback(_terminar_intro)


func _terminar_intro() -> void:
	if not is_instance_valid(_intro):
		return
	if _intro_tween:
		_intro_tween.kill()
	# Si se saltó la animación, que no siga sonando el sobre.
	if is_instance_valid(_sonido_sacudir) and _sonido_sacudir.playing \
			and _sonido_sacudir.stream and _sonido_sacudir.stream.resource_path.ends_with("sobre_sacudir.wav"):
		_sonido_sacudir.stop()
	_intro.queue_free()
	_intro = null
	_repartir()


## Las cartas salen del centro de la pantalla hacia su lugar, una tras otra.
func _repartir() -> void:
	var origen := get_global_rect().get_center()
	for i in _celdas.size():
		var v: CartaVista = _celdas[i]["vista"]
		var marco: Control = _celdas[i]["marco"]
		v.position = origen - marco.global_position - v.size / 2
		v.scale = Vector2(0.35, 0.35)
		v.rotation = Juego.rng.randf_range(-0.5, 0.5)
		var t := v.create_tween().set_parallel()
		var espera := i * 0.09
		t.tween_property(v, "modulate:a", 1.0, 0.12).set_delay(espera)
		t.tween_callback(func() -> void: Sonido.tocar("carta_voltear", -9.0, 1.3 + i * 0.04)).set_delay(espera)
		t.tween_property(v, "position", Vector2.ZERO, 0.45).set_delay(espera).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		t.tween_property(v, "scale", Vector2.ONE, 0.45).set_delay(espera).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		t.tween_property(v, "rotation", 0.0, 0.45).set_delay(espera).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		t.chain().tween_callback(func() -> void: v.mouse_filter = Control.MOUSE_FILTER_STOP)
	var fin := create_tween().set_parallel()
	fin.tween_property(_titulo_apertura, "modulate:a", 1.0, 0.3).set_delay(0.3)
	var todas: Button = _zona.get_node_or_null("RevelarTodas")
	if todas:
		fin.tween_property(todas, "modulate:a", 1.0, 0.3).set_delay(0.3)
		fin.chain().tween_callback(func() -> void: todas.disabled = false)


func _revelar_todas(boton: Button) -> void:
	boton.disabled = true
	for datos in _celdas.duplicate():
		var v: CartaVista = datos["vista"]
		if not is_instance_valid(v):
			return
		if v.boca_abajo:
			_dar_vuelta(datos)
			await get_tree().create_timer(0.2).timeout


func _dar_vuelta(datos: Dictionary) -> void:
	var v: CartaVista = datos["vista"]
	if not v.boca_abajo or v.has_meta("girando"):
		return
	v.set_meta("girando", true)
	var r: Dictionary = datos["r"]
	var def: CartaDef = r["carta"]
	var etiqueta: Label = datos["etiqueta"]
	var especial: bool = def.rareza in ["epica", "legendaria"]
	var t := v.create_tween()
	t.tween_property(v, "scale:x", 0.0, 0.12)
	t.tween_callback(func() -> void:
		v.boca_abajo = false
		v.queue_redraw()
		Sonido.tocar("carta_voltear", 0.0, randf_range(0.92, 1.08))
		if especial:
			Sonido.tocar("carta_" + def.rareza)
			_rayos(datos["marco"], def.rareza))
	t.tween_property(v, "scale:x", 1.0, 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if especial:
		t.tween_property(v, "scale", Vector2(1.1, 1.1), 0.12)
		t.tween_property(v, "scale", Vector2.ONE, 0.2)
	if r["nueva"]:
		etiqueta.text = "¡Nueva! · %s" % def.nombre_rareza()
		etiqueta.add_theme_color_override("font_color", Estilo.COLOR_RAREZA[def.rareza].lightened(0.2))
	else:
		etiqueta.text = "Repetida · +%d lucas" % r["lucas"]
		etiqueta.add_theme_color_override("font_color", Estilo.TEXTO_SUAVE)
	etiqueta.pivot_offset = etiqueta.size / 2
	etiqueta.scale = Vector2(0.6, 0.6)
	var te := etiqueta.create_tween()
	te.tween_property(etiqueta, "scale", Vector2.ONE, 0.25).set_delay(0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	var quedan := _celdas.filter(func(d: Dictionary) -> bool:
		return (d["vista"] as CartaVista).boca_abajo and not (d["vista"] as CartaVista).has_meta("girando"))
	if quedan.is_empty():
		_terminar_apertura()


## Rayos de luz detrás de una carta Épica o Legendaria al darla vuelta.
func _rayos(marco: Control, rareza: String) -> void:
	var rayos := Rayos.new()
	rayos.color = Estilo.COLOR_RAREZA[rareza]
	rayos.cantidad = 16 if rareza == "legendaria" else 10
	rayos.size = marco.size
	rayos.pivot_offset = marco.size / 2
	rayos.z_index = 1
	marco.add_child(rayos)
	var t := rayos.create_tween().set_parallel()
	t.tween_property(rayos, "fuerza", 1.0, 0.18)
	t.tween_property(rayos, "rotation", 0.9 if rareza == "legendaria" else 0.6, 1.6)
	t.tween_property(rayos, "fuerza", 0.0, 0.9).set_delay(0.7)
	t.chain().tween_callback(rayos.queue_free)


func _terminar_apertura() -> void:
	_abriendo = false
	_lucas.text = "%s lucas" % Estilo.lucas(Juego.progreso.lucas)
	var boton := _zona.get_node_or_null("RevelarTodas")
	if boton:
		boton.queue_free()
	var precio: int = Reglas.SOBRES[_tipo]["precio"]
	var fila := HBoxContainer.new()
	fila.alignment = BoxContainer.ALIGNMENT_CENTER
	fila.add_theme_constant_override("separation", 16)
	var otro := Estilo.boton("Otro · %d lucas" % precio, true)
	otro.custom_minimum_size.x = 280
	otro.disabled = Juego.progreso.lucas < precio
	otro.pressed.connect(func() -> void: _abrir(_tipo))
	fila.add_child(otro)
	var mazo := Estilo.boton("Armar mazo")
	mazo.custom_minimum_size.x = 240
	mazo.pressed.connect(func() -> void: ir_a.emit("mazo"))
	fila.add_child(mazo)
	_zona.add_child(fila)
	var volver := Button.new()
	volver.text = "Volver a la tienda"
	volver.flat = true
	volver.pressed.connect(_mostrar_tienda)
	_zona.add_child(volver)


## Abanico de rayos de un color, dibujado desde el centro.
class Rayos extends Control:
	var color := Color.WHITE
	var cantidad := 12
	var fuerza := 0.0:
		set(v):
			fuerza = v
			queue_redraw()

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var c := size / 2
		var largo := size.length() * 0.85
		for i in cantidad:
			var a := TAU * i / cantidad
			var ancho := 0.11
			var puntos := PackedVector2Array([c, c + Vector2.from_angle(a - ancho) * largo, c + Vector2.from_angle(a + ancho) * largo])
			draw_colored_polygon(puntos, Color(color, 0.35 * fuerza))
		draw_circle(c, size.x * 0.62, Color(color, 0.25 * fuerza), true, -1.0, true)
