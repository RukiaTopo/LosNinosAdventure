extends Node
## Prueba del mapa: camina a cada lugar, guarda con Teddy, compra en la tienda,
## entra a un nivel por el castillo y revisa que las pociones y mejoras funcionen.
## Uso: godot --headless res://tools/prueba_mundo.tscn [-- carpeta_para_capturas]

var _fallos := 0
var _capturas := ""


func _ok(cond: bool, texto: String) -> void:
	print(("OK     " if cond else "FALLA  ") + texto)
	if not cond:
		_fallos += 1


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0 and DisplayServer.get_name() != "headless":
		_capturas = args[0]
	# La prueba vive aparte: las escenas que cambian son las del juego, no esta.
	var lugar_escena := Node.new()
	get_tree().root.add_child.call_deferred(lugar_escena)
	await get_tree().process_frame
	await get_tree().process_frame
	get_tree().current_scene = lugar_escena
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Juego.RUTA_PARTIDA))
	await _correr()
	print("RESULTADO: %d fallos" % _fallos)
	get_tree().quit()


func _mundo() -> Node:
	return get_tree().get_first_node_in_group("mundo")


func _esperar(cuadros: int) -> void:
	for i in cuadros:
		await get_tree().physics_frame


var _anterior: Node = null


func _esperar_lugar(lugar: String) -> bool:
	for i in 120:
		await get_tree().physics_frame
		var m := _mundo()
		if m and m != _anterior and not m.is_queued_for_deletion() and Juego.lugar == lugar \
				and m.is_node_ready() and m._jugador:
			_anterior = m
			await _esperar(4)
			return true
	return false


func _pulsar(accion: String) -> void:
	Input.action_press(accion)
	await _esperar(2)
	Input.action_release(accion)
	await _esperar(4)


## Camina hasta `destino` (centro del personaje): primero en horizontal y luego en vertical.
func _caminar(destino: Vector2) -> void:
	var inicial := _mundo()
	for eje in ["x", "y"]:
		for i in 600:
			var m := _mundo()
			if m == null or m != inicial or m.is_queued_for_deletion():
				break
			var j: Node2D = m._jugador
			var d: float = destino[eje] - j.global_position[eje]
			for a in ["izquierda", "derecha", "arriba", "abajo"]:
				Input.action_release(a)
			if absf(d) < 1.5:
				break
			if eje == "x":
				Input.action_press("derecha" if d > 0 else "izquierda")
			else:
				Input.action_press("abajo" if d > 0 else "arriba")
			await get_tree().physics_frame
	for a in ["izquierda", "derecha", "arriba", "abajo"]:
		Input.action_release(a)
	await _esperar(3)


func _captura(nombre: String) -> void:
	if _capturas == "":
		return
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [_capturas, nombre])
	await get_tree().physics_frame  # para que la próxima tecla caiga dentro de un cuadro


