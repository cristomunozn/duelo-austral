class_name Arte
extends RefCounted
## Busca la ilustración de cada carta o lugar. Si no hay imagen, devuelve null
## y la carta se dibuja con un arte provisorio (colores de su categoría e iniciales).

const CARPETA_CARTAS := "res://arte/cartas/"
const CARPETA_LUGARES := "res://arte/lugares/"
const EXTENSIONES := ["png", "jpg", "jpeg", "webp"]

static var _cache := {}


static func de_carta(def: CartaDef) -> Texture2D:
	return _buscar("carta:" + def.id, CARPETA_CARTAS, def.id, def.imagen)


## Logo para el reverso de las cartas (null si no está: se usa el diseño de respaldo).
static func reverso() -> Texture2D:
	return _buscar("reverso", "res://arte/", "reverso", "")


static func de_lugar(def: LugarDef) -> Texture2D:
	return _buscar("lugar:" + def.id, CARPETA_LUGARES, def.id, def.imagen)


static func _buscar(clave: String, carpeta: String, id: String, imagen: String) -> Texture2D:
	if _cache.has(clave):
		return _cache[clave]
	var rutas: Array[String] = []
	if imagen != "":
		rutas.append(imagen if imagen.begins_with("res://") else carpeta + imagen)
	for ext in EXTENSIONES:
		rutas.append("%s%s.%s" % [carpeta, id, ext])
	var tex: Texture2D = null
	for ruta in rutas:
		if ResourceLoader.exists(ruta):
			tex = load(ruta) as Texture2D
			if tex:
				break
	_cache[clave] = tex
	return tex


## Iniciales para el arte provisorio: "El Huaso" -> "H", "Arturo Prat" -> "AP".
static func iniciales(nombre: String) -> String:
	var omitir := ["el", "la", "los", "las", "de", "del"]
	var letras := ""
	for palabra in nombre.split(" ", false):
		if palabra.to_lower() in omitir:
			continue
		letras += palabra.substr(0, 1).to_upper()
		if letras.length() == 2:
			break
	return letras if letras != "" else nombre.substr(0, 1)
