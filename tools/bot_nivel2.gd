extends Node
## Bot de prueba del nivel 2: sube la montaña usando a cada personaje en su tramo,
## pelea contra Benjis y Nati y guarda capturas.
## Uso: godot res://tools/bot_nivel2.tscn -- <carpeta_capturas>
## (No es parte del juego; sirve para comprobar que el nivel se puede pasar.)

# Filas de los suelos (ver tools/generar_nivel_02.py)
const PASOS := [
	{"pj": "topo", "subir": "der", "fila": 67},                # inicio -> piso 1
	{"pj": "topo", "subir": "izq", "fila": 64},                # fuego
	{"pj": "topo", "subir": "der", "fila": 61},                # tierra blanda
	{"pj": "topo", "subir": "izq", "fila": 58},                # trámites
	{"pj": "chivo", "ir": 29.0},                                # al pie de la pared
	{"pj": "chivo", "subir": "der", "fila": 45},               # trepa y sube
	{"pj": "conejito", "subir": "izq", "fila": 42},            # sello
	{"pj": "tortugo", "subir": "der", "fila": 39},             # lava
	{"pj": "cris", "subir": "izq", "fila": 36},                # supervisor
	{"pj": "topo", "subir": "der", "fila": 33},                # trámites y fuego
	{"pj": "pavito", "plataforma": [32.0, 31]},
	{"pj": "pavito", "plataforma": [35.0, 29]},
	{"pj": "pavito", "plataforma": [32.0, 27]},
	{"pj": "pavito", "plataforma": [35.0, 25]},
	{"pj": "pavito", "plataforma": [30.0, 23]},
	{"pj": "pavito", "planear": 33},                           # cruza el mar de lava
	{"pj": "pavito", "plataforma": [6.5, 31]},
	{"pj": "pavito", "plataforma": [3.5, 29]},
	{"pj": "pavito", "plataforma": [6.5, 27]},
	{"pj": "pavito", "plataforma": [3.5, 25]},
	{"pj": "pavito", "plataforma": [6.5, 23]},
	{"pj": "pavito", "subir": "izq", "fila": 20},
	{"pj": "topo", "subir": "der", "fila": 17},
	{"pj": "topo", "subir": "izq", "fila": 14},
	{"pj": "chivo", "pelea": true},
]

var _carpeta := "user://capturas"
var _frame := 0
var _paso := 0
var _soltar := {}
var _hechos := {}
var _ultima_pos := Vector2.ZERO
var _atascado := 0
var _golpes := 0
var _vida_antes := 0


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		_carpeta = args[0]
	DirAccess.make_dir_recursive_absolute(_carpeta)
	Juego.nivel_actual = 1
	Juego.desbloqueados = ["clau", "mariel"]
	Juego.indice_actual = Juego.indice_de("topo")
	add_child(load("res://scenes/main.tscn").instantiate())


var _salto_soltado := -10
var _dir := 1.0


func _pulsar(accion: String, frames := 3) -> void:
	if accion == "saltar" and (_frame - _salto_soltado < 4 or Input.is_action_pressed("saltar")):
		return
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


func _ir_hacia(j: Jugador, x_px: float, margen := 3.0) -> bool:
	var dx := x_px - j.global_position.x
	Input.action_release("derecha")
	Input.action_release("izquierda")
	if absf(dx) <= margen:
		return true
	Input.action_press("derecha" if dx > 0 else "izquierda")
	return false


func _suelo(j: Jugador) -> int:
	return int((j.global_position.y + 12.0) / 16.0)


