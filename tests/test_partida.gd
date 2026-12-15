extends "res://tests/caso.gd"


func test_energia_igual_al_turno_y_zonas_se_revelan_de_a_una() -> void:
	var cat := catalogo_prueba()
	var mazo := ["a1", "a2", "a3", "a4", "a5", "a6"]
	var p := Partida.nueva(cat, mazo, mazo, ["l0", "l1", "l2"], 7)
	igual(p.turno, 1, "empieza en el turno 1")
	igual(p.energia, [1, 1], "energía del turno 1")
	igual(p.manos[0].size(), Reglas.MANO_INICIAL + 1, "mano inicial más el robo del turno")
	igual([p.zonas[0].revelada, p.zonas[1].revelada, p.zonas[2].revelada], [true, false, false], "turno 1: solo la primera zona")
	p.terminar_turno()
	igual(p.energia, [2, 2], "energía del turno 2")
	igual(p.zonas[1].revelada, true, "turno 2: segunda zona")
	p.terminar_turno()
	igual(p.zonas[2].revelada, true, "turno 3: tercera zona")


func test_no_se_puede_jugar_sin_energia_ni_en_zona_llena() -> void:
	var cat := catalogo_prueba()
	var p := partida_turno_final(cat, ["a6", "a1", "a1", "a1", "a1", "a1"], [])
	p.energia = [5, 5]
	afirmar(p.puede_jugar(0, 0, 0).begins_with("No te alcanza"), "costo 6 con 5 de energía")
	for i in Reglas.CAPACIDAD_ZONA:
		afirmar(p.jugar(0, 1, 0) != null, "cabe la carta %d" % (i + 1))
	igual(p.puede_jugar(0, 1, 0), "Lugar 0 está llena.", "zona llena")
	igual(p.energia[0], 1, "se descontó la energía")


func test_deshacer_devuelve_la_carta_y_la_energia() -> void:
	var cat := catalogo_prueba()
	var p := partida_turno_final(cat, ["a3"], [])
	var c := p.jugar(0, 0, 1)
	igual(p.energia[0], 17, "gastó 3")
	afirmar(p.deshacer(0, c), "se puede deshacer")
	igual(p.energia[0], 20, "recupera la energía")
	igual(p.manos[0].size(), 1, "vuelve a la mano")
	igual(p.zonas[1].cartas[0].size(), 0, "sale de la zona")


func test_gana_quien_gana_mas_zonas_y_desempata_el_poder_total() -> void:
	var cat := catalogo_prueba()
	var p := partida_turno_final(cat, ["a1", "a2"], ["a6"])
	p.jugar(0, 0, 0)       # 1 en zona 0
	p.jugar(0, 0, 1)       # 2 en zona 1
	p.jugar(1, 0, 2)       # 6 en zona 2
	p.terminar_turno()
	afirmar(p.terminada, "la partida termina tras el turno 6")
	var r := p.resultado()
	igual(r["zonas_ganadas"], [2, 1], "zonas ganadas")
	igual(r["ganador"], 0, "gana quien tiene más zonas aunque tenga menos poder")

	var q := partida_turno_final(cat, ["a3"], ["a1", "a2"])
	q.jugar(0, 0, 0)       # 3 contra 3 en la misma zona: empate
	q.jugar(1, 0, 0)
	q.jugar(1, 0, 0)
	q.terminar_turno()
	igual(q.resultado()["ganador"], -1, "empate total")


func test_orden_de_revelado_y_al_revelar_solo_afecta_reveladas() -> void:
	var cat := catalogo_prueba([
		{"id": "buff", "nombre": "Buff", "categoria": "mito", "rareza": "rara", "costo": 1, "poder": 1, "habilidad": "potenciar_aliados_aqui", "valor": 2},
	])
	var p := partida_turno_final(cat, ["a1", "buff", "a2"], [])
	p.primero = 0
	p.jugar(0, 0, 0)   # a1, se revela antes que buff
	p.jugar(0, 0, 0)   # buff
	p.jugar(0, 0, 0)   # a2, se revela después: no recibe el bono
	p.terminar_turno()
	var cartas: Array = p.zonas[0].cartas[0]
	igual(p.poder_carta(cartas[0]), 3, "a1 recibe +2")
	igual(p.poder_carta(cartas[2]), 2, "a2 no recibe nada")


