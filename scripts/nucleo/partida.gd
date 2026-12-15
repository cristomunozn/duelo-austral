class_name Partida
extends RefCounted
## Estado y reglas de una partida. No usa nodos ni la interfaz, así se puede
## probar y simular: la IA la copia con duplicar() para evaluar jugadas.
##
## Ciclo de un turno:
##   iniciar_turno()  -> se revela el lugar del turno, energía = turno, robar 1
##   jugar() / deshacer()  -> cada jugador deja cartas boca abajo (pendientes)
##   comenzar_resolucion(), revelar_siguiente()... -> se revelan en orden:
##       primero todas las del jugador que va ganando, luego las del otro
##   cerrar_turno()  -> efectos de fin de turno y paso al turno siguiente

const HUMANO := 0
const RIVAL := 1


class CartaEnJuego:
	var uid := 0
	var def: CartaDef
	var dueno := 0
	var zona := 0
	var turno := 0
	var revelada := false
	## Cambios permanentes de poder (habilidades y lugares).
	var bono := 0

	func copiar() -> CartaEnJuego:
		var c := CartaEnJuego.new()
		c.uid = uid
		c.def = def
		c.dueno = dueno
		c.zona = zona
		c.turno = turno
		c.revelada = revelada
		c.bono = bono
		return c


class Zona:
	var lugar: LugarDef
	var revelada := false
	var cartas := [[], []]


var catalogo: Catalogo
var rng := RandomNumberGenerator.new()
var turno := 0
var mazos := [[], []]          # ids de carta, el último es el de arriba
var manos := [[], []]          # CartaDef
var energia := [0, 0]
var energia_extra := [0, 0]    # se suma al próximo turno
var zonas: Array[Zona] = []
var pendientes := [[], []]     # CartaEnJuego jugadas este turno, en orden
var primero := 0               # quién revela primero este turno
var terminada := false
var _uid := 0
var _cola: Array = []


static func nueva(cat: Catalogo, mazo_humano: Array, mazo_rival: Array, ids_lugares: Array, semilla := 0) -> Partida:
	var p := Partida.new()
	p.catalogo = cat
	if semilla != 0:
		p.rng.seed = semilla
	else:
		p.rng.randomize()
	for j in 2:
		var mazo: Array = (mazo_humano if j == HUMANO else mazo_rival).duplicate()
		p._barajar(mazo)
		p.mazos[j] = mazo
	for id in ids_lugares:
		var z := Zona.new()
		z.lugar = cat.lugares[id]
		p.zonas.append(z)
	for j in 2:
		for i in Reglas.MANO_INICIAL:
			p.robar(j)
	p.iniciar_turno()
	return p


static func lugares_al_azar(cat: Catalogo, rng: RandomNumberGenerator) -> Array:
	var ids: Array = cat.lugares.keys()
	for i in range(ids.size() - 1, 0, -1):
		var k := rng.randi_range(0, i)
		var t: Variant = ids[i]
		ids[i] = ids[k]
		ids[k] = t
	return ids.slice(0, Reglas.ZONAS)


# --- Turnos ---------------------------------------------------------------------

func iniciar_turno() -> void:
	turno += 1
	if turno <= zonas.size():
		_revelar_zona(turno - 1)
	for j in 2:
		energia[j] = turno + energia_extra[j]
		energia_extra[j] = 0
		robar(j)
	primero = _quien_revela_primero()


func robar(j: int) -> CartaDef:
	if mazos[j].is_empty() or manos[j].size() >= Reglas.MANO_MAXIMA:
		return null
	var id: String = mazos[j].pop_back()
	var def := catalogo.carta(id)
	manos[j].append(def)
	return def


func capacidad(zi: int) -> int:
	var z := zonas[zi]
	if z.revelada and z.lugar.efecto == "capacidad":
		return z.lugar.valor
	return Reglas.CAPACIDAD_ZONA


## Devuelve "" si la jugada es válida, o el motivo por el que no lo es.
func puede_jugar(j: int, idx: int, zi: int) -> String:
	if terminada:
		return "La partida terminó."
	if idx < 0 or idx >= manos[j].size():
		return "Esa carta no está en tu mano."
	if zi < 0 or zi >= zonas.size():
		return "Zona inválida."
	var def: CartaDef = manos[j][idx]
	if def.costo > energia[j]:
		return "No te alcanza la energía (cuesta %d, tienes %d)." % [def.costo, energia[j]]
	var z := zonas[zi]
	if z.cartas[j].size() >= capacidad(zi):
		return "%s está llena." % _nombre_zona(zi)
	if z.revelada and z.lugar.efecto == "cierra_tras_turno" and turno > z.lugar.valor:
		return "%s ya está cerrada." % z.lugar.nombre
	return ""


