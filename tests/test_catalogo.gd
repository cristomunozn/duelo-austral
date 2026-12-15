extends "res://tests/caso.gd"
## Revisa los datos reales del juego: si alguien agrega una carta con un error,
## este test lo indica con el mensaje del catálogo.


func test_los_datos_reales_cargan_sin_errores() -> void:
	var cat := Catalogo.desde_archivos()
	igual(Array(cat.errores), [], "errores en datos/cartas.json o datos/lugares.json")
	afirmar(cat.cartas.size() >= 30, "hay al menos 30 cartas")
	afirmar(cat.lugares.size() >= Reglas.ZONAS, "hay lugares suficientes para una partida")


func test_hay_comunes_para_el_mazo_inicial_y_todas_las_rarezas() -> void:
	var cat := Catalogo.desde_archivos()
	afirmar(cat.por_rareza("comun").size() >= Reglas.TAMANO_MAZO, "comunes suficientes para el mazo inicial")
	for r in Reglas.RAREZAS:
		afirmar(not cat.por_rareza(r).is_empty(), "hay cartas %s" % r)


func test_cada_carta_tiene_texto_si_tiene_habilidad() -> void:
	var cat := Catalogo.desde_archivos()
	for def in cat.todas():
		if def.habilidad != "ninguna":
			afirmar(def.texto() != "" and not def.texto().contains("{"), "texto de %s" % def.id)


func test_avisa_errores_claros_y_omite_la_carta_mala() -> void:
	var cat := Catalogo.desde_datos({"cartas": [
		{"id": "buena", "nombre": "Buena", "categoria": "mito", "rareza": "comun", "costo": 1, "poder": 1},
		{"id": "Mala Carta", "nombre": "", "categoria": "dios", "rareza": "mitica", "costo": 9, "poder": 1, "habilidad": "volar"},
		{"id": "buena", "nombre": "Repetida", "categoria": "mito", "rareza": "comun", "costo": 1, "poder": 1},
		{"id": "texto", "nombre": "Texto", "categoria": "Popular", "rareza": "Rara", "costo": "2", "poder": "3"},
	]}, {"lugares": []})
	igual(cat.orden, ["buena", "texto"] as Array[String], "solo quedan las cartas válidas")
	igual(cat.errores.size(), 2, "dos cartas con errores")
	var error := cat.errores[0]
	for parte in ["id", "nombre", "categoría", "rareza", "costo", "volar"]:
		afirmar(error.contains(parte), "el error menciona «%s»: %s" % [parte, error])
	afirmar(cat.errores[1].contains("repetido"), "detecta ids repetidos")
	igual(cat.carta("texto").costo, 2, "acepta números escritos como texto")
	igual(cat.carta("texto").categoria, "popular", "acepta mayúsculas en la categoría")


func test_texto_de_habilidades() -> void:
	igual(Reglas.texto_habilidad("robar", 1, "mito"), "Al revelar: robas 1 carta.", "singular")
	igual(Reglas.texto_habilidad("robar", 2, "mito"), "Al revelar: robas 2 cartas.", "plural")
	igual(Reglas.texto_lugar("fin_turno_poder", -1, ""), "Al final de cada turno, las cartas aquí pierden 1 de poder.", "valor negativo")
	igual(Reglas.texto_habilidad("aura_categoria", 1, "historico"), "Constante: tus otras cartas de tipo Histórico tienen +1 de poder.", "categoría")


func test_la_plantilla_de_la_guia_es_valida() -> void:
	var guia := FileAccess.get_file_as_string("res://COMO_AGREGAR_CARTAS.md")
	var inicio := guia.find("```json")
	afirmar(inicio >= 0, "la guía tiene un bloque json")
	var bloque := guia.substr(inicio + 7, guia.find("```", inicio + 7) - inicio - 7)
	var cat := Catalogo.desde_datos({"cartas": [JSON.parse_string(bloque)]}, {"lugares": []})
	igual(Array(cat.errores), [], "la plantilla carga sin errores")
	igual(cat.cartas.size(), 1, "la plantilla crea una carta")
