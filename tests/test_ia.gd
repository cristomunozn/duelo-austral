extends "res://tests/caso.gd"
## Simula partidas completas con los datos reales para detectar errores de
## reglas que solo aparecen con combinaciones raras de cartas y lugares.


func _mazo_al_azar(cat: Catalogo, rng: RandomNumberGenerator) -> Array:
	var ids: Array = cat.orden.duplicate()
	for i in range(ids.size() - 1, 0, -1):
		var k := rng.randi_range(0, i)
		var t: Variant = ids[i]
		ids[i] = ids[k]
		ids[k] = t
	return ids.slice(0, Reglas.TAMANO_MAZO)


## Jugador de referencia que juega cartas al azar mientras le alcance la energía.
func _jugar_al_azar(p: Partida, j: int, rng: RandomNumberGenerator) -> void:
	for intento in 20:
		var idx := rng.randi_range(0, p.manos[j].size() - 1)
		var zi := rng.randi_range(0, Reglas.ZONAS - 1)
		if p.manos[j].size() > 0 and p.puede_jugar(j, idx, zi) == "":
			p.jugar(j, idx, zi)


func _jugar_partida(cat: Catalogo, rng: RandomNumberGenerator, ia_contra_ia: bool) -> Partida:
	var p := Partida.nueva(cat, _mazo_al_azar(cat, rng), _mazo_al_azar(cat, rng),
		Partida.lugares_al_azar(cat, rng), rng.randi() + 1)
	while not p.terminada:
		if ia_contra_ia:
			IA.jugar_turno(p, 0, rng)
		else:
			_jugar_al_azar(p, 0, rng)
		IA.jugar_turno(p, 1, rng)
		for j in 2:
			afirmar(p.energia[j] >= 0, "energía nunca negativa")
			afirmar(p.manos[j].size() <= Reglas.MANO_MAXIMA, "mano máxima")
			for zi in Reglas.ZONAS:
				afirmar(p.zonas[zi].cartas[j].size() <= Reglas.CAPACIDAD_ZONA, "capacidad de zona")
		p.terminar_turno()
	return p


func test_partidas_completas_ia_contra_ia_sin_errores() -> void:
	var cat := Catalogo.desde_archivos()
	var rng := RandomNumberGenerator.new()
	rng.seed = 2026
	for i in 60:
		var p := _jugar_partida(cat, rng, true)
		afirmar(p.terminada and p.turno == Reglas.TURNOS, "termina en el turno 6")
		afirmar(p.resultado()["ganador"] in [-1, 0, 1], "resultado válido")
		if not fallos.is_empty():
			return


func test_la_ia_le_gana_a_un_jugador_al_azar() -> void:
	var cat := Catalogo.desde_archivos()
	var rng := RandomNumberGenerator.new()
	rng.seed = 77
	var victorias_ia := 0
	var n := 80
	for i in n:
		if _jugar_partida(cat, rng, false).resultado()["ganador"] == 1:
			victorias_ia += 1
	afirmar(victorias_ia >= n * 0.75, "la IA ganó %d de %d contra jugadas al azar" % [victorias_ia, n])


func test_la_ia_usa_su_energia() -> void:
	var cat := Catalogo.desde_archivos()
	var rng := RandomNumberGenerator.new()
	rng.seed = 8
	var p := Partida.nueva(cat, _mazo_al_azar(cat, rng), _mazo_al_azar(cat, rng), Partida.lugares_al_azar(cat, rng), 8)
	p.terminar_turno()
	p.terminar_turno()
	# Turno 3: con 3 de energía y una mano con cartas baratas, debe jugar algo.
	p.manos[1] = [cat.carta("tue_tue"), cat.carta("chonchon"), cat.carta("lautaro")]
	IA.jugar_turno(p, 1, rng)
	igual(p.energia[1], 0, "gastó los 3 de energía (1 + 2)")
	igual(p.pendientes[1].size(), 2, "jugó dos cartas")