func jugar(j: int, idx: int, zi: int) -> CartaEnJuego:
	if puede_jugar(j, idx, zi) != "":
		return null
	var def: CartaDef = manos[j].pop_at(idx)
	energia[j] -= def.costo
	_uid += 1
	var c := CartaEnJuego.new()
	c.uid = _uid
	c.def = def
	c.dueno = j
	c.zona = zi
	c.turno = turno
	zonas[zi].cartas[j].append(c)
	pendientes[j].append(c)
	return c


## Devuelve a la mano una carta jugada este turno que aún no se revela.
func deshacer(j: int, c: CartaEnJuego) -> bool:
	if c == null or not pendientes[j].has(c):
		return false
	pendientes[j].erase(c)
	zonas[c.zona].cartas[j].erase(c)
	manos[j].append(c.def)
	energia[j] += c.def.costo
	return true


func comenzar_resolucion() -> void:
	_cola = []
	for j in [primero, 1 - primero]:
		_cola.append_array(pendientes[j])
	pendientes = [[], []]


func hay_por_revelar() -> bool:
	return not _cola.is_empty()


func revelar_siguiente() -> CartaEnJuego:
	var c: CartaEnJuego = _cola.pop_front()
	_revelar(c)
	return c


func cerrar_turno() -> void:
	_fin_de_turno()
	if turno >= Reglas.TURNOS:
		terminada = true
	else:
		iniciar_turno()


## Resuelve el turno completo de una vez (tests y simulaciones).
func terminar_turno() -> void:
	comenzar_resolucion()
	while hay_por_revelar():
		revelar_siguiente()
	cerrar_turno()


# --- Poder y resultado -------------------------------------------------------------

func poder_carta(c: CartaEnJuego) -> int:
	var p := c.def.poder + c.bono
	if not c.revelada:
		return p
	var d := c.dueno
	var z := zonas[c.zona]
	for o in reveladas(c.zona, d):
		if o != c and o.def.habilidad == "aura_aliados_aqui":
			p += o.def.valor
	for o in reveladas(c.zona, 1 - d):
		if o.def.habilidad == "aura_rivales_aqui":
			p -= o.def.valor
	for o in reveladas_de(d):
		if o == c:
			continue
		if o.def.habilidad == "aura_todos_aliados":
			p += o.def.valor
		elif o.def.habilidad == "aura_categoria" and o.def.categoria == c.def.categoria:
			p += o.def.valor
	if c.def.habilidad == "fuerte_si_lleno" and reveladas(c.zona, d).size() >= capacidad(c.zona):
		p += c.def.valor
	if z.revelada:
		var l := z.lugar
		match l.efecto:
			"bono_categoria":
				if c.def.categoria == l.categoria:
					p += l.valor
			"bono_costo_alto":
				if c.def.costo >= 5:
					p += l.valor
			"bono_costo_bajo":
				if c.def.costo <= 2:
					p += l.valor
	return p


func poder_zona(zi: int, j: int) -> int:
	var total := 0
	for c in reveladas(zi, j):
		total += poder_carta(c)
	return total


## 0 o 1 si alguien gana la zona, -1 si están empatados.
func ganador_zona(zi: int) -> int:
	var a := poder_zona(zi, 0)
	var b := poder_zona(zi, 1)
	if a == b:
		return -1
	return 0 if a > b else 1


func zonas_ganadas() -> Array:
	var ganadas := [0, 0]
	for zi in zonas.size():
		var g := ganador_zona(zi)
		if g >= 0:
			ganadas[g] += 1
	return ganadas


## Gana quien gane más zonas; si empatan, quien sume más poder en total.
func resultado() -> Dictionary:
	var ganadas := zonas_ganadas()
	var totales := [0, 0]
	for zi in zonas.size():
		for j in 2:
			totales[j] += poder_zona(zi, j)
	var ganador := -1
	if ganadas[0] != ganadas[1]:
		ganador = 0 if ganadas[0] > ganadas[1] else 1
	elif totales[0] != totales[1]:
		ganador = 0 if totales[0] > totales[1] else 1
	return {"ganador": ganador, "zonas_ganadas": ganadas, "poder_total": totales}


func reveladas(zi: int, j: int) -> Array[CartaEnJuego]:
	var lista: Array[CartaEnJuego] = []
	for c in zonas[zi].cartas[j]:
		if c.revelada:
			lista.append(c)
	return lista


func reveladas_de(j: int) -> Array[CartaEnJuego]:
	var lista: Array[CartaEnJuego] = []
	for zi in zonas.size():
		lista.append_array(reveladas(zi, j))
	return lista


func buscar(uid: int) -> CartaEnJuego:
	for z in zonas:
		for j in 2:
			for c in z.cartas[j]:
				if c.uid == uid:
					return c
	return null


