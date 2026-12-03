extends Node
## Comprueba que cada obstáculo solo lo supera el personaje correcto.
## Uso: godot --headless res://tools/prueba_obstaculos.tscn

var _fallos := 0


func _ok(cond: bool, texto: String) -> void:
	print(("OK    " if cond else "FALLO ") + texto)
	if not cond:
		_fallos += 1


func _ready() -> void:
	Juego.indice_actual = Juego.indice_de("topo")
	add_child(load("res://scenes/main.tscn").instantiate())
	await get_tree().create_timer(0.3).timeout
	var nivel = get_tree().get_first_node_in_group("nivel")
	var j: Jugador = nivel.jugador
	nivel.punto_control = Vector2(105 * 16 + 8, 11 * 16 + 8)

	# 1) Pinchos: Topo caminando sobre ellos vuelve al punto de control y pierde vida
	j.global_position = Vector2(114 * 16 + 8, 11 * 16 + 8)
	var vida_antes := j.vida
	await _frames(3)
	_ok(j.global_position.x < 106 * 16, "pinchos devuelven al punto de control")
	_ok(j.vida == vida_antes - 1, "pinchos quitan 1 de vida")

	# 2) Tortugo rodando atraviesa los pinchos sin daño
	Juego.elegir_personaje(Juego.indice_de("tortugo"))
	j._invulnerable = 0.0
	j.global_position = Vector2(108 * 16 + 8, 11 * 16 + 8)
	await _frames(5)
	vida_antes = j.vida
	Input.action_press("super")
	await _frames(2)
	Input.action_release("super")
	await _frames(55)
	_ok(j.global_position.x > 120 * 16, "Tortugo rueda y cruza los pinchos (x=%.1f)" % (j.global_position.x / 16))
	_ok(j.vida == vida_antes, "Tortugo no recibe daño")

	# 3) Supervisor: visible -> atrapado; camuflado -> pasa
	nivel.punto_control = Vector2(126 * 16 + 8, 11 * 16 + 8)
	Juego.elegir_personaje(Juego.indice_de("chivo"))
	j.global_position = Vector2(136 * 16 + 8, 11 * 16 + 8)
	await _frames(3)
	_ok(j.global_position.x < 127 * 16, "el Supervisor atrapa a Chivo")
	Juego.elegir_personaje(Juego.indice_de("cris"))
	Input.action_press("super")
	await _frames(2)
	Input.action_release("super")
	j.global_position = Vector2(136 * 16 + 8, 11 * 16 + 8)
	await _frames(10)
	_ok(j.global_position.x > 135 * 16, "Cris camuflado no es visto")

	# 4) Sello maldito: Topo no lo rompe al tocarlo, Conejito en Despertar sí
	Juego.elegir_personaje(Juego.indice_de("topo"))
	j.global_position = Vector2(79 * 16 + 8, 11 * 16 + 8)
	Input.action_press("derecha")
	await _frames(40)
	_ok(nivel._es(Vector2i(80, 11), nivel.SELLO), "el sello resiste a Topo")
	Juego.elegir_personaje(Juego.indice_de("conejito"))
	Input.action_press("super")
	await _frames(2)
	Input.action_release("super")
	await _frames(60)
	Input.action_release("derecha")
	_ok(not nivel._es(Vector2i(80, 11), nivel.SELLO), "Conejito rompe el sello")
	_ok(j.global_position.x > 82 * 16, "Conejito cruza el sello (x=%.1f)" % (j.global_position.x / 16))

	# 5) Muro de Chivo: Topo no puede subir, Chivo sí trepa
	Juego.elegir_personaje(Juego.indice_de("topo"))
	j.global_position = Vector2(56 * 16 + 8, 11 * 16 + 8)
	Input.action_press("derecha")
	Input.action_press("saltar")
	await _frames(90)
	_ok(j.global_position.y > 8 * 16, "Topo no sube el muro alto")
	Input.action_release("saltar")
	Juego.elegir_personaje(Juego.indice_de("chivo"))
	await _frames(20)
	Input.action_press("saltar")
	await _frames(120)
	Input.action_release("saltar")
	Input.action_release("derecha")
	_ok(j.global_position.y < 6 * 16, "Chivo trepa a lo alto del muro (y=%.1f)" % (j.global_position.y / 16))

	print("FALLOS: ", _fallos)
	get_tree().quit()


func _frames(n: int) -> void:
	for i in n:
		await get_tree().physics_frame