func test_habilidades_constantes_y_de_rival() -> void:
	var cat := catalogo_prueba([
		{"id": "aura", "nombre": "Aura", "categoria": "mito", "rareza": "rara", "costo": 1, "poder": 0, "habilidad": "aura_aliados_aqui", "valor": 1},
		{"id": "maldicion", "nombre": "Maldición", "categoria": "mito", "rareza": "rara", "costo": 1, "poder": 0, "habilidad": "aura_rivales_aqui", "valor": 2},
		{"id": "rayo", "nombre": "Rayo", "categoria": "mito", "rareza": "rara", "costo": 1, "poder": 0, "habilidad": "debilitar_rival_mas_fuerte", "valor": 3},
	])
	var p := partida_turno_final(cat, ["a4", "aura"], ["a2", "maldicion", "rayo"])
	p.primero = 0
	p.jugar(0, 0, 0)
	p.jugar(0, 0, 0)
	p.jugar(1, 0, 0)
	p.jugar(1, 0, 0)
	p.jugar(1, 0, 0)
	p.terminar_turno()
	var a4: Partida.CartaEnJuego = p.zonas[0].cartas[0][0]
	# a4: 4 base +1 (aura propia) -2 (maldición rival) -3 (rayo la eligió por ser la más fuerte) = 0
	igual(p.poder_carta(a4), 0, "a4 con aura, maldición y rayo")
	igual(p.poder_zona(0, 1), 2, "el rival suma 2 + 0 + 0")


func test_efectos_de_lugar() -> void:
	var cat := catalogo_prueba([
		{"id": "doble", "nombre": "Doble", "categoria": "mito", "rareza": "rara", "costo": 1, "poder": 1, "habilidad": "crecer_si_sola", "valor": 2},
	], [
		{"id": "mitico", "nombre": "Mítico", "efecto": "bono_categoria", "categoria": "mito", "valor": 3},
		{"id": "estrecho", "nombre": "Estrecho", "efecto": "capacidad", "valor": 2},
		{"id": "eco", "nombre": "Eco", "efecto": "doble_revelar"},
	])
	var p := partida_turno_final(cat, ["a1", "a3", "a1", "a1", "a1", "doble"], [], ["mitico", "estrecho", "eco"])
	p.jugar(0, 0, 0)   # a1 (mito) en Mítico: 1 + 3
	p.jugar(0, 0, 0)   # a3 (histórico) en Mítico: 3
	p.jugar(0, 0, 1)
	p.jugar(0, 0, 1)
	igual(p.puede_jugar(0, 0, 1), "Estrecho está llena.", "capacidad 2")
	p.jugar(0, 1, 2)   # doble en Eco: crecer_si_sola se activa dos veces
	p.terminar_turno()
	igual(p.poder_zona(0, 0), 7, "bono de categoría solo para mitos")
	igual(p.poder_carta(p.zonas[2].cartas[0][0]), 5, "1 + 2 + 2 con doble revelar")


func test_crecer_cada_turno_y_fin_de_turno() -> void:
	var cat := catalogo_prueba([
		{"id": "crece", "nombre": "Crece", "categoria": "mito", "rareza": "epica", "costo": 1, "poder": 1, "habilidad": "crecer_cada_turno", "valor": 2},
	])
	var p := Partida.nueva(cat, ["crece"], [], ["l0", "l1", "l2"], 3)
	afirmar(p.jugar(0, p.manos[0].find(cat.carta("crece")), 0) != null, "juega en el turno 1")
	for i in Reglas.TURNOS:
		p.terminar_turno()
	afirmar(p.terminada, "terminó")
	igual(p.poder_zona(0, 0), 1 + 2 * Reglas.TURNOS, "creció al final de los 6 turnos")


func test_duplicar_es_independiente() -> void:
	var cat := catalogo_prueba()
	var p := partida_turno_final(cat, ["a1", "a2"], [])
	var copia := p.duplicar()
	copia.jugar(0, 0, 0)
	copia.terminar_turno()
	igual(p.zonas[0].cartas[0].size(), 0, "el original no cambia")
	igual(p.manos[0].size(), 2, "la mano original no cambia")
	afirmar(not p.terminada, "el original sigue en juego")
