extends Node
## Prueba rápida: cada personaje usa su ataque básico y su súper poder.
## Uso: godot --headless res://tools/prueba_poderes.tscn

func _ready() -> void:
	Juego.desbloqueados = ["clau", "mariel", "benjis", "nati", "anita", "caro", "maikol"]
	Juego.nivel_actual = 0
	add_child(load("res://scenes/main.tscn").instantiate())
	await get_tree().create_timer(0.3).timeout
	for i in Juego.personajes.size():
		Juego.elegir_personaje(i)
		var j: Jugador = get_tree().get_first_node_in_group("jugador")
		for accion in ["atacar", "super", "saltar"]:
			Input.action_press(accion)
			await get_tree().physics_frame
			await get_tree().physics_frame
			Input.action_release(accion)
			await get_tree().create_timer(0.4).timeout
		print("OK %-9s vel=%d salto=%d vida=%d/%d  ataque=%s  super=%s" % [j.datos["id"],
			j.velocidad, j.fuerza_salto, j.vida, j.vida_maxima,
			j.datos["ataque_basico"]["nombre"], j.datos["habilidad"]["nombre"]])
	get_tree().quit()
