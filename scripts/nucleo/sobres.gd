class_name Sobres
extends RefCounted
## Apertura de sobres: rareza al azar según Reglas.PROBABILIDAD_SOBRE y la
## última carta garantizada Rara o mejor. Las repetidas se cambian por lucas.


## Devuelve una lista de {"carta": CartaDef, "nueva": bool, "lucas": int}.
static func abrir(cat: Catalogo, coleccion: Dictionary, rng: RandomNumberGenerator) -> Array:
	var resultado: Array = []
	var vistas := {}
	for i in Reglas.CARTAS_POR_SOBRE:
		var garantizada := i == Reglas.CARTAS_POR_SOBRE - 1
		var rareza := rareza_al_azar(rng, garantizada)
		var def := _elegir(cat, rareza, coleccion, vistas, rng)
		var nueva := not coleccion.has(def.id) and not vistas.has(def.id)
		vistas[def.id] = true
		resultado.append({
			"carta": def,
			"nueva": nueva,
			"lucas": 0 if nueva else int(Reglas.LUCAS_POR_REPETIDA[def.rareza]),
		})
	return resultado


static func rareza_al_azar(rng: RandomNumberGenerator, minimo_rara := false) -> String:
	var opciones: Array = Reglas.RAREZAS.duplicate()
	if minimo_rara:
		opciones.erase("comun")
	var total := 0
	for r in opciones:
		total += Reglas.PROBABILIDAD_SOBRE[r]
	var tiro := rng.randi_range(1, total)
	for r in opciones:
		tiro -= Reglas.PROBABILIDAD_SOBRE[r]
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
