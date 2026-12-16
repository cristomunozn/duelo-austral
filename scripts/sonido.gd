extends Node
## Autoload «Sonido»: música de fondo en bucle y efectos de sonido.
## Los archivos están en sonidos/ y se generan con herramientas/generar_sonidos.py.
## La música y los efectos se pueden apagar en Opciones (se guarda en user://ajustes.cfg).

const RUTA_AJUSTES := "user://ajustes.cfg"
const MUSICA := "res://sonidos/musica.wav"
const VOLUMEN_MUSICA_DB := -9.0
const VOLUMEN_EFECTOS_DB := -3.0
## Reproductores de efectos: cuántos sonidos pueden sonar a la vez.
const CANALES := 6

var musica_activa := true
var efectos_activos := true

var _musica: AudioStreamPlayer
var _canales: Array[AudioStreamPlayer] = []
var _cache := {}
## Sin ventana (tests y exportación en la CI) no suena nada: no hace falta, y
## Godot avisa de audio sin liberar si el programa se cierra mientras suena.
var _sin_audio := DisplayServer.get_name() == "headless"


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var ajustes := ConfigFile.new()
	if ajustes.load(RUTA_AJUSTES) == OK:
		musica_activa = bool(ajustes.get_value("sonido", "musica", true))
		efectos_activos = bool(ajustes.get_value("sonido", "efectos", true))
	_musica = AudioStreamPlayer.new()
	_musica.stream = load(MUSICA) if ResourceLoader.exists(MUSICA) else null
	_musica.volume_db = VOLUMEN_MUSICA_DB
	add_child(_musica)
	for i in CANALES:
		var p := AudioStreamPlayer.new()
		p.volume_db = VOLUMEN_EFECTOS_DB
		add_child(p)
		_canales.append(p)
	_actualizar_musica()


## Toca un efecto de sonido. «nombre» es el archivo en sonidos/ sin extensión.
## Devuelve el reproductor (para poder detenerlo) o null si no sonó.
func tocar(nombre: String, volumen_db := 0.0, tono := 1.0) -> AudioStreamPlayer:
	if not efectos_activos or _sin_audio:
		return null
	var stream := _cargar(nombre)
	if stream == null:
		return null
	var canal := _canal_libre()
	canal.stream = stream
	canal.volume_db = VOLUMEN_EFECTOS_DB + volumen_db
	canal.pitch_scale = tono
	canal.play()
	return canal


func cambiar_musica(activa: bool) -> void:
	musica_activa = activa
	_actualizar_musica()
	_guardar()


func cambiar_efectos(activos: bool) -> void:
	efectos_activos = activos
	if not activos:
		for c in _canales:
			c.stop()
	_guardar()


func _actualizar_musica() -> void:
	if _sin_audio:
		return
	if musica_activa and _musica.stream and not _musica.playing:
		_musica.play()
	elif not musica_activa:
		_musica.stop()


func _cargar(nombre: String) -> AudioStream:
	if not _cache.has(nombre):
		var ruta := "res://sonidos/%s.wav" % nombre
		_cache[nombre] = load(ruta) if ResourceLoader.exists(ruta) else null
	return _cache[nombre]


## Un reproductor libre o, si todos suenan, el que lleva más tiempo sonando.
func _canal_libre() -> AudioStreamPlayer:
	var elegido := _canales[0]
	var mayor := -1.0
	for c in _canales:
		if not c.playing:
			return c
		if c.get_playback_position() > mayor:
			mayor = c.get_playback_position()
			elegido = c
	return elegido


func _guardar() -> void:
	var ajustes := ConfigFile.new()
	ajustes.load(RUTA_AJUSTES)
	ajustes.set_value("sonido", "musica", musica_activa)
	ajustes.set_value("sonido", "efectos", efectos_activos)
	ajustes.save(RUTA_AJUSTES)
