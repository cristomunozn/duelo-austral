class_name LugarDef
extends RefCounted
## Un lugar de Chile que hace de zona de juego, tal como viene de datos/lugares.json.

var id := ""
var nombre := ""
var efecto := "ninguno"
var valor := 0
## Solo para el efecto "bono_categoria".
var categoria := ""
var imagen := ""


func texto() -> String:
	return Reglas.texto_lugar(efecto, valor, categoria)
