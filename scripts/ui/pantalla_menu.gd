class_name PantallaMenu
extends Pantalla
## Menú principal.

const CARTAS_PORTADA := ["caleuche", "violeta_parra", "huaso"]


func _ready() -> void:
	var raiz := VBoxContainer.new()
	raiz.add_theme_constant_override("separation", 16)
	raiz.alignment = BoxContainer.ALIGNMENT_CENTER
	var m := Estilo.margen(raiz, 48)
	add_child(m)
	m.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var logo := VBoxContainer.new()
	logo.add_theme_constant_override("separation", -34)
	logo.add_child(Estilo.titulo("CHILEAN", 96, Estilo.ACENTO))
	logo.add_child(Estilo.titulo("TCG", 84, Estilo.COPIHUE))
	raiz.add_child(logo)
	raiz.add_child(Estilo.etiqueta("Leyendas, próceres y personajes de Chile", 23, Estilo.TEXTO_SUAVE, HORIZONTAL_ALIGNMENT_CENTER))
	raiz.add_child(_abanico())

	var pr := Juego.progreso
	var resumen := "%s lucas" % Estilo.lucas(pr.lucas)
	if pr.partidas > 0:
		resumen += "   ·   %d victorias en %d partidas" % [pr.victorias, pr.partidas]
	var etiqueta_lucas := Estilo.etiqueta(resumen, 22, Estilo.ACENTO, HORIZONTAL_ALIGNMENT_CENTER)
	_truco_lucas(etiqueta_lucas)
	raiz.add_child(etiqueta_lucas)

	var jugar := Estilo.boton("Jugar", true)
	jugar.custom_minimum_size.y = 84
	jugar.add_theme_font_size_override("font_size", 32)
	jugar.pressed.connect(func() -> void: ir_a.emit("partida"))
	raiz.add_child(jugar)

	var grilla := GridContainer.new()
	grilla.columns = 2
	grilla.add_theme_constant_override("h_separation", 14)
	grilla.add_theme_constant_override("v_separation", 14)
	for item in [["Sobres", "sobres"], ["Mazo", "mazo"], ["Colección", "coleccion"], ["Cómo jugar", ""]]:
		var b := Estilo.boton(item[0])
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var destino: String = item[1]
		if destino == "":
			b.pressed.connect(_como_jugar)
		else:
			b.pressed.connect(func() -> void: ir_a.emit(destino))
		grilla.add_child(b)
	raiz.add_child(grilla)

	var opciones := Button.new()
	opciones.text = "Opciones"
	opciones.flat = true
	opciones.add_theme_color_override("font_color", Estilo.TEXTO_SUAVE)
	opciones.pressed.connect(_opciones)
	raiz.add_child(opciones)


## Tres cartas en abanico como portada.
func _abanico() -> Control:
	var caja := Control.new()
	caja.custom_minimum_size = Vector2(0, 330)
	var ids: Array = CARTAS_PORTADA.filter(func(id: String) -> bool: return Juego.catalogo.cartas.has(id))
	if ids.size() < 3:
		ids = Juego.catalogo.orden.slice(-3)
	var angulos := [-12.0, 0.0, 12.0]
	for i in ids.size():
		var v := CartaVista.new().configurar(Juego.catalogo.carta(ids[i]))
		v.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v.custom_minimum_size = Vector2.ZERO
		v.size = Vector2(190, 266)
		v.pivot_offset = Vector2(95, 300)
		v.rotation_degrees = angulos[i]
		caja.add_child(v)
		v.set_meta("i", i)
	caja.resized.connect(func() -> void:
		for v in caja.get_children():
			var i: int = v.get_meta("i")
			v.position = Vector2(caja.size.x / 2 - 95 + (i - 1) * 150, 30 + (0 if i == 1 else 18)))
	return caja


## Función oculta de la versión beta: tocar el contador de lucas 5 veces
## seguidas (en menos de 2 segundos) regala 1.000 lucas.
func _truco_lucas(etiqueta: Label) -> void:
	const TOQUES := 5
	const REGALO := 1000
	var toques: Array[int] = []
	etiqueta.mouse_filter = Control.MOUSE_FILTER_STOP
	etiqueta.gui_input.connect(func(e: InputEvent) -> void:
		if not (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT):
			return
		var ahora := Time.get_ticks_msec()
		toques.append(ahora)
		while toques.size() > 0 and ahora - toques[0] > 2000:
			toques.pop_front()
		if toques.size() < TOQUES:
			return
		toques.clear()
		Juego.progreso.lucas += REGALO
		Juego.guardar()
		Dialogo.mostrar(self, "+%s lucas" % Estilo.lucas(REGALO), "Regalo de la versión beta. Ahora tienes %s lucas." % Estilo.lucas(Juego.progreso.lucas),
			[["¡Gracias!", func() -> void: ir_a.emit("menu"), true]]))


func _como_jugar() -> void:
	var texto := "\n".join([
		"• Cada partida dura %d turnos y se juega en 3 lugares de Chile. En los turnos 1, 2 y 3 se revela un lugar nuevo." % Reglas.TURNOS,
		"• En cada turno tienes tanta energía como el número del turno. Juega cartas mientras te alcance.",
		"• Tus cartas quedan boca abajo hasta que terminas el turno. Luego se revelan: primero las de quien va ganando.",
		"• Cada lugar acepta hasta %d cartas por jugador y muchos tienen un efecto especial." % Reglas.CAPACIDAD_ZONA,
		"• Al final gana quien tenga más poder en 2 de los 3 lugares. Si empatan, gana quien sume más poder total.",
		"• Cada partida te da lucas. Ábrelas en sobres para conseguir cartas nuevas y mejora tu mazo.",
	])
	Dialogo.mostrar(self, "Cómo jugar", texto, [["¡Vamos!", null, true]])


func _opciones() -> void:
	Dialogo.mostrar(self, "Opciones", "Versión %s" % ProjectSettings.get_setting("application/config/version"), [
		["Música: %s" % ("sí" if Sonido.musica_activa else "no"), func() -> void:
			Sonido.cambiar_musica(not Sonido.musica_activa)
			_opciones()],
		["Sonidos: %s" % ("sí" if Sonido.efectos_activos else "no"), func() -> void:
			Sonido.cambiar_efectos(not Sonido.efectos_activos)
			_opciones()],
		["Desbloquear todas las cartas (modo prueba)", func() -> void:
			Juego.progreso.desbloquear_todo(Juego.catalogo)
			Juego.guardar()
			Dialogo.mostrar(self, "Listo", "Ahora tienes todas las cartas para probar mazos.", [["OK", null, true]])],
		["Reiniciar progreso", _confirmar_reinicio],
		["Cerrar", null, true],
	])


func _confirmar_reinicio() -> void:
	Dialogo.mostrar(self, "¿Reiniciar progreso?", "Perderás tus cartas, lucas y estadísticas.", [
		["Cancelar", null, true],
		["Sí, reiniciar", func() -> void:
			Juego.progreso = Progreso.nuevo(Juego.catalogo)
			Juego.guardar()
			ir_a.emit("menu")],
	])


func atras() -> void:
	get_tree().quit()
