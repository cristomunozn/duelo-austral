class_name Pantalla
extends Control
## Base de las pantallas: avisa a la escena principal cuando hay que cambiar de pantalla.

signal ir_a(pantalla: String)


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_PASS


## Atrás en Android (o Escape): por defecto vuelve al menú.
func atras() -> void:
	ir_a.emit("menu")


## Encabezado con botón «volver», título y lucas del jugador.
func encabezado(titulo: String, con_lucas := true) -> HBoxContainer:
	var barra := HBoxContainer.new()
	barra.add_theme_constant_override("separation", 16)
	var volver := Button.new()
	volver.text = "‹ Volver"
	volver.custom_minimum_size = Vector2(150, 60)
	volver.pressed.connect(atras)
	barra.add_child(volver)
	var t := Estilo.titulo(titulo, 38, Estilo.TEXTO, HORIZONTAL_ALIGNMENT_LEFT)
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	barra.add_child(t)
	if con_lucas:
		barra.add_child(etiqueta_lucas())
	return barra


func etiqueta_lucas() -> Label:
	var l := Estilo.etiqueta("%s lucas" % Estilo.lucas(Juego.progreso.lucas), 24, Estilo.ACENTO)
	l.name = "Lucas"
	return l