## Copia independiente del estado (la IA la usa para probar jugadas).
func duplicar() -> Partida:
	var p := Partida.new()
	p.catalogo = catalogo
	p.rng.seed = rng.seed
	p.rng.state = rng.state
	p.turno = turno
	p.mazos = [mazos[0].duplicate(), mazos[1].duplicate()]
	p.manos = [manos[0].duplicate(), manos[1].duplicate()]
	p.energia = energia.duplicate()
	p.energia_extra = energia_extra.duplicate()
	p.primero = primero
	p.terminada = terminada
	p._uid = _uid
	var mapa := {}
	for z in zonas:
		var nz := Zona.new()
		nz.lugar = z.lugar
		nz.revelada = z.revelada
		for j in 2:
			for c in z.cartas[j]:
				var nc: CartaEnJuego = c.copiar()
				mapa[c.uid] = nc
				nz.cartas[j].append(nc)
		p.zonas.append(nz)
	for j in 2:
		for c in pendientes[j]:
			p.pendientes[j].append(mapa[c.uid])
	for c in _cola:
		p._cola.append(mapa[c.uid])
	return p


# --- Interno ------------------------------------------------------------------------

func _revelar_zona(zi: int) -> void:
	var z := zonas[zi]
	z.revelada = true
	if z.lugar.efecto == "al_revelar_todos_roban":
		for j in 2:
			for i in z.lugar.valor:
				robar(j)


func _quien_revela_primero() -> int:
	var ganadas := zonas_ganadas()
	if ganadas[0] != ganadas[1]:
		return 0 if ganadas[0] > ganadas[1] else 1
	return rng.randi_range(0, 1)


## Revela una carta propia al tiro (la IA lo usa en sus simulaciones).
func revelar_ahora(c: CartaEnJuego) -> void:
	pendientes[c.dueno].erase(c)
	_revelar(c)


func _revelar(c: CartaEnJuego) -> void:
	c.revelada = true
	var z := zonas[c.zona]
	if z.revelada:
		match z.lugar.efecto:
			"al_jugar_modificar":
				c.bono += z.lugar.valor
			"al_jugar_robar":
				robar(c.dueno)
	if c.def.cuando() == "al_revelar":
		var veces := 2 if z.revelada and z.lugar.efecto == "doble_revelar" else 1
		for i in veces:
			_aplicar_al_revelar(c)


func _aplicar_al_revelar(c: CartaEnJuego) -> void:
	var d := c.dueno
	var r := 1 - d
	var v := c.def.valor
	match c.def.habilidad:
		"potenciar_aliados_aqui":
			for o in reveladas(c.zona, d):
				if o != c:
					o.bono += v
		"potenciar_aliados_otras":
			for zi in zonas.size():
				if zi != c.zona:
					for o in reveladas(zi, d):
						o.bono += v
		"potenciar_todos_aliados":
			for o in reveladas_de(d):
				if o != c:
					o.bono += v
		"potenciar_categoria":
			for o in reveladas_de(d):
				if o != c and o.def.categoria == c.def.categoria:
					o.bono += v
		"debilitar_rivales_aqui":
			for o in reveladas(c.zona, r):
				o.bono -= v
		"debilitar_rival_mas_fuerte":
			var objetivo: CartaEnJuego = null
			for o in reveladas(c.zona, r):
				if objetivo == null or poder_carta(o) > poder_carta(objetivo):
					objetivo = o
			if objetivo:
				objetivo.bono -= v
		"robar":
			for i in v:
				robar(d)
		"energia_extra":
			energia_extra[d] += v
		"crecer_si_sola":
			if zonas[c.zona].cartas[d].size() == 1:
				c.bono += v
		"crecer_por_aliado":
			c.bono += v * (reveladas(c.zona, d).size() - 1)
		"crecer_por_rival":
			c.bono += v * reveladas(c.zona, r).size()
		"crecer_si_perdiendo":
			if poder_zona(c.zona, d) < poder_zona(c.zona, r):
				c.bono += v


func _fin_de_turno() -> void:
	for j in 2:
		for c in reveladas_de(j):
			if c.def.habilidad == "crecer_cada_turno":
				c.bono += c.def.valor
	for zi in zonas.size():
		var z := zonas[zi]
		if not z.revelada:
			continue
		match z.lugar.efecto:
			"fin_turno_poder":
				for j in 2:
					for c in reveladas(zi, j):
						c.bono += z.lugar.valor
			"energia_por_zona":
				var g := ganador_zona(zi)
				if g >= 0:
					energia_extra[g] += z.lugar.valor


func _barajar(lista: Array) -> void:
	for i in range(lista.size() - 1, 0, -1):
		var k := rng.randi_range(0, i)
		var t: Variant = lista[i]
		lista[i] = lista[k]
		lista[k] = t


func _nombre_zona(zi: int) -> String:
	var z := zonas[zi]
	return z.lugar.nombre if z.revelada else "Esa zona"