func _physics_process(_delta: float) -> void:
	_frame += 1
	for a in _soltar.keys():
		_soltar[a] -= 1
		if _soltar[a] <= 0:
			Input.action_release(a)
			if a == "saltar":
				_salto_soltado = _frame
			_soltar.erase(a)
	var j: Jugador = get_tree().get_first_node_in_group("jugador")
	var nivel = get_tree().get_first_node_in_group("nivel")
	if j == null or nivel == null:
		return
	if _frame == 1:
		_vida_antes = j.vida
	if j.vida < _vida_antes:
		_golpes += 1
		print("  golpe recibido en x=%.1f fila=%d (paso %d)" % [j.global_position.x / 16, _suelo(j), _paso])
	_vida_antes = j.vida
	if j.global_position.distance_to(_ultima_pos) > 40 and _frame > 5:
		print("RETROCESO (volvió al punto de control) en paso %d, x=%.1f fila=%d" % [
			_paso, _ultima_pos.x / 16, int((_ultima_pos.y + 12) / 16)])
		_captura("99_retroceso")
		await get_tree().create_timer(0.1).timeout
		get_tree().quit()
		set_physics_process(false)
		return
	if _frame % 300 == 0:
		print("frame %d paso %d x=%.1f fila=%d vida=%d estrellas=%d pj=%s" % [
			_frame, _paso, j.global_position.x / 16, _suelo(j), j.vida, Juego.estrellas, j.datos["id"]])
	if _frame > 60 * 240 or _atascado > 60 * 12:
		print("ATASCADO en paso %d x=%.1f fila=%d" % [_paso, j.global_position.x / 16, _suelo(j)])
		_captura("99_atascado")
		set_physics_process(false)
		await get_tree().create_timer(0.1).timeout
		get_tree().quit()
		return
	if j.global_position.distance_to(_ultima_pos) < 0.2:
		_atascado += 1
	else:
		_atascado = 0
	_ultima_pos = j.global_position
	if j._gano:
		Input.action_release("derecha")
		Input.action_release("izquierda")
		if _una_vez("fin"):
			_captura_tarde("12_meta", 0.6)
			print("NIVEL 2 COMPLETADO. golpes=%d estrellas=%d Desbloqueados: %s" % [
				_golpes, Juego.estrellas, Juego.desbloqueados])
			get_tree().quit()
		return
	if _paso >= PASOS.size():
		return
	var paso: Dictionary = PASOS[_paso]
	if OS.get_environment("TRAZA") != "" and _paso >= 24 and _frame % 20 == 0:
		print("  t%d x=%.2f y=%.2f suelo=%s fila=%d izq=%s der=%s salto=%s vy=%.0f" % [_frame,
			j.global_position.x / 16, j.global_position.y / 16, j.is_on_floor(), _suelo(j),
			Input.is_action_pressed("izquierda"), Input.is_action_pressed("derecha"),
			Input.is_action_pressed("saltar"), j.velocity.y])
	var id: String = j.datos["id"]
	if id != paso["pj"]:
		Input.action_release("derecha")
		Input.action_release("izquierda")
		Juego.elegir_personaje(Juego.indice_de(paso["pj"]))
		return
	if paso.has("pelea"):
		_pelear(j, nivel)
		if OS.get_environment("TRAZA") != "" and _frame % 20 == 0:
			print("   tras pelear der=%s vx=%.1f bloqueo=%.2f muerto=%s gano=%s eje=%.1f activa=%s" % [Input.is_action_pressed("derecha"),
				j.velocity.x, j._bloqueo_control, j._muerto, j._gano, Input.get_axis("izquierda", "derecha"), nivel._pelea_activa])
		return
	if _obstaculos(j, nivel, id):
		return
	var listo := false
	if paso.has("ir"):
		listo = _ir_hacia(j, paso["ir"] * 16 + 8) and j.is_on_floor()
	elif paso.has("subir"):
		listo = _subir(j, paso["subir"], paso["fila"])
	elif paso.has("plataforma"):
		listo = _plataforma(j, paso["plataforma"][0], paso["plataforma"][1])
	elif paso.has("planear"):
		listo = _planear(j, paso["planear"])
	if listo:
		print("paso %d listo (%s) en x=%.1f fila=%d frame %d" % [
			_paso, paso, j.global_position.x / 16, _suelo(j), _frame])
		_paso += 1
		Input.action_release("saltar")


## Sube por el hueco del techo: hasta el escalón y luego al piso de arriba.
func _subir(j: Jugador, lado: String, fila: int) -> bool:
	var piso := _suelo(j)
	if j.is_on_floor() and piso <= fila:
		return true
	var x_escalon := 36.0 * 16 if lado == "der" else 4.0 * 16
	var adentro := "izquierda" if lado == "der" else "derecha"
	if j.datos["id"] == "chivo" and (j.is_on_wall() or j._trepando):
		Input.action_press("saltar")  # mantener Espacio para trepar
		_soltar["saltar"] = 10
	if j.is_on_floor() and piso == fila + 1:
		# en el escalón: salta y entra al piso
		if not _soltar.has("saltar"):
			Input.action_release("derecha")
			Input.action_release("izquierda")
			_pulsar("saltar", 25)
			_soltar[adentro] = 40
			Input.action_press(adentro)
		return false
	if not j.is_on_floor():
		if _soltar.has(adentro):
			return false
		_ir_hacia(j, x_escalon, 4.0)
		return false
	var dx := absf(x_escalon - j.global_position.x)
	_ir_hacia(j, x_escalon, 4.0)
	if j.is_on_wall() and j.datos["id"] != "chivo":
		_pulsar("saltar", 20)  # algo bloquea el paso: saltarlo
	if dx < 40.0 and not _soltar.has("saltar") and piso >= fila + 2:
		_pulsar("saltar", 25)
	return false


func _plataforma(j: Jugador, x: float, fila: int) -> bool:
	if j.is_on_floor() and _suelo(j) == fila:
		return true
	var cerca := _ir_hacia(j, x * 16, 6.0)
	if j.is_on_floor() and absf(x * 16 - j.global_position.x) < 24.0 and not _soltar.has("saltar") \
			and _suelo(j) > fila:
		_pulsar("saltar", 25)
	return cerca and false


