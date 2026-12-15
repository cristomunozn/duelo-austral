class_name Catalogo
extends RefCounted
## Carga y valida las cartas y lugares desde los archivos JSON de datos/.
## Si una carta tiene un error se omite y el mensaje queda en `errores`, para
## que agregar personajes nunca deje el juego sin abrir.

const RUTA_CARTAS := "res://datos/cartas.json"
const RUTA_LUGARES := "res://datos/lugares.json"

var cartas := {}            # id -> CartaDef
var orden: Array[String] = []  # ids en el orden del archivo
var lugares := {}           # id -> LugarDef
var errores := PackedStringArray()

var _id_valido := RegEx.create_from_string("^[a-z0-9_]+$")


static func desde_archivos(ruta_cartas := RUTA_CARTAS, ruta_lugares := RUTA_LUGARES) -> Catalogo:
	var c := Catalogo.new()
	c.cargar(c._leer_json(ruta_cartas), c._leer_json(ruta_lugares))
	return c


static func desde_datos(datos_cartas: Variant, datos_lugares: Variant) -> Catalogo:
	var c := Catalogo.new()
	c.cargar(datos_cartas, datos_lugares)
	return c


func cargar(datos_cartas: Variant, datos_lugares: Variant) -> void:
	for i in _lista(datos_cartas, "cartas").size():
		var d: Variant = _lista(datos_cartas, "cartas")[i]
		var carta := _leer_carta(d, i + 1)
		if carta:
			cartas[carta.id] = carta
			orden.append(carta.id)
	for i in _lista(datos_lugares, "lugares").size():
		var lugar := _leer_lugar(_lista(datos_lugares, "lugares")[i], i + 1)
		if lugar:
			lugares[lugar.id] = lugar


func carta(id: String) -> CartaDef:
	return cartas.get(id)


func todas() -> Array[CartaDef]:
	var lista: Array[CartaDef] = []
	for id in orden:
		lista.append(cartas[id])
	return lista


func por_rareza(rareza: String) -> Array[CartaDef]:
	var lista: Array[CartaDef] = []
	for id in orden:
		if cartas[id].rareza == rareza:
			lista.append(cartas[id])
	return lista


# --- Lectura y validación ------------------------------------------------------

func _leer_json(ruta: String) -> Variant:
	if not FileAccess.file_exists(ruta):
		errores.append("No se encontró el archivo %s." % ruta)
		return {}
	var json := JSON.new()
	if json.parse(FileAccess.get_file_as_string(ruta)) != OK:
		errores.append("%s, línea %d: %s" % [ruta.get_file(), json.get_error_line(), json.get_error_message()])
		return {}
	return json.data


func _lista(datos: Variant, clave: String) -> Array:
	if datos is Dictionary and datos.get(clave) is Array:
		return datos[clave]
	if datos is Array:
		return datos
	return []


func _leer_carta(d: Variant, n: int) -> CartaDef:
	if not d is Dictionary:
		errores.append("Carta n.º %d: no es un bloque { ... } válido." % n)
		return null
	var c := CartaDef.new()
	c.id = str(d.get("id", "")).strip_edges()
	var donde := "Carta n.º %d" % n if c.id == "" else "Carta «%s»" % c.id
	var problemas := PackedStringArray()

	if not _id_valido.search(c.id):
		problemas.append("el id debe usar solo minúsculas, números y _ (ejemplo: \"el_trauco\")")
	elif cartas.has(c.id):
		problemas.append("el id está repetido")
	c.nombre = str(d.get("nombre", "")).strip_edges()
	if c.nombre == "":
		problemas.append("falta el nombre")
	c.categoria = str(d.get("categoria", "")).strip_edges().to_lower()
	if c.categoria not in Reglas.CATEGORIAS:
		problemas.append("la categoría debe ser una de: %s" % ", ".join(Reglas.CATEGORIAS))
	c.rareza = str(d.get("rareza", "")).strip_edges().to_lower()
	if c.rareza not in Reglas.RAREZAS:
		problemas.append("la rareza debe ser una de: %s" % ", ".join(Reglas.RAREZAS))
	c.costo = _entero(d, "costo", -1)
	if c.costo < 1 or c.costo > Reglas.COSTO_MAXIMO:
		problemas.append("el costo debe ser un número entre 1 y %d" % Reglas.COSTO_MAXIMO)
	c.poder = _entero(d, "poder", -999)
	if c.poder < 0 or c.poder > 30:
		problemas.append("el poder debe ser un número entre 0 y 30")
	c.habilidad = str(d.get("habilidad", "ninguna")).strip_edges()
	if c.habilidad == "":
		c.habilidad = "ninguna"
	if not Reglas.HABILIDADES.has(c.habilidad):
		problemas.append("la habilidad «%s» no existe (revisa la lista en COMO_AGREGAR_CARTAS.md)" % c.habilidad)
	c.valor = _entero(d, "valor", 0)
	if c.habilidad != "ninguna" and c.valor <= 0:
		problemas.append("la habilidad necesita un valor mayor que 0")
	c.frase = str(d.get("frase", ""))
	c.imagen = str(d.get("imagen", "")).strip_edges()
	c.texto_personalizado = str(d.get("texto", "")).strip_edges()

	if not problemas.is_empty():
		errores.append("%s: %s." % [donde, "; ".join(problemas)])
		return null
	return c


func _leer_lugar(d: Variant, n: int) -> LugarDef:
	if not d is Dictionary:
		errores.append("Lugar n.º %d: no es un bloque { ... } válido." % n)
		return null
	var l := LugarDef.new()
	l.id = str(d.get("id", "")).strip_edges()
	var donde := "Lugar n.º %d" % n if l.id == "" else "Lugar «%s»" % l.id
	var problemas := PackedStringArray()
	if not _id_valido.search(l.id):
		problemas.append("el id debe usar solo minúsculas, números y _")
	elif lugares.has(l.id):
		problemas.append("el id está repetido")
	l.nombre = str(d.get("nombre", "")).strip_edges()
	if l.nombre == "":
		problemas.append("falta el nombre")
	l.efecto = str(d.get("efecto", "ninguno")).strip_edges()
	if not Reglas.EFECTOS_LUGAR.has(l.efecto):
		problemas.append("el efecto «%s» no existe" % l.efecto)
	l.valor = _entero(d, "valor", 0)
	l.categoria = str(d.get("categoria", "")).strip_edges().to_lower()
	if l.efecto == "bono_categoria" and l.categoria not in Reglas.CATEGORIAS:
		problemas.append("el efecto bono_categoria necesita una categoría válida")
	if l.efecto == "capacidad" and (l.valor < 1 or l.valor > Reglas.CAPACIDAD_ZONA):
		problemas.append("la capacidad debe estar entre 1 y %d" % Reglas.CAPACIDAD_ZONA)
	l.imagen = str(d.get("imagen", "")).strip_edges()
	if not problemas.is_empty():
		errores.append("%s: %s." % [donde, "; ".join(problemas)])
		return null
	return l


func _entero(d: Dictionary, clave: String, por_defecto: int) -> int:
	var v: Variant = d.get(clave, por_defecto)
	if v is int or v is float:
		return int(v)
	if v is String and v.is_valid_int():
		return v.to_int()
	return por_defecto
