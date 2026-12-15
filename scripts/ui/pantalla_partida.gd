class_name PantallaPartida
extends Pantalla
## Tablero de juego contra la IA.

const PAUSA_REVELAR := 0.45

var p: Partida
var _zonas: Array[ZonaVista] = []
var _mano := Control.new()
var _info := Label.new()
var _turno := Label.new()
var _rival := Label.new()
var _energia := Label.new()
var _terminar: Button
var _capa := Control.new()        # avisos y diálogos encima del tablero
var _seleccion: CartaDef = null
var _ocupado := false
var _vistas := {}                 # uid -> CartaVista
var _texto_ayuda := "Toca una carta de tu mano y luego una zona (o arrástrala)."


func _ready() -> void:
	p = Juego.nueva_partida()
	_construir()
	IA.jugar_turno(p, Partida.RIVAL, Juego.rng)
	_refrescar()
	_aviso("Turno 1", "Se revela %s" % p.zonas[0].lugar.nombre)


func _construir() -> void:
	var raiz := VBoxContainer.new()
	raiz.add_theme_constant_override("separation", 10)
	var m := Estilo.margen(raiz, 14)
	add_child(m)
	m.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	# Barra superior
	var barra := HBoxContainer.new()
	barra.add_theme_constant_override("separation", 12)
	var salir := Button.new()
	salir.text = "×"
	salir.custom_minimum_size = Vector2(60, 52)
	salir.pressed.connect(atras)
	barra.add_child(salir)
	_rival.add_theme_font_size_override("font_size", 20)
	_rival.add_theme_color_override("font_color", Estilo.TEXTO_SUAVE)
	_rival.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	barra.add_child(_rival)
	_turno.add_theme_font_size_override("font_size", 22)
	_turno.add_theme_stylebox_override("normal", Estilo.caja(Estilo.PANEL_CLARO, 20, 0, Estilo.BORDE, 10))
	barra.add_child(_turno)
	raiz.add_child(barra)

	# Tablero
	var tablero := HBoxContainer.new()
	tablero.add_theme_constant_override("separation", 8)
	tablero.size_flags_vertical = Control.SIZE_EXPAND_FILL
	for i in Reglas.ZONAS:
		var z := ZonaVista.new()
		z.indice = i
		z.validar = _se_puede_soltar
		z.tocada.connect(_tocar_zona)
		z.carta_soltada.connect(func(zi: int, datos: Variant) -> void: _intentar_jugar(datos["carta"], zi))
		tablero.add_child(z)
		_zonas.append(z)
	raiz.add_child(tablero)

	# Texto de ayuda / carta seleccionada
	var panel_info := PanelContainer.new()
	panel_info.add_theme_stylebox_override("panel", Estilo.caja(Estilo.PANEL, 14, 1, Estilo.BORDE, 12))
	panel_info.custom_minimum_size = Vector2(0, 80)
	_info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_info.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_info.add_theme_font_size_override("font_size", 20)
	_info.custom_minimum_size.x = 10
	panel_info.add_child(_info)
	raiz.add_child(panel_info)

	# Energía y botón de turno
	var controles := HBoxContainer.new()
	controles.add_theme_constant_override("separation", 14)
	_energia.add_theme_font_size_override("font_size", 26)
	_energia.add_theme_color_override("font_color", Color.WHITE)
	_energia.add_theme_stylebox_override("normal", Estilo.caja(Estilo.ENERGIA.darkened(0.15), 30, 0, Estilo.ENERGIA, 12))
	controles.add_child(_energia)
	var espacio := Control.new()
	espacio.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	controles.add_child(espacio)
	_terminar = Estilo.boton("Terminar turno", true)
	_terminar.custom_minimum_size = Vector2(280, 66)
	_terminar.pressed.connect(_terminar_turno)
	controles.add_child(_terminar)
	raiz.add_child(controles)

	_mano.custom_minimum_size = Vector2(0, 196)
	_mano.resized.connect(_ordenar_mano)
	raiz.add_child(_mano)

	add_child(_capa)
	_capa.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_capa.mouse_filter = Control.MOUSE_FILTER_IGNORE


# --- Dibujar el estado ------------------------------------------------------------

func _refrescar() -> void:
	_vistas.clear()
	_turno.text = "Turno %d de %d" % [p.turno, Reglas.TURNOS]
	_rival.text = "Rival (IA) · %d en mano" % p.manos[Partida.RIVAL].size()
	_energia.text = "  %d  energía" % p.energia[Partida.HUMANO]
	_terminar.disabled = _ocupado or p.terminada

	for zi in p.zonas.size():
		var z := p.zonas[zi]
		_zonas[zi].mostrar_lugar(z, zi + 1, p.poder_zona(zi, Partida.HUMANO), p.poder_zona(zi, Partida.RIVAL))
		for j in 2:
			var vistas: Array = []
			for c in z.cartas[j]:
				var v := CartaVista.new()
				v.uid = c.uid
				if c.revelada:
					v.configurar(c.def, p.poder_carta(c))
				elif j == Partida.HUMANO:
					v.configurar(c.def)
					v.pendiente = true
				else:
					v.boca_abajo = true
				v.tocada.connect(_tocar_carta_tablero.bind(c))
				vistas.append(v)
				_vistas[c.uid] = v
			_zonas[zi].poner_cartas(j, vistas)
	_dibujar_mano()
	_actualizar_info()


