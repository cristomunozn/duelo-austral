class_name Dialogo
extends Control
## Ventana modal sencilla con un mensaje y botones.


## botones: lista de [texto, Callable o null, principal: bool].
static func mostrar(padre: Control, titulo: String, mensaje: String, botones: Array) -> Dialogo:
	var d := Dialogo.new()
	d.z_index = Estilo.Z_VENTANAS
	padre.add_child(d)
	d.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	d.mouse_filter = Control.MOUSE_FILTER_STOP

	var fondo := ColorRect.new()
	fondo.color = Color(0.02, 0.03, 0.05, 0.8)
	d.add_child(fondo)
	fondo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var centro := CenterContainer.new()
	d.add_child(centro)
	centro.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", Estilo.caja(Estilo.PANEL, 22, 2, Estilo.BORDE, 32))
	panel.custom_minimum_size = Vector2(580, 0)
	centro.add_child(panel)

	var caja := VBoxContainer.new()
	caja.add_theme_constant_override("separation", 18)
	panel.add_child(caja)
	if titulo != "":
		caja.add_child(Estilo.titulo(titulo, 44))
	if mensaje != "":
		caja.add_child(Estilo.parrafo(mensaje, 23, Estilo.TEXTO_SUAVE, HORIZONTAL_ALIGNMENT_CENTER))
	for b in botones:
		var boton := Estilo.boton(b[0], b.size() > 2 and b[2])
		var accion: Variant = b[1]
		boton.pressed.connect(func() -> void:
			d.queue_free()
			if accion is Callable:
				accion.call())
		caja.add_child(boton)
	return d


## Contenedor vacío para armar diálogos con contenido propio.
static func contenido(padre: Control) -> VBoxContainer:
	var d := mostrar(padre, "", "", [])
	var caja: VBoxContainer = d.get_child(1).get_child(0).get_child(0)
	return caja
