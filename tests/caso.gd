extends RefCounted
## Base de los tests: afirmaciones simples que registran los fallos.

var fallos: Array[String] = []


func afirmar(condicion: bool, mensaje := "se esperaba verdadero") -> void:
	if not condicion:
		fallos.append(mensaje)


func igual(obtenido: Variant, esperado: Variant, mensaje := "") -> void:
	if typeof(obtenido) != typeof(esperado) or obtenido != esperado:
		fallos.append("%s (obtenido: %s, esperado: %s)" % [mensaje, str(obtenido), str(esperado)])


## Catálogo pequeño y controlado para probar reglas sin depender de los datos reales.
func catalogo_prueba(extra_cartas: Array = [], extra_lugares: Array = []) -> Catalogo:
	var cartas: Array = [
		{"id": "a1", "nombre": "Uno", "categoria": "mito", "rareza": "comun", "costo": 1, "poder": 1},
		{"id": "a2", "nombre": "Dos", "categoria": "mito", "rareza": "comun", "costo": 2, "poder": 2},
		{"id": "a3", "nombre": "Tres", "categoria": "historico", "rareza": "comun", "costo": 3, "poder": 3},
		{"id": "a4", "nombre": "Cuatro", "categoria": "popular", "rareza": "comun", "costo": 4, "poder": 4},
		{"id": "a5", "nombre": "Cinco", "categoria": "popular", "rareza": "rara", "costo": 5, "poder": 5},
		{"id": "a6", "nombre": "Seis", "categoria": "historico", "rareza": "epica", "costo": 6, "poder": 6},
	]
	cartas.append_array(extra_cartas)
	var lugares: Array = [
		{"id": "l0", "nombre": "Lugar 0"},
		{"id": "l1", "nombre": "Lugar 1"},
		{"id": "l2", "nombre": "Lugar 2"},
	]
	lugares.append_array(extra_lugares)
	var cat := Catalogo.desde_datos({"cartas": cartas}, {"lugares": lugares})
	assert(cat.errores.is_empty(), str(cat.errores))
	return cat


## Partida lista en el turno 6 (6 de energía, todas las zonas reveladas),
## con manos controladas: cada jugador tiene exactamente las cartas indicadas.
func partida_turno_final(cat: Catalogo, mano_humano: Array, mano_rival: Array, lugares := ["l0", "l1", "l2"]) -> Partida:
	var p := Partida.nueva(cat, [], [], lugares, 1234)
	while p.turno < Reglas.TURNOS:
		p.terminar_turno()
	p.manos = [mano_humano.map(func(id: String) -> CartaDef: return cat.carta(id)),
		mano_rival.map(func(id: String) -> CartaDef: return cat.carta(id))]
	p.energia = [20, 20]
	return p
