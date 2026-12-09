extends Node
## Nivel 2: comprueba que cada obstáculo lo supera el personaje correcto.
## Uso: godot --headless res://tools/prueba_obstaculos2.tscn

var _fallos := 0
var nivel
var j: Jugador


func _ok(cond: bool, texto: String) -> void:
	print(("OK    " if cond else "FALLO ") + texto)
	if not cond:
		_fallos += 1


func _frames(n: int) -> void:
	for i in n:
		await get_tree().physics_frame


func _pos(x: float, fila_suelo: int) -> Vector2:
	return Vector2(x * 16 + 8, fila_suelo * 16 - 10)


func _como(id: String) -> void:
	_soltar_todo()
	while j._muerto:
		await _frames(10)
	Juego.elegir_personaje(Juego.indice_de(id))
	await _frames(2)
	j.vida = j.vida_maxima
	j._invulnerable = 0.0
	j._enfriamiento_super = 0.0
	j._bloqueo_control = 0.0
	j.velocity = Vector2.ZERO


func _soltar_todo() -> void:
	for a in ["izquierda", "derecha", "saltar", "super", "abajo", "atacar"]:
		Input.action_release(a)


func _ready() -> void:
	Juego.nivel_actual = 1
	Juego.desbloqueados = ["clau", "mariel", "benjis", "nati"]
	add_child(load("res://scenes/main.tscn").instantiate())
	await get_tree().create_timer(0.3).timeout
	nivel = get_tree().get_first_node_in_group("nivel")
	j = nivel.jugador
	j.vida_maxima = 9

	# 1) Lava: Topo se quema y vuelve al punto de control
	await _como("topo")
	nivel.punto_control = _pos(6, 42)
	j.global_position = _pos(14, 42)
	var vida := j.vida
	await _frames(4)
	_ok(j.global_position.x < 8 * 16, "la lava devuelve al punto de control")
	_ok(j.vida == vida - 1, "la lava quita 1 de vida")

	# 2) Tortugo rueda sobre la lava
	await _como("tortugo")
	j.global_position = _pos(9.5, 42)
	j.mirando = 1
	await _frames(10)
	Input.action_press("super")
	await _frames(2)
	Input.action_release("super")
	await _frames(70)
	_ok(j.global_position.x > 21 * 16 and j.vida == j.vida_maxima,
		"Tortugo cruza la lava rodando (x=%.1f)" % (j.global_position.x / 16))

	# 3) Nati en tractor también es inmune a la lava
	await _como("nati")
	j.global_position = _pos(9.5, 42)
	j.mirando = 1
	await _frames(10)
	Input.action_press("super")
	await _frames(2)
	Input.action_release("super")
	await _frames(70)
	_ok(j.global_position.x > 21 * 16 and j.vida == j.vida_maxima,
		"Nati cruza la lava en tractor (x=%.1f)" % (j.global_position.x / 16))

	# 4) La pared altísima: Conejito con doble salto no llega, Chivo trepa
	nivel.punto_control = _pos(7, 58)
	await _como("conejito")
	j.global_position = _pos(28.5, 58)
	await _frames(10)
	Input.action_press("derecha")
	Input.action_press("saltar")
	await _frames(14)
	Input.action_release("saltar")
	await _frames(2)
	Input.action_press("saltar")
	await _frames(60)
	_soltar_todo()
	await _frames(30)
	_ok(j.global_position.y > 50 * 16, "Conejito no alcanza la cima de la pared")
	await _como("chivo")
	j.global_position = _pos(28.5, 58)
	await _frames(10)
	Input.action_press("derecha")
	Input.action_press("saltar")
	await _frames(180)
	_soltar_todo()
	await _frames(30)
	_ok(j.is_on_floor() and j.global_position.y < 48 * 16 and j.global_position.x > 30 * 16,
		"Chivo trepa la pared (x=%.1f y=%.1f)" % [j.global_position.x / 16, j.global_position.y / 16])

	# 5) Mar de lava: Pavito planea desde la plataforma alta, Conejito no llega
	nivel.punto_control = _pos(33, 33)
	await _como("conejito")
	j.global_position = _pos(27, 23)
	await _frames(10)
	Input.action_press("izquierda")
	Input.action_press("saltar")
	await _frames(14)
	Input.action_release("saltar")
	await _frames(4)
	Input.action_press("saltar")
	vida = j.vida
	await _frames(70)
	_soltar_todo()
	_ok(j.vida < vida and j.global_position.x > 25 * 16, "Conejito no cruza el mar de lava")
	await _como("pavito")
	j.global_position = _pos(27, 23)
	await _frames(10)
	Input.action_press("izquierda")
	Input.action_press("saltar")
	await _frames(300)
	_soltar_todo()
	await _frames(10)
	_ok(j.global_position.x < 9 * 16 and j.global_position.y > 31 * 16 and j.vida == j.vida_maxima,
		"Pavito planea sobre el mar de lava (x=%.1f)" % (j.global_position.x / 16))

	# 6) Pasadizo bajito: Topo choca, Benjis pasa agachado
	nivel.punto_control = _pos(12, 70)
	await _como("topo")
	j.global_position = _pos(9, 70)
	await _frames(5)
	Input.action_press("izquierda")
	await _frames(60)
	_soltar_todo()
	_ok(j.global_position.x > 7 * 16, "Topo no cabe en el pasadizo bajito")
	await _como("benjis")
	j.global_position = _pos(9, 70)
	await _frames(5)
	Input.action_press("abajo")
	await _frames(3)
	Input.action_press("izquierda")
	await _frames(70)
	_soltar_todo()
	await _frames(10)
	_ok(j.global_position.x < 5 * 16, "Benjis pasa agachado (x=%.1f)" % (j.global_position.x / 16))
	_ok(Juego.estrellas >= 3, "las estrellas secretas del pasadizo se recogen")

	# 7) Chorro de fuego encendido quema
	await _como("topo")
	j.global_position = _pos(28, 70)
	await _frames(3)
	var fuego: Peligro = null
	for p in nivel.get_children():
		if p is Peligro and p.tipo == "fuego":
			fuego = p
			break
	fuego._reloj = 0.0
	j.global_position = fuego.global_position + Vector2(0, 1)
	vida = j.vida
	await _frames(3)
	_ok(j.vida < vida, "el fuego encendido quema")

	print("RESULTADO: %d fallos" % _fallos)
	get_tree().quit()
