class_name CartaDef
extends RefCounted
## Definición de una carta, tal como viene de datos/cartas.json.

var id := ""
var nombre := ""
var categoria := ""
var rareza := ""
var costo := 0
var poder := 0
var habilidad := "ninguna"
var valor := 0
var frase := ""
## Ruta de la ilustración. Vacía: se busca arte/cartas/<id>.png (o .jpg/.webp).
var imagen := ""
## Texto propio para la habilidad. Vacío: se genera a partir de la habilidad.
var texto_personalizado := ""


func texto() -> String:
	if texto_personalizado != "":
		return texto_personalizado
	return Reglas.texto_habilidad(habilidad, valor, categoria)


func cuando() -> String:
	return Reglas.HABILIDADES.get(habilidad, {}).get("cuando", "")


func nombre_rareza() -> String:
	return Reglas.NOMBRE_RAREZA.get(rareza, rareza)


func nombre_categoria() -> String:
	return Reglas.NOMBRE_CATEGORIA.get(categoria, categoria)
