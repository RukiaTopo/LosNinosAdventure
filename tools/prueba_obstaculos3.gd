extends Node
## Nivel 3: comprueba obstáculos, rejas de la mini arena y los poderes nuevos.
## Uso: godot --headless res://tools/prueba_obstaculos3.tscn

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


func _soltar_todo() -> void:
	for a in ["izquierda", "derecha", "saltar", "super", "abajo", "atacar"]:
		Input.action_release(a)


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


func _pulsar(accion: String, frames := 2) -> void:
	Input.action_press(accion)
	await _frames(frames)
	Input.action_release(accion)


func _peligro(tipo: String, x: int) -> Peligro:
	for p in nivel.get_children():
		if p is Peligro and p.tipo == tipo and int(p.global_position.x / 16) == x:
			return p
	return null


func _ready() -> void:
	Juego.nivel_actual = 2
	Juego.desbloqueados = ["clau", "mariel", "benjis", "nati", "anita", "caro", "maikol"]
	add_child(load("res://scenes/main.tscn").instantiate())
	await get_tree().create_timer(0.3).timeout
	nivel = get_tree().get_first_node_in_group("nivel")
	j = nivel.jugador

	# 1) Pozo con lava: quema y devuelve al punto de control
	await _como("topo")
	nivel.punto_control = _pos(5, 12)
	j.global_position = _pos(14, 12)
	var vida := j.vida
	await _frames(30)
	_ok(j.global_position.x < 7 * 16 and j.vida == vida - 1, "el pozo de lava quema y devuelve al control")

	# 2) La bola de lava salta y quema
	await _como("topo")
	var bola := _peligro("bola", 22)
	j.global_position = _pos(22, 12) + Vector2(0, -40)  # en el aire sobre el pozo
	j.velocity = Vector2.ZERO
	bola._reloj = bola.periodo  # que salte ya
	vida = j.vida
	var golpeado := false
	for i in 40:
		j.global_position = _pos(22, 12) + Vector2(0, -40)
		j.velocity = Vector2.ZERO
		await _frames(1)
		if j.vida < vida:
			golpeado = true
			break
	_ok(golpeado, "la bola de lava salta y quema")

	# 3) La roca volcánica cae y golpea
	await _como("topo")
	nivel.punto_control = _pos(45, 12)
	var roca := _peligro("roca", 51)
	roca._reloj = roca.periodo - 0.05
	vida = j.vida
	golpeado = false
	for i in 90:
		j.global_position = _pos(51, 12)
		await _frames(1)
		if j.vida < vida:
			golpeado = true
			break
	_ok(golpeado, "la roca que cae golpea")
	_ok(roca._sombra != null, "la roca avisa con una sombra")

	# 4) Río de lava: Topo no lo salta, Pavito planea desde el escalón
	nivel.punto_control = _pos(83, 12)
	await _como("topo")
	j.global_position = _pos(87.4, 10)
	await _frames(10)
	Input.action_press("derecha")
	Input.action_press("saltar")
	await _frames(14)
	_soltar_todo()
	await _frames(60)
	_ok(j.global_position.x < 88 * 16, "Topo no cruza el río de lava saltando")
	await _como("pavito")
	j.global_position = _pos(87.4, 10)
	await _frames(10)
	Input.action_press("derecha")
	Input.action_press("saltar")
	await _frames(200)
	_soltar_todo()
	await _frames(20)
	_ok(j.global_position.x > 99 * 16 and j.vida == j.vida_maxima,
		"Pavito planea sobre el río (x=%.1f)" % (j.global_position.x / 16))

	# 5) La salida de la mini arena está cerrada hasta vencer a Anita
	var reja_z: Vector2i = nivel._celda_salida
	_ok(nivel._es(reja_z, nivel.REJA) and nivel._es(reja_z + Vector2i(0, -5), nivel.REJA),
		"la salida de la mini arena empieza cerrada")
	await _como("topo")
	j.global_position = _pos(131, 12)
	await _frames(5)
	Input.action_press("derecha")
	await _frames(60)
	_soltar_todo()
	_ok(j.global_position.x < reja_z.x * 16, "no se puede pasar sin vencer a Anita")
	_ok(nivel._mini_activa, "la pelea con Anita empieza al entrar")
	var anita: Jefe = nivel.jefes_mini[0]
	_ok(anita.vida == anita.vida_maxima and anita.vida_maxima == 14, "Anita tiene 14 de vida")
	for i in 10:
		anita._invulnerable = 0.0
		anita.recibir_dano(3)
	await _frames(5)
	_ok(nivel._mini_ganada and not nivel._es(reja_z, nivel.REJA), "al vencer a Anita se abre la salida")
	_ok("anita" in Juego.desbloqueados, "Anita se une a la pandilla")

	# 6) Acantilado: Topo no lo sube, Conejito no cruza el mar de lava desde arriba
	nivel.punto_control = _pos(137, 12)
	await _como("topo")
	j.global_position = _pos(144.5, 12)
	await _frames(5)
	Input.action_press("derecha")
	Input.action_press("saltar")
	await _frames(60)
	_soltar_todo()
	await _frames(30)
	_ok(j.global_position.y > 10 * 16, "Topo no sube el acantilado")
	await _como("conejito")
	j.global_position = _pos(151.5, 4)
	await _frames(5)
	Input.action_press("derecha")
	Input.action_press("saltar")
	await _frames(14)
	Input.action_release("saltar")
	await _frames(4)
	Input.action_press("saltar")
	vida = j.vida
	await _frames(80)
	_soltar_todo()
	_ok(j.vida < vida, "Conejito no cruza el mar de lava desde el acantilado")

	# 7) Poderes nuevos, en un lugar tranquilo (después de la meta no hay nada)
	nivel.punto_control = _pos(5, 12)
	var e1 := Enemigo.new()
	var e2 := Enemigo.new()
	nivel.add_child(e1)
	nivel.add_child(e2)
	e1.global_position = _pos(10, 12)
	e2.global_position = _pos(13, 12)
	await _como("anita")
	j.global_position = _pos(6, 12)
	j.mirando = 1
	await _frames(5)
	e1.set_physics_process(false)
	e2.set_physics_process(false)
	var v1: int = e1.vida
	var v2: int = e2.vida
	await _pulsar("atacar")
	await _frames(40)
	_ok(e1._derrotado or e1.vida < v1, "la boleta de Anita golpea al primer enemigo")
	_ok(e2._derrotado or e2.vida < v2, "la boleta de Anita atraviesa y golpea al segundo")

	await _como("anita")
	j.global_position = _pos(6, 12)
	await _pulsar("super")
	vida = j.vida
	j.recibir_dano(1, j.global_position + Vector2(10, 0))
	_ok(j.vida == vida and j.super_activo("comeback_kpop"), "bailando k-pop Anita es intocable")
	await _frames(200)
	j.vida = 1
	Juego.estrellas = 4
	Juego.sumar_estrella()
	_ok(j.vida == 2, "Balance Cuadrado: 5 estrellas = +1 corazón")

	await _como("caro")
	j.global_position = _pos(6, 12)
	await _frames(5)
	var saltos := 0
	for i in 3:
		Input.action_press("saltar")
		await _frames(2)
		if j.velocity.y < -150:
			saltos += 1
		Input.action_release("saltar")
		await _frames(10)
	_ok(saltos == 3, "Caro hace triple salto (%d saltos)" % saltos)
	await _frames(90)

	var e3 := Enemigo.new()
	nivel.add_child(e3)
	e3.global_position = _pos(18, 12)
	await _frames(3)
	e3.set_physics_process(false)
	await _como("caro")
	j.global_position = _pos(6, 12)
	j.mirando = 1
	await _frames(5)
	await _pulsar("super")
	await _frames(5)
	_ok(not is_instance_valid(e3) or e3._derrotado, "el Rayo Ñoño alcanza lejos (12 bloques)")

	var e4 := Enemigo.new()
	nivel.add_child(e4)
	e4.global_position = _pos(16, 12)
	await _frames(3)
	e4.set_physics_process(false)
	await _como("maikol")
	j.global_position = _pos(6, 12)
	j.vida = 1
	await _pulsar("super")
	await _frames(60)
	_ok(j.vida == 2, "Pedido Agrandado: Maikol se come una hamburguesa (+1)")
	_ok(not is_instance_valid(e4) or e4._derrotado, "la lluvia de hamburguesas golpea")

	var secreta := Estrella.new()
	secreta.secreta = true
	nivel.add_child(secreta)
	secreta.global_position = _pos(9, 12)
	await _frames(2)
	j.global_position = _pos(7, 12)
	await _frames(5)
	_ok(secreta.visible, "Ojo de Microscopio: Maikol ve las estrellas ocultas")

	print("RESULTADO: %d fallos" % _fallos)
	get_tree().quit()
