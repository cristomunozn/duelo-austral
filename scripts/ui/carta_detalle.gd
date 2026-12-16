class_name CartaDetalle
extends Control
## Vista ampliada de una carta con su habilidad y su frase. Se cierra al tocar.

signal cerrado


static func mostrar(padre: Control, def: CartaDef, poder := -999, nota := "") -> CartaDetalle:
	var d := CartaDetalle.new()
	d.z_index = Estilo.Z_VENTANAS   # sobre cartas que se elevan al animarse
	padre.add_child(d)
	d.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	d._construir(def, poder, nota)
	return d


func _construir(def: CartaDef, poder: int, nota: String) -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	var fondo := ColorRect.new()
	fondo.color = Color(0.02, 0.03, 0.05, 0.86)
	fondo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(fondo)
	fondo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var centro := CenterContainer.new()
	centro.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(centro)
	centro.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var caja := VBoxContainer.new()
	caja.custom_minimum_size = Vector2(560, 0)
	caja.add_theme_constant_override("separation", 14)
	caja.mouse_filter = Control.MOUSE_FILTER_IGNORE
	centro.add_child(caja)

	var carta := CartaVista.new().configurar(def, poder)
	carta.custom_minimum_size = Vector2(330, 330 * CartaVista.PROPORCION)
	carta.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	carta.mouse_filter = Control.MOUSE_FILTER_IGNORE
	caja.add_child(carta)

	caja.add_child(Estilo.titulo(def.nombre, 40))
	var color_rareza: Color = Estilo.COLOR_RAREZA[def.rareza]
	caja.add_child(Estilo.etiqueta("%s · %s" % [def.nombre_rareza(), def.nombre_categoria()], 22, color_rareza, HORIZONTAL_ALIGNMENT_CENTER))

	var texto := def.texto()
	if texto == "":
		texto = "Sin habilidad: puro poder."
	var panel := PanelContainer.new()
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(Estilo.parrafo(texto, 24, Estilo.TEXTO, HORIZONTAL_ALIGNMENT_CENTER))
	caja.add_child(panel)
	if def.frase != "":
		caja.add_child(Estilo.parrafo(def.frase, 21, Estilo.TEXTO_SUAVE, HORIZONTAL_ALIGNMENT_CENTER))
	if nota != "":
		caja.add_child(Estilo.parrafo(nota, 21, Estilo.ACENTO, HORIZONTAL_ALIGNMENT_CENTER))
	caja.add_child(Estilo.etiqueta("Toca para cerrar", 18, Estilo.TEXTO_SUAVE.darkened(0.25), HORIZONTAL_ALIGNMENT_CENTER))

	modulate.a = 0.0
	create_tween().tween_property(self, "modulate:a", 1.0, 0.12)


func _gui_input(evento: InputEvent) -> void:
	if evento is InputEventMouseButton and evento.pressed and evento.button_index == MOUSE_BUTTON_LEFT:
		accept_event()
		cerrado.emit()
		queue_free()