func _planear(j: Jugador, fila: int) -> bool:
	if j.is_on_floor() and _suelo(j) == fila and j.global_position.x < 9 * 16:
		return true
	Input.action_press("izquierda")
	if j.is_on_floor() and j.global_position.x < 26.5 * 16 and not _soltar.has("saltar"):
		_pulsar("saltar", 600)  # mantener Espacio = planear
		if _una_vez("cap_planeo"):
			_captura_tarde("06_pavito_planea", 1.2)
	return false


## Fuego, enemigos, tierra, sello, lava y Supervisor. Devuelve true si hay que esperar.
func _obstaculos(j: Jugador, nivel, id: String) -> bool:
	if Input.is_action_pressed("izquierda"):
		_dir = -1.0
	elif Input.is_action_pressed("derecha"):
		_dir = 1.0
	var dir := _dir
	var listo: bool = j._enfriamiento_super <= 0.0
	for e in get_tree().get_nodes_in_group("enemigos"):
		var d: Vector2 = e.global_position - j.global_position
		if signf(d.x) == dir and absf(d.x) < 70 and absf(d.y) < 12 and not _soltar.has("atacar"):
			if j.mirando != int(dir):
				return false
			_pulsar("atacar")
	# Fuego: esperar a que se apague justo antes de pasar
	if j.is_on_floor():
		for p in nivel.get_children():
			if p is Peligro and p.tipo == "fuego":
				var d: Vector2 = p.global_position - j.global_position
				if signf(d.x) == dir and absf(d.x) < 34 and absf(d.x) > 12 and absf(d.y) < 12:
					var seguro: bool = not p._activo and p.periodo - p._reloj > 0.7
					if not seguro:
						Input.action_release("derecha")
						Input.action_release("izquierda")
						return true
	var frente: Vector2i = nivel.mapa.local_to_map(j.global_position + Vector2(12 * dir, 1))
	var tipo_frente: Vector2i = nivel.mapa.get_cell_atlas_coords(frente)
	if id == "topo" and j.is_on_wall() and tipo_frente == Vector2i(1, 0) and not _soltar.has("super"):
		_pulsar("super")
		if _una_vez("cap_topo"):
			_captura("02_topo_escarba")
	if id == "conejito" and listo:
		var lejos: Vector2i = nivel.mapa.local_to_map(j.global_position + Vector2(30 * dir, 1))
		if nivel.mapa.get_cell_atlas_coords(lejos) == Vector2i(4, 0):
			_pulsar("super")
			if _una_vez("cap_sello"):
				_captura_tarde("04_conejito_sello", 0.4)
	if id == "tortugo" and listo and j.is_on_floor():
		var lava: Vector2i = nivel.mapa.local_to_map(j.global_position + Vector2(14 * dir, 1))
		if nivel.mapa.get_cell_atlas_coords(lava) == Vector2i(8, 0):
			_pulsar("super")
			if _una_vez("cap_lava"):
				_captura_tarde("05_tortugo_lava", 0.3)
	if id == "cris" and listo and not j.esta_camuflado():
		for v in nivel.get_children():
			if v is Vigilante and absf(v.global_position.y - j.global_position.y) < 16 \
					and j.global_position.x - v.global_position.x < 21 * 16 + 12:
				_pulsar("super")
				if _una_vez("cap_cris"):
					_captura_tarde("05b_cris_camuflado", 1.0)
	if id == "chivo" and j.is_on_wall() and _una_vez("cap_trepar"):
		_captura_tarde("03_chivo_trepa", 0.8)
	return false


func _pelear(j: Jugador, nivel) -> void:
	var en_pelea: bool = nivel._pelea_activa and not nivel._pelea_ganada
	if not nivel._pelea_activa:
		Input.action_press("derecha")
		return
	if not en_pelea:
		Input.action_release("izquierda")
		Input.action_press("derecha")
		if _una_vez("cap_desbloqueo"):
			_captura("10_desbloqueo")
		return
	j._invulnerable = 99.0  # truco del bot: no recibe daño en la pelea
	if _una_vez("cap_pelea"):
		_captura_tarde("08_pelea_inicio", 1.0)
	if _frame % 240 == 0:
		_captura("09_pelea_%d" % _frame)
	var objetivo: Node2D = null
	for jefe in nivel.jefes:
		if not jefe.derrotada_ya and (objetivo == null or
				absf(jefe.global_position.x - j.global_position.x) <
				absf(objetivo.global_position.x - j.global_position.x)):
			objetivo = jefe
	if objetivo == null:
		return
	var dx := objetivo.global_position.x - j.global_position.x
	Input.action_release("derecha")
	Input.action_release("izquierda")
	if absf(dx) > 40:
		Input.action_press("derecha" if dx > 0 else "izquierda")
	elif j.mirando != int(signf(dx)):
		_pulsar("derecha" if dx > 0 else "izquierda", 2)
	if not _soltar.has("atacar"):
		_pulsar("atacar", 2)
	if j._enfriamiento_super <= 0.0 and absf(dx) < 150:
		_pulsar("super")


func _captura_tarde(nombre: String, segundos: float) -> void:
	await get_tree().create_timer(segundos).timeout
	_captura(nombre)
