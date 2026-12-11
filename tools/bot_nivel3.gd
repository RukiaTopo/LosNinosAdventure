extends Node
## Bot de prueba del nivel 3 (El Volcán): cruza la lava, esquiva rocas y bolas de fuego,
## vence a Anita, trepa con Chivo, planea con Pavito y pelea contra Caro y Maikol.
## Uso: godot res://tools/bot_nivel3.tscn -- <carpeta_capturas>
## (No es parte del juego; sirve para comprobar que el nivel se puede pasar.)

const PASOS := [
	{"pj": "topo", "ir": 63.5},                  # pozos con lava que salta, rocas, fuego
	{"pj": "topo", "ir": 68.0},                  # plataformas sobre el lago de lava
	{"pj": "topo", "ir": 72.0},
	{"pj": "topo", "ir": 76.0},
	{"pj": "topo", "ir": 80.0},
	{"pj": "topo", "ir": 84.5},
	{"pj": "tortugo", "rodar": 87.5},            # río de lava
	{"pj": "topo", "ir": 106.5},
	{"pj": "chivo", "pelea": "mini"},             # Anita
	{"pj": "chivo", "ir": 145.0},
	{"pj": "chivo", "trepar": 4},                 # acantilado
	{"pj": "pavito", "planear": 172.0},           # mar de lava
	{"pj": "topo", "ir": 189.5},
	{"pj": "chivo", "pelea": "final"},            # Caro y Maikol
	{"pj": "topo", "ir": 217.5},                  # bandera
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
var _salto_soltado := -10
var _dir := 1.0


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		_carpeta = args[0]
	DirAccess.make_dir_recursive_absolute(_carpeta)
	Juego.nivel_actual = 2
	Juego.desbloqueados = ["clau", "mariel", "benjis", "nati"]
	Juego.indice_actual = Juego.indice_de("topo")
	add_child(load("res://scenes/main.tscn").instantiate())


func _pulsar(accion: String, frames := 3) -> void:
	if accion == "saltar" and (_frame - _salto_soltado < 4 or Input.is_action_pressed("saltar")):
		return
	Input.action_press(accion)
	_soltar[accion] = frames


func _captura(nombre: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [_carpeta, nombre])
	print("captura: ", nombre)


func _captura_tarde(nombre: String, segundos: float) -> void:
	await get_tree().create_timer(segundos).timeout
	_captura(nombre)


func _una_vez(clave: String) -> bool:
	if _hechos.has(clave):
		return false
	_hechos[clave] = true
	return true


func _soltar_dir() -> void:
	Input.action_release("derecha")
	Input.action_release("izquierda")


func _ir_hacia(j: Jugador, x_px: float, margen := 3.0) -> bool:
	var dx := x_px - j.global_position.x
	_soltar_dir()
	if absf(dx) <= margen:
		return true
	_dir = signf(dx)
	Input.action_press("derecha" if dx > 0 else "izquierda")
	return false


func _suelo(j: Jugador) -> int:
	return int((j.global_position.y + 12.0) / 16.0)


func _salir(texto: String, captura: String) -> void:
	print(texto)
	_captura(captura)
	set_physics_process(false)
	await get_tree().create_timer(0.2).timeout
	get_tree().quit()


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
		_salir("RETROCESO (volvió al punto de control) en paso %d, x=%.1f fila=%d" % [
			_paso, _ultima_pos.x / 16, int((_ultima_pos.y + 12) / 16)], "99_retroceso")
		return
	if _frame % 300 == 0:
		print("frame %d paso %d x=%.1f fila=%d vida=%d estrellas=%d pj=%s" % [
			_frame, _paso, j.global_position.x / 16, _suelo(j), j.vida, Juego.estrellas, j.datos["id"]])
	if _frame > 60 * 300 or _atascado > 60 * 12:
		_salir("ATASCADO en paso %d x=%.1f fila=%d" % [_paso, j.global_position.x / 16, _suelo(j)],
			"99_atascado")
		return
	if j.global_position.distance_to(_ultima_pos) < 0.2:
		_atascado += 1
	else:
		_atascado = 0
	_ultima_pos = j.global_position
	if j._gano:
		_soltar_dir()
		if _una_vez("fin"):
			print("NIVEL 3 COMPLETADO. golpes=%d estrellas=%d Desbloqueados: %s" % [
				_golpes, Juego.estrellas, Juego.desbloqueados])
			_captura_tarde("12_meta", 0.5)
			await get_tree().create_timer(1.0).timeout
			get_tree().quit()
		return
	if _paso >= PASOS.size():
		return
	var paso: Dictionary = PASOS[_paso]
	if OS.get_environment("TRAZA") == str(_paso) and _frame % 6 == 0:
		print("  t%d x=%.2f y=%.2f suelo=%s muro=%s vy=%.0f vx=%.0f super=%.2f muerto=%s pj=%s" % [_frame,
			j.global_position.x / 16, j.global_position.y / 16, j.is_on_floor(), j.is_on_wall(),
			j.velocity.y, j.velocity.x, j._poder_activo, j._muerto, j.datos["id"]])
	if j.datos["id"] != paso["pj"]:
		_soltar_dir()
		Juego.elegir_personaje(Juego.indice_de(paso["pj"]))
		return
	var listo := false
	if paso.has("pelea"):
		listo = _pelear(j, nivel, paso["pelea"])
	elif paso.has("ir"):
		listo = _caminar(j, nivel, paso["ir"] * 16)
	elif paso.has("rodar"):
		listo = _rodar(j, nivel, paso["rodar"] * 16)
	elif paso.has("trepar"):
		listo = _trepar(j, paso["trepar"])
	elif paso.has("planear"):
		listo = _planear(j, paso["planear"] * 16)
	if listo:
		print("paso %d listo (%s) en x=%.1f fila=%d frame %d golpes=%d" % [
			_paso, paso, j.global_position.x / 16, _suelo(j), _frame, _golpes])
		_paso += 1
		_soltar_dir()


## Hay que saltar si delante no hay suelo o hay lava.
func _hueco_delante(j: Jugador, nivel) -> bool:
	var pie := _suelo(j)
	var adelante := j.global_position + Vector2(_dir * 14, 0)
	var celda_suelo: Vector2i = nivel.mapa.local_to_map(Vector2(adelante.x, pie * 16 + 8))
	var celda_pie: Vector2i = nivel.mapa.local_to_map(Vector2(adelante.x, pie * 16 - 8))
	var lava: Vector2i = nivel.LAVA
	return nivel.mapa.get_cell_source_id(celda_suelo) == -1 \
		or nivel.mapa.get_cell_atlas_coords(celda_suelo) == lava \
		or nivel.mapa.get_cell_atlas_coords(celda_pie) == lava


## ¿Es mal momento para avanzar? (bolas de lava, rocas que caen, fuego encendido)
func _peligro_delante(j: Jugador, nivel, saltando: bool) -> bool:
	for p in nivel.get_children():
		if not p is Peligro:
			continue
		var dx: float = (p.global_position.x - j.global_position.x) * _dir
		var queda: float = p.periodo - p._reloj
		match p.tipo:
			"bola":
				if saltando and dx > -4 and dx < 72 and (p._activo or queda < 0.9):
					return true
			"roca":
				if dx > 6 and dx < 44 and (p._activo or queda < 1.3):
					return true
			"fuego":
				if dx > 12 and dx < 34 and absf(p.global_position.y - j.global_position.y) < 12 \
						and not (not p._activo and queda > 0.7):
					return true
	return false


func _caminar(j: Jugador, nivel, x_px: float) -> bool:
	if j.is_on_floor() and absf(x_px - j.global_position.x) <= 4.0:
		_soltar_dir()
		return true
	if not j.is_on_floor():
		_ir_hacia(j, x_px, 2.0)  # en el aire: apuntar al objetivo
		return false
	_dir = signf(x_px - j.global_position.x)
	for e in get_tree().get_nodes_in_group("enemigos"):
		var d: Vector2 = e.global_position - j.global_position
		if signf(d.x) == _dir and absf(d.x) < 70 and absf(d.y) < 14 and not _soltar.has("atacar"):
			_pulsar("atacar")
	var hueco := _hueco_delante(j, nivel)
	if _peligro_delante(j, nivel, hueco):
		_soltar_dir()
		return false
	_ir_hacia(j, x_px, 4.0)
	if (hueco or j.is_on_wall()) and absf(x_px - j.global_position.x) > 12.0:
		_pulsar("saltar", 22)
	return false


## Tortugo: sube al escalón y rueda sobre la lava.
func _rodar(j: Jugador, nivel, x_px: float) -> bool:
	if j.global_position.x > 99.5 * 16 and j.is_on_floor():
		return true
	if j.super_activo("caparazon_viajero"):
		_soltar_dir()
		return false
	if not j.is_on_floor():
		_ir_hacia(j, x_px, 2.0)
		return false
	if _ir_hacia(j, x_px, 3.0):
		if j.mirando != 1:
			_pulsar("derecha", 2)
		elif j._enfriamiento_super <= 0.0:
			_pulsar("super")
			if _una_vez("cap_lava"):
				_captura_tarde("03_tortugo_rio", 0.3)
	elif j.is_on_wall():
		_pulsar("saltar", 20)
	return false


## Chivo: empuja contra la pared y mantiene saltar hasta llegar arriba.
func _trepar(j: Jugador, fila: int) -> bool:
	if j.is_on_floor() and _suelo(j) == fila:
		return true
	Input.action_press("derecha")
	Input.action_press("saltar")
	_soltar["saltar"] = 10
	if _una_vez("cap_trepar"):
		_captura_tarde("05_chivo_acantilado", 0.8)
	return false


func _planear(j: Jugador, x_px: float) -> bool:
	if j.is_on_floor() and j.global_position.x > x_px and _suelo(j) == 12:
		return true
	Input.action_press("derecha")
	if j.is_on_floor() and j.global_position.x > 152.0 * 16 and not _soltar.has("saltar"):
		_pulsar("saltar", 600)
		if _una_vez("cap_planeo"):
			_captura_tarde("06_pavito_planea", 1.5)
	return false


func _pelear(j: Jugador, nivel, cual: String) -> bool:
	var activa: bool = nivel._mini_activa if cual == "mini" else nivel._pelea_activa
	var ganada: bool = nivel._mini_ganada if cual == "mini" else nivel._pelea_ganada
	var lista: Array = nivel.jefes_mini if cual == "mini" else nivel.jefes
	if ganada:
		if _una_vez("cap_gana_" + cual):
			_captura_tarde("08_%s_ganada" % cual, 0.4)
		return true
	if not activa:
		_caminar(j, nivel, (lista[0].global_position.x))
		return false
	j._invulnerable = 99.0  # truco del bot: no recibe daño en las peleas
	if _una_vez("cap_pelea_" + cual):
		_captura_tarde("07_%s_pelea" % cual, 1.2)
	if _frame % 300 == 0:
		_captura("09_%s_%d" % [cual, _frame])
	var objetivo: Node2D = null
	for jefe in lista:
		if not jefe.derrotada_ya and (objetivo == null or
				absf(jefe.global_position.x - j.global_position.x) <
				absf(objetivo.global_position.x - j.global_position.x)):
			objetivo = jefe
	if objetivo == null:
		return false
	var dx := objetivo.global_position.x - j.global_position.x
	_soltar_dir()
	if absf(dx) > 40:
		Input.action_press("derecha" if dx > 0 else "izquierda")
	elif j.mirando != int(signf(dx)):
		_pulsar("derecha" if dx > 0 else "izquierda", 2)
	if not _soltar.has("atacar"):
		_pulsar("atacar", 2)
	if j._enfriamiento_super <= 0.0 and absf(dx) < 150:
		_pulsar("super")
	return false
