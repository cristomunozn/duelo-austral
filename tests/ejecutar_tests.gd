extends SceneTree
## Ejecuta todos los tests sin abrir ventana:
##   godot --headless --path . -s res://tests/ejecutar_tests.gd

const ARCHIVOS := [
	"res://tests/test_catalogo.gd",
	"res://tests/test_partida.gd",
	"res://tests/test_sobres_progreso.gd",
	"res://tests/test_ia.gd",
]


func _initialize() -> void:
	var total := 0
	var fallidos := 0
	var inicio := Time.get_ticks_msec()
	for ruta in ARCHIVOS:
		var guion: GDScript = load(ruta)
		if guion == null or not guion.can_instantiate():
			print("✗ No se pudo cargar %s" % ruta)
			fallidos += 1
			continue
		print("\n%s" % ruta.get_file())
		for metodo in guion.get_script_method_list():
			var nombre: String = metodo["name"]
			if not nombre.begins_with("test_"):
				continue
			total += 1
			var caso: RefCounted = guion.new()
			caso.call(nombre)
			if caso.fallos.is_empty():
				print("  ✓ %s" % nombre)
			else:
				fallidos += 1
				print("  ✗ %s" % nombre)
				for f in caso.fallos.slice(0, 5):
					print("      - %s" % f)
	print("\n%d tests, %d fallidos (%.1f s)" % [total, fallidos, (Time.get_ticks_msec() - inicio) / 1000.0])
	quit(1 if fallidos > 0 else 0)
