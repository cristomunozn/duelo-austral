extends Node
## Autoload «Juego»: catálogo de cartas y progreso del jugador, compartidos
## por todas las pantallas.

var catalogo: Catalogo
var progreso: Progreso
var rng := RandomNumberGenerator.new()


func _ready() -> void:
	rng.randomize()
	catalogo = Catalogo.desde_archivos()
	for e in catalogo.errores:
		push_error(e)
	progreso = Progreso.cargar(catalogo)


func guardar() -> void:
	progreso.guardar()


func nueva_partida() -> Partida:
	var lugares := Partida.lugares_al_azar(catalogo, rng)
	var p := Partida.nueva(catalogo, progreso.mazo, mazo_rival(), lugares, rng.randi() + 1)
	return p


## Mazo del rival: 12 cartas al azar del catálogo, con al menos 5 baratas para
## que tenga jugadas en los primeros turnos. Las raras aparecen menos.
func mazo_rival() -> Array:
	var peso := {"comun": 6, "rara": 4, "epica": 2, "legendaria": 1}
	var baratas: Array = []
	var resto: Array = []
	for def in catalogo.todas():
		for i in peso.get(def.rareza, 1):
			(baratas if def.costo <= 2 else resto).append(def.id)
	var mazo: Array = []
	_tomar(baratas, mazo, 5)
	resto.append_array(baratas)
	_tomar(resto, mazo, Reglas.TAMANO_MAZO)
	return mazo


func _tomar(fuente: Array, mazo: Array, hasta: int) -> void:
	var intentos := 0
	while mazo.size() < hasta and intentos < 1000:
		intentos += 1
		var id: String = fuente[rng.randi_range(0, fuente.size() - 1)]
		if id not in mazo:
			mazo.append(id)
