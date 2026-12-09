extends Node
## Bot de prueba: juega el nivel 1 solo, usando a cada personaje en su tramo,
## pelea contra las jefas y guarda capturas de pantalla.
## Uso: godot res://tools/bot_prueba.tscn -- <carpeta_capturas>
## (No es parte del juego; sirve para comprobar que todo funciona.)

var _carpeta := "user://capturas"
var _frame := 0
var _soltar := {}   # accion -> frames restantes
var _hechos := {}
var _ultima_x := 0.0
var _atascado := 0


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		_carpeta = args[0]
	DirAccess.make_dir_recursive_absolute(_carpeta)
	Juego.indice_actual = Juego.indice_de("topo")
	Juego.desbloqueados = []
	Juego.nivel_actual = 0
	add_child(load("res://scenes/main.tscn").instantiate())


func _pulsar(accion: String, frames := 3) -> void:
	Input.action_press(accion)
	_soltar[accion] = frames


func _captura(nombre: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [_carpeta, nombre])
	print("captura: ", nombre)


func _una_vez(clave: String) -> bool:
	if _hechos.has(clave):
		return false
	_hechos[clave] = true
	return true


func _elegir(id: String) -> void:
	if Juego.personaje_actual()["id"] != id:
		_pulsar("personaje_%d" % (Juego.indice_de(id) + 1))