func _dibujar_mano() -> void:
	for hijo in _mano.get_children():
		hijo.queue_free()
	for def in p.manos[Partida.HUMANO]:
		var v := CartaVista.new().configurar(def)
		v.seleccionada = def == _seleccion
		v.arrastre = {"carta": def} if not _ocupado else null
		if def.costo > p.energia[Partida.HUMANO]:
			v.modulate = Color(0.55, 0.55, 0.6)
		v.tocada.connect(_tocar_mano.bind(def))
		_mano.add_child(v)
	_ordenar_mano()
	for zi in _zonas.size():
		var idx: int = p.manos[Partida.HUMANO].find(_seleccion)
		_zonas[zi].resaltar(_seleccion != null and p.puede_jugar(Partida.HUMANO, idx, zi) == "")


func _ordenar_mano() -> void:
	var cartas := _mano.get_children().filter(func(n: Node) -> bool: return not n.is_queued_for_deletion())
	var n := cartas.size()
	if n == 0:
		return
	var sep := 8.0
	var alto_max := _mano.size.y - 22
	var ancho := minf(alto_max / CartaVista.PROPORCION, (_mano.size.x - sep * (n - 1)) / n)
	var alto := ancho * CartaVista.PROPORCION
	var x0 := (_mano.size.x - (ancho * n + sep * (n - 1))) / 2
	for i in n:
		var v: CartaVista = cartas[i]
		v.custom_minimum_size = Vector2.ZERO
		v.size = Vector2(ancho, alto)
		v.position = Vector2(x0 + i * (ancho + sep), 20 - (18 if v.seleccionada else 0))


func _actualizar_info(error := "") -> void:
	if error != "":
		_info.text = error
		_info.add_theme_color_override("font_color", Estilo.MAL)
		return
	_info.add_theme_color_override("font_color", Estilo.TEXTO)
	if _seleccion:
		var texto := _seleccion.texto()
		_info.text = "%s · costo %d · poder %d\n%s" % [_seleccion.nombre, _seleccion.costo, _seleccion.poder,
			texto if texto != "" else "Sin habilidad."]
	elif p.terminada and _ocupado:
		_info.text = "Partida terminada."
	elif _ocupado:
		_info.text = "Revelando cartas…"
	else:
		_info.text = _texto_ayuda


# --- Interacción ------------------------------------------------------------------

func _tocar_mano(_v: CartaVista, def: CartaDef) -> void:
	if _ocupado:
		return
	_seleccion = null if _seleccion == def else def
	_dibujar_mano()
	_actualizar_info()


func _tocar_zona(zi: int) -> void:
	if _seleccion and not _ocupado:
		_intentar_jugar(_seleccion, zi)


func _tocar_carta_tablero(_v: CartaVista, c: Partida.CartaEnJuego) -> void:
	if _ocupado:
		return
	if _seleccion:
		_intentar_jugar(_seleccion, c.zona)
	elif c.dueno == Partida.HUMANO and not c.revelada:
		p.deshacer(Partida.HUMANO, c)
		_refrescar()
	elif c.revelada:
		var nota := ""
		if p.poder_carta(c) != c.def.poder:
			nota = "Poder actual: %d (base %d)" % [p.poder_carta(c), c.def.poder]
		CartaDetalle.mostrar(_capa, c.def, p.poder_carta(c), nota)
	else:
		_actualizar_info("El rival jugó una carta boca abajo: se revela al terminar el turno.")


func _se_puede_soltar(zi: int, datos: Variant) -> bool:
	if _ocupado or not datos is Dictionary or not datos.has("carta"):
		return false
	var idx: int = p.manos[Partida.HUMANO].find(datos["carta"])
	return p.puede_jugar(Partida.HUMANO, idx, zi) == ""


func _intentar_jugar(def: CartaDef, zi: int) -> void:
	var idx: int = p.manos[Partida.HUMANO].find(def)
	var motivo := p.puede_jugar(Partida.HUMANO, idx, zi)
	if motivo != "":
		_actualizar_info(motivo)
		return
	p.jugar(Partida.HUMANO, idx, zi)
	_seleccion = null
	_refrescar()


