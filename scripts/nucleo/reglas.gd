class_name Reglas
extends RefCounted
## Reglas y números del juego en un solo lugar. Para ajustar el ritmo de las
## partidas o la economía de sobres basta con cambiar estos valores.

const TURNOS := 6
const ZONAS := 3
const MANO_INICIAL := 3
const MANO_MAXIMA := 7
const CAPACIDAD_ZONA := 4
const TAMANO_MAZO := 12
const COSTO_MAXIMO := 6

const CATEGORIAS := ["mito", "historico", "popular", "androide"]
const NOMBRE_CATEGORIA := {"mito": "Mito", "historico": "Histórico", "popular": "Popular", "androide": "Androide"}

const RAREZAS := ["comun", "rara", "epica", "legendaria"]
const NOMBRE_RAREZA := {"comun": "Común", "rara": "Rara", "epica": "Épica", "legendaria": "Legendaria"}

# --- Sobres y economía ---------------------------------------------------------
const LUCAS_INICIALES := 300
## Sobres de la tienda, en el orden en que se muestran. "probabilidad": % de
## cada rareza por carta; "minimo_ultima": rareza mínima de la última carta.
const SOBRES := {
	"leyendas": {"nombre": "Sobre de Leyendas", "precio": 100, "cartas": 4, "minimo_ultima": "rara",
		"probabilidad": {"comun": 60, "rara": 28, "epica": 9, "legendaria": 3}},
	"dorado": {"nombre": "Sobre Dorado", "precio": 250, "cartas": 5, "minimo_ultima": "epica",
		"probabilidad": {"comun": 45, "rara": 33, "epica": 16, "legendaria": 6}},
}
const SOBRE_BASICO := "leyendas"
## Lucas que devuelve una carta repetida.
const LUCAS_POR_REPETIDA := {"comun": 5, "rara": 15, "epica": 40, "legendaria": 100}
const PREMIO := {"victoria": 50, "empate": 25, "derrota": 15}

# --- Habilidades de las cartas -------------------------------------------------
## "cuando": momento en que se activa. En el texto, {v} es el valor de la carta
## y {cat} su categoría.
const HABILIDADES := {
	"ninguna": {"cuando": "", "texto": ""},
	"potenciar_aliados_aqui": {"cuando": "al_revelar", "texto": "Al revelar: tus otras cartas aquí ganan +{v} de poder."},
	"potenciar_aliados_otras": {"cuando": "al_revelar", "texto": "Al revelar: tus cartas en las otras zonas ganan +{v} de poder."},
	"potenciar_todos_aliados": {"cuando": "al_revelar", "texto": "Al revelar: todas tus otras cartas en juego ganan +{v} de poder."},
	"potenciar_categoria": {"cuando": "al_revelar", "texto": "Al revelar: tus otras cartas de tipo {cat} en juego ganan +{v} de poder."},
	"debilitar_rivales_aqui": {"cuando": "al_revelar", "texto": "Al revelar: las cartas rivales aquí pierden {v} de poder."},
	"debilitar_rival_mas_fuerte": {"cuando": "al_revelar", "texto": "Al revelar: la carta rival más fuerte aquí pierde {v} de poder."},
	"robar": {"cuando": "al_revelar", "texto": "Al revelar: robas {v} carta(s)."},
	"energia_extra": {"cuando": "al_revelar", "texto": "Al revelar: tienes +{v} de energía el próximo turno."},
	"crecer_si_sola": {"cuando": "al_revelar", "texto": "Al revelar: si es tu única carta aquí, gana +{v} de poder."},
	"crecer_por_aliado": {"cuando": "al_revelar", "texto": "Al revelar: gana +{v} por cada otra carta tuya aquí."},
	"crecer_por_rival": {"cuando": "al_revelar", "texto": "Al revelar: gana +{v} por cada carta rival aquí."},
	"crecer_si_perdiendo": {"cuando": "al_revelar", "texto": "Al revelar: si vas perdiendo en esta zona, gana +{v} de poder."},
	"aura_aliados_aqui": {"cuando": "constante", "texto": "Constante: tus otras cartas aquí tienen +{v} de poder."},
	"aura_rivales_aqui": {"cuando": "constante", "texto": "Constante: las cartas rivales aquí tienen -{v} de poder."},
	"aura_categoria": {"cuando": "constante", "texto": "Constante: tus otras cartas de tipo {cat} tienen +{v} de poder."},
	"aura_todos_aliados": {"cuando": "constante", "texto": "Constante: todas tus otras cartas tienen +{v} de poder."},
	"fuerte_si_lleno": {"cuando": "constante", "texto": "Constante: +{v} de poder si llenas esta zona con cartas tuyas."},
	"crecer_cada_turno": {"cuando": "fin_de_turno", "texto": "Fin de turno: gana +{v} de poder."},
}

# --- Efectos de los lugares (zonas) ---------------------------------------------
const EFECTOS_LUGAR := {
	"ninguno": "Sin efecto especial.",
	"bono_categoria": "Las cartas de tipo {cat} tienen +{v} de poder aquí.",
	"bono_costo_alto": "Las cartas de costo 5 o más tienen +{v} de poder aquí.",
	"bono_costo_bajo": "Las cartas de costo 1 o 2 tienen +{v} de poder aquí.",
	"al_jugar_modificar": "Las cartas que se juegan aquí {ganan_pierden} {abs} de poder.",
	"al_jugar_robar": "Cuando juegas una carta aquí, robas una carta.",
	"capacidad": "Solo caben {v} cartas por jugador.",
	"cierra_tras_turno": "No se pueden jugar cartas aquí después del turno {v}.",
	"doble_revelar": "Las habilidades «Al revelar» de las cartas jugadas aquí se activan dos veces.",
	"fin_turno_poder": "Al final de cada turno, las cartas aquí {ganan_pierden} {abs} de poder.",
	"al_revelar_todos_roban": "Al revelarse, ambos jugadores roban {v} carta(s).",
	"energia_por_zona": "Al final de cada turno, quien gane aquí tiene +{v} de energía el próximo turno.",
}


static func texto_habilidad(habilidad: String, valor: int, categoria: String) -> String:
	if not HABILIDADES.has(habilidad):
		return ""
	return _rellenar(HABILIDADES[habilidad]["texto"], valor, categoria)


static func texto_lugar(efecto: String, valor: int, categoria: String) -> String:
	if not EFECTOS_LUGAR.has(efecto):
		return ""
	return _rellenar(EFECTOS_LUGAR[efecto], valor, categoria)


static func _rellenar(plantilla: String, valor: int, categoria: String) -> String:
	var t := plantilla
	t = t.replace("{v}", str(valor)).replace("{abs}", str(absi(valor)))
	t = t.replace("{ganan_pierden}", "ganan" if valor >= 0 else "pierden")
	t = t.replace("{cat}", NOMBRE_CATEGORIA.get(categoria, categoria))
	if valor == 1:
		t = t.replace("carta(s)", "carta")
	else:
		t = t.replace("carta(s)", "cartas")
	return t
