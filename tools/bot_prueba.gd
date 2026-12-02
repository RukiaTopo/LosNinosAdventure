extends Node
## Bot de prueba: juega el nivel solo y guarda capturas de pantalla.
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
	add_child(load("res://scenes/main.tscn").instantiate())


func _pulsar(accion: String, frames := 3) -> void:
	if OS.get_environment("BOT_DEBUG") != "":
		print("  pulsar ", accion, " frame ", _frame)
	Input.action_press(accion)
	_soltar[accion] = frames


func _captura(nombre: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [_carpeta, nombre])
	print("captura: ", nombre)


func _physics_process(_delta: float) -> void:
	_frame += 1
	for a in _soltar.keys():
		_soltar[a] -= 1
		if _soltar[a] <= 0:
			Input.action_release(a)
			_soltar.erase(a)
	var j: Jugador = get_tree().get_first_node_in_group("jugador")
	if j == null:
		return
	var x := j.global_position.x / 16.0
	if _frame == 1:  # truco del bot: vida extra para poder recorrer todo el nivel
		j.vida_maxima = 9
		j.vida = 9
	if _frame == 30:
		_captura("01_inicio")
	if _frame % 240 == 0 or (OS.get_environment("BOT_DEBUG") != "" and _frame % 6 == 0 and _frame < 300):
		print("frame %d  x=%.1f  vida=%d  estrellas=%d  personaje=%s" % [_frame, x, j.vida, Juego.estrellas, j.datos["id"]])

	# Eventos especiales
	if x > 36 and not _hechos.has("cap_tierra"):
		_hechos["cap_tierra"] = true
		_captura("02_muro_tierra")
	if x > 70 and not _hechos.has("auditoria"):
		_hechos["auditoria"] = true
		_pulsar("personaje_2")
		await get_tree().create_timer(0.2).timeout
		_pulsar("super")
		await get_tree().create_timer(0.3).timeout
		_captura("03_auditoria_pavito")
		_pulsar("personaje_6")
	if x > 87 and not _hechos.has("paper"):
		_hechos["paper"] = true
		_pulsar("personaje_4")
		await get_tree().create_timer(0.2).timeout
		_pulsar("super")
		await get_tree().create_timer(0.35).timeout
		_captura("04_paper_definitivo")
		await get_tree().create_timer(0.6).timeout
		_captura("05_despues_del_paper")
	if j._gano and not _hechos.has("fin"):
		_hechos["fin"] = true
		await get_tree().create_timer(0.5).timeout
		_captura("06_meta")
		await get_tree().create_timer(0.3).timeout
		get_tree().quit()
	if _frame > 60 * 90:
		print("TIEMPO AGOTADO en x=", x)
		_captura("99_atascado")
		get_tree().quit()
	if j._gano:
		Input.action_release("derecha")
		return

	# Controles básicos: avanzar, saltar obstáculos, atacar enemigos cercanos
	Input.action_press("derecha")
	for e in get_tree().get_nodes_in_group("enemigos"):
		var d: Vector2 = e.global_position - j.global_position
		if d.x > 0 and d.x < 70 and absf(d.y) < 12 and not _soltar.has("atacar"):
			_pulsar("atacar")
	var nivel = get_tree().get_first_node_in_group("nivel")
	var celda_frente: Vector2i = nivel.mapa.local_to_map(j.global_position + Vector2(12, 1))
	var tierra_delante: bool = nivel.mapa.get_cell_atlas_coords(celda_frente) == Vector2i(1, 0)
	if j.is_on_wall():
		if tierra_delante and j.datos["id"] == "topo" and not _soltar.has("super"):
			_pulsar("super")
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
