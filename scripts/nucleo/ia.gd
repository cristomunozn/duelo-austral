class_name IA
extends RefCounted
## Rival controlado por la computadora.
##
## Cada turno prueba las combinaciones de cartas de su mano que aprovechan mejor
## la energía, las ubica una a una en la zona donde más suman (simulando la
## jugada sobre una copia de la partida) y se queda con la mejor combinación.
## Solo ve las cartas reveladas: no conoce lo que el jugador dejó boca abajo.

const MAX_COMBINACIONES := 24


static func jugar_turno(p: Partida, j: int, rng: RandomNumberGenerator) -> void:
	var plan := planificar(p, j, rng)
	for paso in plan:
		var idx: int = p.manos[j].find(paso["carta"])
		p.jugar(j, idx, paso["zona"])


## Devuelve una lista de {"carta": CartaDef, "zona": int}.
static func planificar(p: Partida, j: int, rng: RandomNumberGenerator) -> Array:
	var mano: Array = p.manos[j]
	var combinaciones := _combinaciones(mano, p.energia[j])
	if combinaciones.is_empty():
		return []
	# Se priorizan las que gastan más energía; entre ellas, algunas al azar.
	combinaciones.sort_custom(func(a: Array, b: Array) -> bool: return _costo(a) > _costo(b))
	var gasto_max := _costo(combinaciones[0])
	var candidatas := combinaciones.filter(func(c: Array) -> bool: return _costo(c) >= gasto_max - 1)
	_barajar(candidatas, rng)
	candidatas = candidatas.slice(0, MAX_COMBINACIONES)

	var mejor_plan: Array = []
	var mejor_puntaje := -INF
	for combinacion in candidatas:
		var resultado := _ubicar(p, j, combinacion)
		var puntaje: float = resultado["puntaje"] + _costo(combinacion) * 1.5 + rng.randf() * 0.8
		if puntaje > mejor_puntaje:
			mejor_puntaje = puntaje
			mejor_plan = resultado["plan"]
	return mejor_plan


## Ubica las cartas de mayor a menor costo, cada una en su mejor zona.
static func _ubicar(p: Partida, j: int, combinacion: Array) -> Dictionary:
	var sim := p.duplicar()
	var cartas := combinacion.duplicate()
	cartas.sort_custom(func(a: CartaDef, b: CartaDef) -> bool: return a.costo > b.costo)
	var plan: Array = []
	for def in cartas:
		var mejor_zona := -1
		var mejor := -INF
		for zi in sim.zonas.size():
			var idx: int = sim.manos[j].find(def)
			if sim.puede_jugar(j, idx, zi) != "":
				continue
			var prueba := sim.duplicar()
			var c := prueba.jugar(j, idx, zi)
			prueba.revelar_ahora(c)
			var v := puntaje(prueba, j)
			if v > mejor:
				mejor = v
				mejor_zona = zi
		if mejor_zona >= 0:
			var c2 := sim.jugar(j, sim.manos[j].find(def), mejor_zona)
			sim.revelar_ahora(c2)
			plan.append({"carta": def, "zona": mejor_zona})
	return {"plan": plan, "puntaje": puntaje(sim, j)}


## Qué tan buena es la posición para el jugador j (mayor es mejor).
static func puntaje(p: Partida, j: int) -> float:
	var s := 0.0
	for zi in p.zonas.size():
		var dif := p.poder_zona(zi, j) - p.poder_zona(zi, 1 - j)
		s += clampf(dif, -10, 10) * 0.6
		if dif > 0:
			s += 4.0
		elif dif < 0:
			s -= 4.0
	s += p.energia_extra[j] * 1.5
	s += p.manos[j].size() * 0.4
	return s


static func _combinaciones(mano: Array, energia: int) -> Array:
	var resultado: Array = []
	var n := mano.size()
	for mascara in range(1, 1 << n):
		var combinacion: Array = []
		var costo := 0
		for i in n:
			if mascara & (1 << i):
				combinacion.append(mano[i])
				costo += mano[i].costo
		if costo <= energia:
			resultado.append(combinacion)
	return resultado


static func _costo(combinacion: Array) -> int:
	var total := 0
	for def in combinacion:
		total += def.costo
	return total


static func _barajar(lista: Array, rng: RandomNumberGenerator) -> void:
	for i in range(lista.size() - 1, 0, -1):
		var k := rng.randi_range(0, i)
		var t: Variant = lista[i]
		lista[i] = lista[k]
		lista[k] = t
