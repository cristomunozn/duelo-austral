extends "res://tests/caso.gd"

const RUTA_PRUEBA := "user://progreso_test.json"


func test_sobre_trae_cartas_y_la_ultima_es_rara_o_mejor() -> void:
	var cat := Catalogo.desde_archivos()
	var rng := RandomNumberGenerator.new()
	rng.seed = 42
	for i in 300:
		var sobre := Sobres.abrir(cat, {}, rng)
		igual(sobre.size(), Reglas.SOBRES["leyendas"]["cartas"], "cartas por sobre")
		afirmar(sobre[-1]["carta"].rareza != "comun", "la última no es común")


func test_sobre_dorado_trae_5_y_la_ultima_es_epica_o_mejor() -> void:
	var cat := Catalogo.desde_archivos()
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for i in 300:
		var sobre := Sobres.abrir(cat, {}, rng, "dorado")
		igual(sobre.size(), 5, "cartas por sobre dorado")
		afirmar(sobre[-1]["carta"].rareza in ["epica", "legendaria"], "la última es Épica o mejor")


func test_todos_los_sobres_estan_bien_definidos() -> void:
	for tipo in Reglas.SOBRES:
		var s: Dictionary = Reglas.SOBRES[tipo]
		var total := 0
		for r in Reglas.RAREZAS:
			total += int(s["probabilidad"][r])
		igual(total, 100, "%s: las probabilidades suman 100" % tipo)
		afirmar(s["minimo_ultima"] in Reglas.RAREZAS, "%s: rareza mínima válida" % tipo)
		afirmar(int(s["precio"]) > 0 and int(s["cartas"]) > 0, "%s: precio y cartas" % tipo)


func test_probabilidades_de_rareza() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 99
	var conteo := {"comun": 0, "rara": 0, "epica": 0, "legendaria": 0}
	var n := 20000
	for i in n:
		conteo[Sobres.rareza_al_azar(rng, Reglas.SOBRES["leyendas"]["probabilidad"])] += 1
	for r in conteo:
		var esperado: float = Reglas.SOBRES["leyendas"]["probabilidad"][r] / 100.0
		var obtenido: float = conteo[r] / float(n)
		afirmar(absf(obtenido - esperado) < 0.015, "%s: %.3f vs %.3f" % [r, obtenido, esperado])


func test_repetidas_se_cambian_por_lucas() -> void:
	var cat := Catalogo.desde_archivos()
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var todo := {}
	for id in cat.orden:
		todo[id] = true
	for r in Sobres.abrir(cat, todo, rng):
		afirmar(not r["nueva"], "con todo desbloqueado no hay nuevas")
		igual(r["lucas"], Reglas.LUCAS_POR_REPETIDA[r["carta"].rareza], "lucas por repetida")


func test_progreso_nuevo_tiene_mazo_valido() -> void:
	var cat := Catalogo.desde_archivos()
	var p := Progreso.nuevo(cat)
	afirmar(p.mazo_valido(), "mazo de %d cartas" % p.mazo.size())
	igual(p.lucas, Reglas.LUCAS_INICIALES, "lucas iniciales")
	for id in p.mazo:
		afirmar(p.coleccion.has(id), "el mazo usa cartas propias")


func test_abrir_sobre_cobra_y_agrega_a_la_coleccion() -> void:
	var cat := Catalogo.desde_archivos()
	var p := Progreso.nuevo(cat)
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	var antes := p.coleccion.size()
	var cartas := p.abrir_sobre(cat, rng)
	igual(cartas.size(), Reglas.SOBRES["leyendas"]["cartas"], "abrió el sobre")
	var devuelto := 0
	for r in cartas:
		devuelto += r["lucas"]
	igual(p.lucas, Reglas.LUCAS_INICIALES - Reglas.SOBRES["leyendas"]["precio"] + devuelto, "cobró el sobre")
	afirmar(p.coleccion.size() > antes, "la colección creció")
	p.lucas = 10
	igual(p.abrir_sobre(cat, rng), [], "sin lucas no abre")
	p.lucas = 200
	igual(p.abrir_sobre(cat, rng, "dorado"), [], "el dorado cuesta más")
	igual(p.lucas, 200, "no cobra si no alcanza")


func test_guardar_cargar_y_reparar() -> void:
	var cat := Catalogo.desde_archivos()
	var p := Progreso.nuevo(cat)
	p.lucas = 777
	p.victorias = 3
	p.coleccion["carta_que_ya_no_existe"] = true
	p.mazo[0] = "carta_que_ya_no_existe"
	p.guardar(RUTA_PRUEBA)
	var q := Progreso.cargar(cat, RUTA_PRUEBA)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(RUTA_PRUEBA))
	igual(q.lucas, 777, "lucas guardadas")
	igual(q.victorias, 3, "estadísticas guardadas")
	afirmar(not q.coleccion.has("carta_que_ya_no_existe"), "quita cartas borradas del catálogo")
	afirmar(q.mazo_valido(), "completa el mazo")


func test_premios() -> void:
	var cat := Catalogo.desde_archivos()
	var p := Progreso.nuevo(cat)
	igual(p.registrar_resultado(Partida.HUMANO), Reglas.PREMIO["victoria"], "premio por ganar")
	igual(p.registrar_resultado(Partida.RIVAL), Reglas.PREMIO["derrota"], "premio por perder")
	igual(p.registrar_resultado(-1), Reglas.PREMIO["empate"], "premio por empatar")
	igual([p.partidas, p.victorias, p.derrotas, p.empates], [3, 1, 1, 1], "estadísticas")
