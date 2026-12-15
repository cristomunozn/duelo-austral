extends Control
## Escena principal: cambia entre pantallas y maneja el botón «atrás».
##
## Modo captura (para generar imágenes del juego):
##   godot --path . --disable-vsync -- --captura=salida.png --pantalla=partida --turnos=3
## Con --autojugar=1 juega una partida completa usando la interfaz (en la CI,
## con --headless, sirve de prueba de las pantallas).

var _actual: Pantalla
## Donde se dibujan las pantallas: este nodo, o un lienzo fuera de pantalla en el modo captura.
var _lienzo: Control = self
var _vista_captura: SubViewport


func _ready() -> void:
	theme = Estilo.tema()
	var args := _argumentos()
	if args.has("captura"):
		_preparar_lienzo_captura(args)
	var fondo := ColorRect.new()
	fondo.color = Estilo.FONDO
	_lienzo.add_child(fondo)
	fondo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	ir(args.get("pantalla", "menu"))
	if args.has("captura"):
		_capturar(args)
	elif not Juego.catalogo.errores.is_empty():
		var lista := "\n".join(Juego.catalogo.errores.slice(0, 6))
		Dialogo.mostrar(self, "Revisa tus cartas", "Estas cartas o lugares tienen errores y no se cargaron:\n\n" + lista,
			[["Entendido", null, true]])


func ir(nombre: String) -> void:
	if _actual:
		_actual.queue_free()
	match nombre:
		"partida":
			_actual = PantallaPartida.new()
		"coleccion":
			_actual = PantallaColeccion.new()
		"mazo":
			_actual = PantallaMazo.new()
		"sobres":
			_actual = PantallaSobres.new()
		_:
			_actual = PantallaMenu.new()
	_lienzo.add_child(_actual)
	_actual.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_actual.ir_a.connect(ir, CONNECT_DEFERRED)


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST and _actual:
		_actual.atras()


func _unhandled_input(evento: InputEvent) -> void:
	if evento.is_action_pressed("ui_cancel") and _actual:
		_actual.atras()


func _argumentos() -> Dictionary:
	var args := {}
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--") and "=" in a:
			var partes := a.substr(2).split("=", true, 1)
			args[partes[0]] = partes[1]
	return args


## La captura se dibuja en un SubViewport del tamaño pedido (720x1280 por
## defecto), así no depende del tamaño de la pantalla del computador.
func _preparar_lienzo_captura(args: Dictionary) -> void:
	var medida: PackedStringArray = str(args.get("tamano", "720x1280")).split("x")
	_vista_captura = SubViewport.new()
	_vista_captura.size = Vector2i(medida[0].to_int(), medida[1].to_int())
	_vista_captura.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(_vista_captura)
	_lienzo = Control.new()
	_lienzo.theme = theme
	_vista_captura.add_child(_lienzo)
	_lienzo.position = Vector2.ZERO
	_lienzo.size = Vector2(_vista_captura.size)


func _capturar(args: Dictionary) -> void:
	if _actual is PantallaPartida and args.has("turnos"):
		_actual.simular_turnos(int(args["turnos"]))
	if _actual is PantallaPartida and args.has("autojugar"):
		await _actual.autojugar()
		if DisplayServer.get_name() == "headless":
			# Prueba de la interfaz en la CI: no hay imagen que guardar.
			var r: Dictionary = _actual.p.resultado()
			print("Partida automática terminada: zonas %s, ganador %d" % [str(r["zonas_ganadas"]), r["ganador"]])
			get_tree().quit(0 if _actual.p.terminada else 1)
			return
	if args.has("detalle") and Juego.catalogo.cartas.has(args["detalle"]):
		CartaDetalle.mostrar(_lienzo, Juego.catalogo.carta(args["detalle"]))
	for i in 30:
		await get_tree().process_frame
	await get_tree().create_timer(float(args.get("espera", "2.2"))).timeout
	var imagen := _vista_captura.get_texture().get_image()
	imagen.save_png(args["captura"])
	print("Captura guardada en ", args["captura"])
	get_tree().quit()