func _physics_process(_delta: float) -> void:
	_frame += 1
	for a in _soltar.keys():
		_soltar[a] -= 1
		if _soltar[a] <= 0:
			Input.action_release(a)
			_soltar.erase(a)
	var j: Jugador = get_tree().get_first_node_in_group("jugador")
	var nivel = get_tree().get_first_node_in_group("nivel")
	if j == null or nivel == null:
		return
	var x := j.global_position.x / 16.0
	var id: String = j.datos["id"]
	if _frame == 1:
		j.vida_maxima = 9
		j.vida = 9
	if _frame == 30:
		_captura("01_inicio")
	if _frame % 300 == 0:
		print("frame %d  x=%.1f  y=%.1f  vida=%d  estrellas=%d  personaje=%s" % [
			_frame, x, j.global_position.y / 16.0, j.vida, Juego.estrellas, id])
	if _frame > 60 * 180:
		print("TIEMPO AGOTADO en x=", x)
		_captura("99_atascado")
		get_tree().quit()
		return
	if j._gano:
		Input.action_release("derecha")
		if _una_vez("fin"):
			await get_tree().create_timer(0.6).timeout
			_captura("12_meta")
			print("NIVEL COMPLETADO. Desbloqueados: ", Juego.desbloqueados)
			get_tree().quit()
		return

	# ---- Elegir personaje según el tramo del nivel
	var en_pelea: bool = nivel._pelea_activa and not nivel._pelea_ganada
	if x > 49 and x < 70: _elegir("chivo")
	elif x > 71 and x < 89: _elegir("conejito")
	elif x > 90 and x < 103: _elegir("pavito")
	elif x > 104 and x < 124: _elegir("tortugo")
	elif x > 125 and x < 150: _elegir("cris")
	elif x > 151: _elegir("chivo")

	# ---- Usar súper poderes en el momento justo
	var listo: bool = j._enfriamiento_super <= 0.0
	if id == "conejito" and x > 76 and x < 80 and listo:
		_pulsar("super")
		if _una_vez("cap_sello"):
			await get_tree().create_timer(0.5).timeout
			_captura("03_conejito_sello")
	if id == "pavito" and x > 92 and _una_vez("auditoria"):
		_pulsar("super")
		await get_tree().create_timer(0.3).timeout
		_captura("04_pavito_auditoria")
	if id == "tortugo" and x > 108.3 and x < 110 and j.is_on_floor() and listo:
		_pulsar("super")
		if _una_vez("cap_pinchos"):
			await get_tree().create_timer(0.3).timeout
			_captura("05_tortugo_pinchos")
	if id == "cris" and x > 128.3 and x < 130.6 and listo and not j.esta_camuflado():
		_pulsar("super")
		if _una_vez("cap_supervisor"):
			await get_tree().create_timer(1.2).timeout
			_captura("06_cris_camuflado")
	if id == "chivo" and x > 157 and x < 170 and _una_vez("paper"):
		_pulsar("super")
		await get_tree().create_timer(0.4).timeout
		_captura("07_chivo_paper")
	if id == "chivo" and x > 57 and x < 58.5 and j.is_on_wall() and _una_vez("cap_trepar"):
		await get_tree().create_timer(0.5).timeout
		_captura("02_chivo_trepa")

	# ---- Pelea contra las jefas
	if en_pelea:
		j._invulnerable = 99.0  # truco del bot: no recibe daño
		if _una_vez("cap_pelea"):
			await get_tree().create_timer(1.0).timeout
			_captura("08_pelea_inicio")
		var objetivo: Node2D = null
		for jefe in nivel.jefes:
			if not jefe.derrotada_ya and (objetivo == null or
					absf(jefe.global_position.x - j.global_position.x) <
					absf(objetivo.global_position.x - j.global_position.x)):
				objetivo = jefe
		if objetivo:
			var dx := objetivo.global_position.x - j.global_position.x
			Input.action_release("derecha")
			Input.action_release("izquierda")
			if absf(dx) > 40:
				Input.action_press("derecha" if dx > 0 else "izquierda")
			elif j.mirando != int(signf(dx)):
				_pulsar("derecha" if dx > 0 else "izquierda", 2)
			if not _soltar.has("atacar"):
				_pulsar("atacar", 2)
			if listo and absf(dx) < 150:
				_pulsar("super")
		if _frame % 120 == 0 and _una_vez("cap_pelea_media_%d" % (_frame / 600)):
			_captura("09_pelea_%d" % _frame)
		return
	if nivel._pelea_ganada and _una_vez("cap_desbloqueo"):
		Input.action_release("izquierda")
		await get_tree().create_timer(0.5).timeout
		_captura("10_desbloqueo")
		_pulsar("personaje_7")
		await get_tree().create_timer(0.4).timeout
		_captura("11_jugando_con_clau")

	# ---- Controles básicos: avanzar, saltar, atacar, escarbar, trepar
	Input.action_press("derecha")
	for e in get_tree().get_nodes_in_group("enemigos"):
		var d: Vector2 = e.global_position - j.global_position
		if d.x > 0 and d.x < 70 and absf(d.y) < 12 and not _soltar.has("atacar"):
			_pulsar("atacar")
	var celda_frente: Vector2i = nivel.mapa.local_to_map(j.global_position + Vector2(12, 1))
	var tierra_delante: bool = nivel.mapa.get_cell_atlas_coords(celda_frente) == Vector2i(1, 0)
	if j.is_on_wall():
		if tierra_delante and id == "topo":
			if not _soltar.has("super"):
				_pulsar("super")
		elif id == "chivo":
			_pulsar("saltar", 10)  # mantener saltar para trepar
		elif j.is_on_floor() and not _soltar.has("saltar"):
			_pulsar("saltar", 20)
	if absf(j.global_position.x - _ultima_x) < 0.2:
		_atascado += 1
	else:
		_atascado = 0
	_ultima_x = j.global_position.x
	# hueco de verdad delante (sin suelo hasta el fondo del mapa): saltar
	var hueco := true
	var base: Vector2i = nivel.mapa.local_to_map(j.global_position + Vector2(18, 0))
	for yy in range(base.y + 1, 16):
		if nivel.mapa.get_cell_source_id(Vector2i(base.x, yy)) != -1:
			hueco = false
			break
	if j.is_on_floor() and hueco and not _soltar.has("saltar"):
		_pulsar("saltar", 22)
	if _atascado > 20 and j.is_on_floor() and not _soltar.has("saltar"):
		_pulsar("saltar", 20)
