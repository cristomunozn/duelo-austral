class_name Sobres
extends RefCounted
## Apertura de sobres: rareza al azar según las probabilidades de cada tipo de
## sobre (Reglas.SOBRES) y la última carta con una rareza mínima garantizada.
## Las repetidas se cambian por lucas.


## Devuelve una lista de {"carta": CartaDef, "nueva": bool, "lucas": int}.
static func abrir(cat: Catalogo, coleccion: Dictionary, rng: RandomNumberGenerator, tipo := Reglas.SOBRE_BASICO) -> Array:
	var sobre: Dictionary = Reglas.SOBRES[tipo]
	var cantidad: int = sobre["cartas"]
	var resultado: Array = []
	var vistas := {}
	for i in cantidad:
		var minimo: String = sobre["minimo_ultima"] if i == cantidad - 1 else "comun"
		var rareza := rareza_al_azar(rng, sobre["probabilidad"], minimo)
		var def := _elegir(cat, rareza, coleccion, vistas, rng)
		var nueva := not coleccion.has(def.id) and not vistas.has(def.id)
		vistas[def.id] = true
		resultado.append({
			"carta": def,
			"nueva": nueva,
			"lucas": 0 if nueva else int(Reglas.LUCAS_POR_REPETIDA[def.rareza]),
		})
	return resultado


## Rareza al azar según «probabilidad», sin bajar de «minimo».
static func rareza_al_azar(rng: RandomNumberGenerator, probabilidad: Dictionary, minimo := "comun") -> String:
	var opciones: Array = Reglas.RAREZAS.slice(Reglas.RAREZAS.find(minimo))
	var total := 0
	for r in opciones:
		total += probabilidad[r]
	var tiro := rng.randi_range(1, total)
	for r in opciones:
		tiro -= probabilidad[r]
		if tiro <= 0:
			return r
	return opciones[-1]


## Elige una carta de la rareza pedida. Si sale una repetida, se intenta una
## vez más para que la colección avance un poco más rápido.
static func _elegir(cat: Catalogo, rareza: String, coleccion: Dictionary, vistas: Dictionary, rng: RandomNumberGenerator) -> CartaDef:
	var opciones := cat.por_rareza(rareza)
	if opciones.is_empty():
		opciones = cat.todas()
	var def: CartaDef = opciones[rng.randi_range(0, opciones.size() - 1)]
	if coleccion.has(def.id) or vistas.has(def.id):
		def = opciones[rng.randi_range(0, opciones.size() - 1)]
	return def
