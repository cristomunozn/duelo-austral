class_name Progreso
extends RefCounted
## Progreso del jugador: lucas, cartas obtenidas, mazo y estadísticas.
## Se guarda en user://progreso.json (en la web queda en el navegador).

const RUTA := "user://progreso.json"
const VERSION := 1

var lucas := 0
var coleccion := {}               # id -> true
var mazo: Array[String] = []
var partidas := 0
var victorias := 0
var derrotas := 0
var empates := 0
var sobres_abiertos := 0


## Progreso de un jugador nuevo: todas las comunes, mazo inicial y lucas para sobres.
static func nuevo(cat: Catalogo) -> Progreso:
	var p := Progreso.new()
	p.lucas = Reglas.LUCAS_INICIALES
	for def in cat.por_rareza("comun"):
		p.coleccion[def.id] = true
	p.reparar(cat)
	return p


static func cargar(cat: Catalogo, ruta := RUTA) -> Progreso:
	if not FileAccess.file_exists(ruta):
		return nuevo(cat)
	var datos: Variant = JSON.parse_string(FileAccess.get_file_as_string(ruta))
	if not datos is Dictionary:
		push_warning("Progreso dañado, se empieza de nuevo.")
		return nuevo(cat)
	var p := Progreso.new()
	p.lucas = int(datos.get("lucas", Reglas.LUCAS_INICIALES))
	for id in datos.get("coleccion", []):
		p.coleccion[str(id)] = true
	for id in datos.get("mazo", []):
		p.mazo.append(str(id))
	var est: Dictionary = datos.get("estadisticas", {})
	p.partidas = int(est.get("partidas", 0))
	p.victorias = int(est.get("victorias", 0))
	p.derrotas = int(est.get("derrotas", 0))
	p.empates = int(est.get("empates", 0))
	p.sobres_abiertos = int(est.get("sobres_abiertos", 0))
	p.reparar(cat)
	return p


func guardar(ruta := RUTA) -> void:
	var f := FileAccess.open(ruta, FileAccess.WRITE)
	if f == null:
		push_error("No se pudo guardar el progreso: %s" % error_string(FileAccess.get_open_error()))
		return
	f.store_string(JSON.stringify(a_diccionario(), "\t"))


func a_diccionario() -> Dictionary:
	return {
		"version": VERSION,
		"lucas": lucas,
		"coleccion": coleccion.keys(),
		"mazo": mazo,
		"estadisticas": {
			"partidas": partidas, "victorias": victorias, "derrotas": derrotas,
			"empates": empates, "sobres_abiertos": sobres_abiertos,
		},
	}


## Ajusta el progreso si cambió el catálogo (cartas borradas o renombradas):
## quita ids que ya no existen y completa el mazo si quedó incompleto.
func reparar(cat: Catalogo) -> void:
	for id in coleccion.keys():
		if not cat.cartas.has(id):
			coleccion.erase(id)
	if coleccion.size() < Reglas.TAMANO_MAZO:
		for def in cat.por_rareza("comun"):
			coleccion[def.id] = true
	var limpio: Array[String] = []
	for id in mazo:
		if coleccion.has(id) and id not in limpio:
			limpio.append(id)
	mazo = limpio
	if mazo.size() > Reglas.TAMANO_MAZO:
		mazo = mazo.slice(0, Reglas.TAMANO_MAZO)
	if mazo.size() < Reglas.TAMANO_MAZO:
		var disponibles := cartas_propias(cat).filter(func(d: CartaDef) -> bool: return d.id not in mazo)
		disponibles.sort_custom(func(a: CartaDef, b: CartaDef) -> bool: return a.costo < b.costo)
		for def in disponibles:
			if mazo.size() >= Reglas.TAMANO_MAZO:
				break
			mazo.append(def.id)


func cartas_propias(cat: Catalogo) -> Array[CartaDef]:
	var lista: Array[CartaDef] = []
	for def in cat.todas():
		if coleccion.has(def.id):
			lista.append(def)
	return lista


func mazo_valido() -> bool:
	return mazo.size() == Reglas.TAMANO_MAZO


## Registra el resultado (ganador: 0 jugador, 1 rival, -1 empate) y devuelve las lucas ganadas.
func registrar_resultado(ganador: int) -> int:
	partidas += 1
	var premio := 0
	match ganador:
		Partida.HUMANO:
			victorias += 1
			premio = Reglas.PREMIO["victoria"]
		Partida.RIVAL:
			derrotas += 1
			premio = Reglas.PREMIO["derrota"]
		_:
			empates += 1
			premio = Reglas.PREMIO["empate"]
	lucas += premio
	return premio


## Abre un sobre si alcanzan las lucas. Devuelve [] si no alcanza.
func abrir_sobre(cat: Catalogo, rng: RandomNumberGenerator, tipo := Reglas.SOBRE_BASICO) -> Array:
	var precio: int = Reglas.SOBRES[tipo]["precio"]
	if lucas < precio:
		return []
	lucas -= precio
	sobres_abiertos += 1
	var cartas := Sobres.abrir(cat, coleccion, rng, tipo)
	for r in cartas:
		var def: CartaDef = r["carta"]
		coleccion[def.id] = true
		lucas += int(r["lucas"])
	return cartas


func desbloquear_todo(cat: Catalogo) -> void:
	for id in cat.orden:
		coleccion[id] = true
