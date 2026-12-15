extends SceneTree
## Simula partidas IA contra IA con mazos al azar y muestra qué tan seguido gana
## cada carta cuando está en el mazo. Sirve para detectar cartas muy fuertes o
## muy débiles después de agregar o cambiar personajes.
##
##   godot --headless --path . -s res://herramientas/balance.gd -- --partidas=600

func _initialize() -> void:
	var n := 400
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--partidas="):
			n = a.get_slice("=", 1).to_int()
	var cat := Catalogo.desde_archivos()
	var rng := RandomNumberGenerator.new()
	rng.seed = 12345
	var jugadas := {}
	var ganadas := {}
	for id in cat.orden:
		jugadas[id] = 0
		ganadas[id] = 0.0
	var inicio := Time.get_ticks_msec()
	for i in n:
		var mazos := [_mazo(cat, rng), _mazo(cat, rng)]
		var p := Partida.nueva(cat, mazos[0], mazos[1], Partida.lugares_al_azar(cat, rng), rng.randi() + 1)
		while not p.terminada:
			IA.jugar_turno(p, 0, rng)
			IA.jugar_turno(p, 1, rng)
			p.terminar_turno()
		var g: int = p.resultado()["ganador"]
		for j in 2:
			var puntos := 0.5 if g == -1 else (1.0 if g == j else 0.0)
			for id in mazos[j]:
				jugadas[id] += 1
				ganadas[id] += puntos
	var filas: Array = []
	for id in cat.orden:
		if jugadas[id] > 0:
			filas.append([id, ganadas[id] / jugadas[id], jugadas[id]])
	filas.sort_custom(func(a: Array, b: Array) -> bool: return a[1] > b[1])
	print("\n%d partidas en %.1f s. Victorias cuando la carta está en el mazo:\n" % [n, (Time.get_ticks_msec() - inicio) / 1000.0])
	for f in filas:
		var def := cat.carta(f[0])
		var barra := "#".repeat(int(f[1] * 40))
		print("%-24s %-10s %5.1f%%  %s" % [def.nombre, def.rareza, f[1] * 100.0, barra])
	quit()


func _mazo(cat: Catalogo, rng: RandomNumberGenerator) -> Array:
	var ids: Array = cat.orden.duplicate()
	for i in range(ids.size() - 1, 0, -1):
		var k := rng.randi_range(0, i)
		var t: Variant = ids[i]
		ids[i] = ids[k]
		ids[k] = t
	return ids.slice(0, Reglas.TAMANO_MAZO)
