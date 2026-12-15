class_name ZonaVista
extends Control
## Una columna del tablero: cartas del rival arriba, el lugar al medio con el
## poder de cada lado, y tus cartas abajo. Acepta cartas arrastradas.

signal tocada(indice: int)
signal carta_soltada(indice: int, datos: Variant)

const SEPARACION := 6

var indice := 0
## Callable(indice, datos) -> bool que decide si se puede soltar una carta aquí.
var validar: Callable

var _ranuras := [Control.new(), Control.new()]   # [propias, rival]
var _vistas := [[], []]
var _panel := PanelContainer.new()
var _fondo := TextureRect.new()
var _nombre := Label.new()
var _efecto := Label.new()
var _poder := [Label.new(), Label.new()]
var _resaltada := false


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	size_flags_vertical = Control.SIZE_EXPAND_FILL

	var columna := VBoxContainer.new()
	columna.add_theme_constant_override("separation", SEPARACION)
	columna.mouse_filter = Control.MOUSE_FILTER_PASS
	add_child(columna)
	columna.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	for j in [Partida.RIVAL, Partida.HUMANO]:
		var r: Control = _ranuras[j]
		r.mouse_filter = Control.MOUSE_FILTER_PASS
		r.size_flags_vertical = Control.SIZE_EXPAND_FILL
		r.resized.connect(_ordenar.bind(j))
		if j == Partida.HUMANO:
			columna.add_child(_crear_panel())
		columna.add_child(r)


func _crear_panel() -> Control:
	_panel.custom_minimum_size = Vector2(0, 210)
	_panel.clip_contents = true
	_panel.mouse_filter = Control.MOUSE_FILTER_PASS
	_fondo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_fondo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_fondo.modulate = Color(1, 1, 1, 0.35)
	_fondo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.add_child(_fondo)

	var caja := VBoxContainer.new()
	caja.mouse_filter = Control.MOUSE_FILTER_IGNORE
	caja.add_theme_constant_override("separation", 2)
	_panel.add_child(caja)
	caja.add_child(_pastilla(_poder[Partida.RIVAL]))
	_nombre.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_nombre.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_nombre.add_theme_font_size_override("font_size", 21)
	_nombre.max_lines_visible = 2
	_nombre.add_theme_color_override("font_color", Estilo.TEXTO)
	caja.add_child(_nombre)
	_efecto.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_efecto.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_efecto.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_efecto.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_efecto.add_theme_font_size_override("font_size", 15)
	_efecto.add_theme_color_override("font_color", Estilo.TEXTO_SUAVE)
	_efecto.custom_minimum_size.x = 10
	_efecto.max_lines_visible = 4
	caja.add_child(_efecto)
	caja.add_child(_pastilla(_poder[Partida.HUMANO]))
	return _panel


func _pastilla(l: Label) -> Control:
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", 24)
	l.custom_minimum_size = Vector2(64, 34)
	l.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


## Actualiza el lugar y los totales de poder.
func mostrar_lugar(z: Partida.Zona, turno_revelado: int, poder_propio: int, poder_rival: int) -> void:
	if z.revelada:
		_nombre.text = z.lugar.nombre
		_efecto.text = z.lugar.texto()
		_fondo.texture = Arte.de_lugar(z.lugar)
	else:
		_nombre.text = "???"
		_efecto.text = "Se revela en el turno %d" % turno_revelado
		_fondo.texture = null
	var poderes := {Partida.HUMANO: poder_propio, Partida.RIVAL: poder_rival}
	for j in poderes:
		var l: Label = _poder[j]
		var gana: bool = poderes[j] > poderes[1 - j]
		l.text = str(poderes[j])
		var color := Estilo.ACENTO if gana else Estilo.PANEL_CLARO
		l.add_theme_stylebox_override("normal", Estilo.caja(color, 17, 0, color, 4))
		l.add_theme_color_override("font_color", Color("1b1407") if gana else Estilo.TEXTO)
	_actualizar_borde()


func resaltar(activo: bool) -> void:
	_resaltada = activo
	_actualizar_borde()


func _actualizar_borde() -> void:
	var borde := Estilo.ACENTO if _resaltada else Estilo.BORDE
	var caja := Estilo.caja(Estilo.PANEL, 16, 3 if _resaltada else 1, borde, 8)
	_panel.add_theme_stylebox_override("panel", caja)


## Reemplaza las cartas de un lado (j) por las vistas dadas.
func poner_cartas(j: int, vistas: Array) -> void:
	for v in _vistas[j]:
		v.queue_free()
	_vistas[j] = vistas
	for v in vistas:
		_ranuras[j].add_child(v)
	_ordenar(j)


## Ubica hasta 4 cartas en una grilla de 2x2, pegadas al lugar.
func _ordenar(j: int) -> void:
	var r: Control = _ranuras[j]
	var ancho := minf((r.size.x - SEPARACION) / 2, ((r.size.y - SEPARACION) / 2) / CartaVista.PROPORCION)
	var alto := ancho * CartaVista.PROPORCION
	var x0 := (r.size.x - (ancho * 2 + SEPARACION)) / 2
	for i in _vistas[j].size():
		var v: CartaVista = _vistas[j][i]
		var fila: int = i / 2
		var col: int = i % 2
		var y: float
		if j == Partida.RIVAL:
			y = r.size.y - alto - fila * (alto + SEPARACION)
		else:
			y = fila * (alto + SEPARACION)
		v.position = Vector2(x0 + col * (ancho + SEPARACION), y)
		v.size = Vector2(ancho, alto)
		v.custom_minimum_size = Vector2.ZERO


func _gui_input(evento: InputEvent) -> void:
	if evento is InputEventMouseButton and not evento.pressed and evento.button_index == MOUSE_BUTTON_LEFT:
		tocada.emit(indice)


func _can_drop_data(_pos: Vector2, datos: Variant) -> bool:
	return validar.is_valid() and validar.call(indice, datos)


func _drop_data(_pos: Vector2, datos: Variant) -> void:
	carta_soltada.emit(indice, datos)