func _terminar_turno() -> void:
	if _ocupado or p.terminada:
		return
	_ocupado = true
	_seleccion = null
	_refrescar()
	p.comenzar_resolucion()
	if p.hay_por_revelar():
		_aviso("Revelas primero" if p.primero == Partida.HUMANO else "El rival revela primero", "", 0.9)
		await _esperar(0.7)
	while p.hay_por_revelar():
		var c := p.revelar_siguiente()
		_refrescar()
		_animar_revelado(c.uid)
		await _esperar(PAUSA_REVELAR)
	p.cerrar_turno()
	if p.terminada:
		_refrescar()
		await _esperar(0.6)
		_mostrar_resultado()
		return
	IA.jugar_turno(p, Partida.RIVAL, Juego.rng)
	_ocupado = false
	_refrescar()
	if p.turno <= p.zonas.size():
		var z := p.zonas[p.turno - 1]
		_aviso("Turno %d" % p.turno, "Se revela %s" % z.lugar.nombre)
	elif p.turno == Reglas.TURNOS:
		_aviso("¡Último turno!", "")
	else:
		_aviso("Turno %d" % p.turno, "")


func atras() -> void:
	if p.terminada:
		ir_a.emit("menu")
		return
	Dialogo.mostrar(_capa, "¿Abandonar la partida?", "Contará como derrota.", [
		["Seguir jugando", null, true],
		["Abandonar", func() -> void:
			Juego.progreso.registrar_resultado(Partida.RIVAL)
			Juego.guardar()
			ir_a.emit("menu")],
	])


# --- Animaciones y avisos ----------------------------------------------------------

func _esperar(segundos: float) -> Signal:
	return get_tree().create_timer(segundos).timeout


func _animar_revelado(uid: int) -> void:
	var v: CartaVista = _vistas.get(uid)
	if v == null:
		return
	v.scale = Vector2(1.35, 1.35)
	v.z_index = 5
	var t := v.create_tween()
	t.tween_property(v, "scale", Vector2.ONE, 0.28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_callback(func() -> void: v.z_index = 0)


func _aviso(titulo: String, subtitulo: String, duracion := 1.5) -> void:
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", Estilo.caja(Color(0.06, 0.07, 0.1, 0.92), 18, 2, Estilo.ACENTO, 22))
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var caja := VBoxContainer.new()
	caja.add_child(Estilo.titulo(titulo, 40, Estilo.ACENTO))
	if subtitulo != "":
		caja.add_child(Estilo.etiqueta(subtitulo, 22, Estilo.TEXTO, HORIZONTAL_ALIGNMENT_CENTER))
	panel.add_child(caja)
	_capa.add_child(panel)
	panel.reset_size()
	panel.position = Vector2((size.x - panel.size.x) / 2, size.y * 0.36)
	panel.modulate.a = 0.0
	var t := panel.create_tween()
	t.tween_property(panel, "modulate:a", 1.0, 0.15)
	t.tween_interval(duracion)
	t.tween_property(panel, "modulate:a", 0.0, 0.25)
	t.tween_callback(panel.queue_free)


func _mostrar_resultado() -> void:
	var r := p.resultado()
	var ganador: int = r["ganador"]
	var premio := Juego.progreso.registrar_resultado(ganador)
	Juego.guardar()
	var titulo := "¡Ganaste!" if ganador == Partida.HUMANO else ("Perdiste" if ganador == Partida.RIVAL else "Empate")
	var zonas: Array = r["zonas_ganadas"]
	var detalle := "Zonas ganadas: %d – %d" % [zonas[0], zonas[1]]
	if zonas[0] == zonas[1]:
		var total: Array = r["poder_total"]
		detalle += "\nPoder total: %d – %d" % [total[0], total[1]]
	detalle += "\n\n+%d lucas" % premio
	Dialogo.mostrar(_capa, titulo, detalle, [
		["Jugar otra", func() -> void: ir_a.emit("partida"), true],
		["Ver el tablero", func() -> void: _ver_tablero_final()],
		["Menú", func() -> void: ir_a.emit("menu")],
	])


func _ver_tablero_final() -> void:
	_texto_ayuda = "Partida terminada. Toca una carta para verla o × para volver al menú."
	_ocupado = false
	_refrescar()


## Solo para generar capturas: juega n turnos automáticamente (la IA juega por
## ambos lados), deja una carta tuya boca abajo y otra seleccionada.
func simular_turnos(n: int) -> void:
	for i in n:
		IA.jugar_turno(p, Partida.HUMANO, Juego.rng)
		p.terminar_turno()
		if p.terminada:
			break
		IA.jugar_turno(p, Partida.RIVAL, Juego.rng)
	var plan := IA.planificar(p, Partida.HUMANO, Juego.rng)
	if not plan.is_empty():
		p.jugar(Partida.HUMANO, p.manos[Partida.HUMANO].find(plan[0]["carta"]), plan[0]["zona"])
	for def in p.manos[Partida.HUMANO]:
		if def.costo <= p.energia[Partida.HUMANO]:
			_seleccion = def
			break
	_refrescar()


## Solo para pruebas: juega la partida completa usando la misma interfaz que el
## jugador (seleccionar carta, tocar zona, terminar turno) con la IA eligiendo.
func autojugar() -> void:
	while not p.terminada:
		await _esperar(0.3)
		for paso in IA.planificar(p, Partida.HUMANO, Juego.rng):
			_tocar_mano(null, paso["carta"])
			_tocar_zona(paso["zona"])
		await _terminar_turno()