func _correr() -> void:
	Juego.nueva_partida()
	Juego.ir_a("mapa", "inicio")
	_ok(await _esperar_lugar("mapa"), "aparece el mapa")
	await _captura("01_mapa")

	# ------------------------------------------------ casa de Teddy
	await _caminar(Vector2(61, 110))
	_ok(_mundo().zona_actual().get("destino", "") == "casa", "frente a la casita de Teddy")
	await _pulsar("atacar")
	_ok(await _esperar_lugar("casa"), "J entra a la casa de Teddy")
	await _captura("02_casa")
	await _caminar(Vector2(205, 130))
	await _pulsar("atacar")
	_ok(_mundo()._menu.abierto and _mundo()._abierto_por == "teddy", "hablar con Teddy abre su menú")
	await _captura("03_teddy_menu")
	Juego.desbloqueados.append("clau")
	Juego.sin_guardar = true
	await _pulsar("atacar")  # Guardar partida
	_ok(FileAccess.file_exists(Juego.RUTA_PARTIDA) and not Juego.sin_guardar, "Teddy guarda la partida")
	await _pulsar("super")
	_ok(not _mundo()._menu.abierto, "K cierra el menú")
	await _caminar(Vector2(160, 178))
	_ok(await _esperar_lugar("mapa"), "salir por la alfombra vuelve al mapa")
	print("  pos=", _mundo()._jugador.global_position, " entrada=", Juego.entrada, " lugar=", Juego.lugar)
	_ok(_mundo()._jugador.global_position.distance_to(Vector2(61, 116)) < 4, "apareces frente a la casita")

	# ------------------------------------------------------- tienda
	Juego.monedero = 300
	await _caminar(Vector2(262, 110))
	await _pulsar("atacar")
	_ok(await _esperar_lugar("tienda"), "J entra a la tienda")
	await _caminar(Vector2(126, 108))
	await _pulsar("atacar")
	_ok(_mundo()._abierto_por == "gringo", "Gringo atiende las pociones")
	await _captura("04_gringo")
	await _pulsar("atacar")  # cura
	await _pulsar("abajo")
	await _pulsar("atacar")  # ctrl+z
	_ok(Juego.mochila["cura"] == 1 and Juego.mochila["ctrlz"] == 1, "comprar Poción de Cura y Ctrl+Z")
	_ok(Juego.monedero == 280, "se descuentan 5 + 15 estrellas (quedan %d)" % Juego.monedero)
	await _pulsar("super")
	await _caminar(Vector2(194, 108))
	await _pulsar("atacar")
	_ok(_mundo()._abierto_por == "xelox", "Xelox atiende las mejoras")
	await _pulsar("atacar")  # Corazón I
	await _pulsar("atacar")  # Corazón II
	await _pulsar("atacar")  # ya está al máximo
	_ok(Juego.nivel_mejora("corazon") == 2, "Corazón de Silicio se compra 2 veces y no más")
	for i in 5:
		await _pulsar("abajo")
		await _pulsar("atacar")
	await _captura("05_xelox")
	var todas := true
	for id in ["iman", "zapatillas", "teclado", "ram", "firewall"]:
		todas = todas and Juego.tiene_mejora(id)
	_ok(todas, "se compran todas las mejoras")
	_ok(Juego.monedero == 280 - 25 - 45 - 20 - 25 - 30 - 35 - 40, "precios correctos (quedan %d)" % Juego.monedero)
	_ok(Juego.comprar("cura") == "" and Juego.monedero == 55, "otra poción de cura")
	Juego.monedero = 2
	_ok(Juego.comprar("cura") != "" and Juego.monedero == 2, "sin estrellas suficientes no se compra")
	await _pulsar("super")
	await _caminar(Vector2(160, 178))
	_ok(await _esperar_lugar("mapa"), "salir de la tienda")

	# ----------------------------------------------------- castillo
	await _caminar(Vector2(160, 72))
	await _pulsar("atacar")
	_ok(await _esperar_lugar("castillo"), "J entra al castillo")
	await _captura("06_castillo")
	Juego.niveles_completados = []
	Juego.desbloqueados = []
	await _caminar(Vector2(160, 112))
	await _pulsar("atacar")
	await _esperar(10)
	_ok(Juego.lugar == "castillo" and get_tree().get_first_node_in_group("nivel") == null,
		"la puerta del Nivel 2 está bloqueada")
	await _caminar(Vector2(80, 112))
	await _pulsar("atacar")
	var nivel: Node = null
	for i in 120:
		await get_tree().physics_frame
		nivel = get_tree().get_first_node_in_group("nivel")
		if nivel and nivel.jugador:
			break
	_ok(nivel != null, "la puerta del Nivel 1 abre el nivel")
	await _esperar(10)
	await _captura("07_nivel_con_pociones")

	# ------------------------------------------- mejoras en el nivel
	var j: Jugador = nivel.jugador
	var base: int = int(Juego.personaje_actual()["stats"]["vida"])
	_ok(j.vida_maxima == base + 2, "Corazón de Silicio II: %d corazones (base %d)" % [j.vida_maxima, base])
	_ok(j._escudo and j._burbuja.visible, "Firewall: empiezas con escudo")
	j.recibir_dano(1, j.global_position + Vector2(10, 0))
	_ok(j.vida == j.vida_maxima and not j._escudo, "el escudo bloquea el primer golpe")
	j._invulnerable = 0.0
	j.recibir_dano(1, j.global_position + Vector2(10, 0))
	_ok(j.vida == j.vida_maxima - 1, "el segundo golpe sí duele")
	await _pulsar("usar_pocion")
	_ok(j.vida == j.vida_maxima and Juego.mochila["cura"] == 1, "F toma una Poción de Cura")
	j._invulnerable = 0.0
	j.morir()
	await _esperar(2)
	_ok(not j._muerto and j.vida == j.vida_maxima and Juego.mochila["ctrlz"] == 0, "Ctrl+Z te revive al morir")
	j._invulnerable = 0.0
	j.morir()
	await _esperar(2)
	_ok(j._muerto, "sin Ctrl+Z se muere normal")
	await get_tree().create_timer(1.6).timeout
	_ok(not j._muerto and j._escudo, "al revivir en el farol se recarga el escudo")

	# ------------------------------------- terminar nivel y monedero
	Juego.estrellas = 7
	var antes := Juego.monedero
	nivel._nivel_completado()
	_ok(Juego.monedero == antes + 7 and Juego.sin_guardar, "las estrellas del nivel pasan al monedero")
	await _esperar(5)
	await _captura("08_nivel_completado")
	await _pulsar("aceptar")
	_ok(await _esperar_lugar("castillo"), "Enter vuelve al castillo")
	_ok(_mundo()._jugador.global_position.distance_to(Vector2(80, 124)) < 4, "apareces frente a la puerta del nivel")
	await _captura("09_castillo_vuelta")

	# ----------------------------------------- pausa y cargar partida
	await _caminar(Vector2(160, 178))
	_ok(await _esperar_lugar("mapa"), "salir del castillo")
	await _pulsar("menu")
	_ok(_mundo()._abierto_por == "pausa", "Esc abre la pausa en el mapa")
	await _captura("10_pausa")
	await _pulsar("super")
	Juego.continuar_partida()
	_ok(Juego.monedero == 0 and "clau" in Juego.desbloqueados and Juego.mochila["cura"] == 0,
		"Continuar carga lo que guardó Teddy (no lo que no se guardó)")
