extends Node
## Estado global del juego (autoload llamado "Juego").
## - Carga los personajes desde data/personajes.json
## - Registra los controles (teclado y mando)
## - La partida (personajes, niveles, monedero de estrellas, mochila y mejoras)
##   se guarda a mano en la casa de Teddy
## - Reproduce la música y los efectos de sonido

signal personaje_cambiado(datos: Dictionary)
signal estrellas_cambiadas(total: int)
signal personajes_desbloqueados
signal monedero_cambiado(total: int)
signal mochila_cambiada

const RUTA_PERSONAJES := "res://data/personajes.json"
const RUTA_PROGRESO := "user://progreso.cfg"  # versión antigua (se guardaba sola)
const RUTA_PARTIDA := "user://partida.cfg"
const RUTA_TIENDA := "res://data/tienda.json"
const MAX_PERSONAJES := 13
const NIVELES := [
	{"archivo": "res://niveles/nivel_01.txt", "nombre": "Nivel 1: Las Afueras"},
	{"archivo": "res://niveles/nivel_02.txt", "nombre": "Nivel 2: La Montaña Ardiente"},
	{"archivo": "res://niveles/nivel_03.txt", "nombre": "Nivel 3: El Volcán"},
]
const ESCENA_NIVEL := "res://scenes/main.tscn"
const ESCENA_TITULO := "res://scenes/titulo.tscn"
const ESCENA_MUNDO := "res://scenes/mundo.tscn"

var personajes: Array = []
var indice_actual := 0
var estrellas := 0
var desbloqueados: Array = []  # ids de personajes que empezaron bloqueados y ya se ganaron
var niveles_completados: Array = []  # índices de niveles terminados
var nivel_actual := 0
var _estrellas_al_iniciar_nivel := 0

# Partida
var monedero := 0                       # estrellas para gastar en la tienda
var mochila := {"cura": 0, "ctrlz": 0}  # pociones
var mejoras := {}                       # id de mejora -> veces comprada
var sin_guardar := false
var tienda := {}                        # catálogo (data/tienda.json)

# Dónde está el jugador en el mundo (mapa, casa, tienda, castillo)
var lugar := "mapa"
var entrada := "inicio"

var _musica: AudioStreamPlayer
var _musica_actual := ""
var _sonidos := {}
var _reproductores: Array[AudioStreamPlayer] = []


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_cargar_personajes()
	_cargar_tienda()
	_cargar_progreso()
	_registrar_controles()
	_preparar_audio()
	add_child(preload("res://scripts/controles_tactiles.gd").new())


# ---------------------------------------------------------------- personajes
func _cargar_personajes() -> void:
	var texto := FileAccess.get_file_as_string(RUTA_PERSONAJES)
	var datos = JSON.parse_string(texto)
	if typeof(datos) != TYPE_DICTIONARY:
		push_error("No se pudo leer %s" % RUTA_PERSONAJES)
		return
	personajes = datos["personajes"]
	indice_actual = maxi(0, indice_de("topo"))


func indice_de(id: String) -> int:
	for i in personajes.size():
		if personajes[i]["id"] == id:
			return i
	return -1


func personaje_actual() -> Dictionary:
	return personajes[indice_actual]


func esta_disponible(indice: int) -> bool:
	if indice < 0 or indice >= personajes.size():
		return false
	var p: Dictionary = personajes[indice]
	return not p.get("bloqueado", false) or p["id"] in desbloqueados


func cambiar_personaje(paso: int) -> void:
	var i := indice_actual
	for _intento in personajes.size():
		i = wrapi(i + paso, 0, personajes.size())
		if esta_disponible(i):
			elegir_personaje(i)
			return


func elegir_personaje(indice: int) -> void:
	if not esta_disponible(indice) or indice == indice_actual:
		return
	indice_actual = indice
	personaje_cambiado.emit(personaje_actual())


func desbloquear(ids: Array) -> void:
	for id in ids:
		if not id in desbloqueados:
			desbloqueados.append(id)
	sin_guardar = true
	personajes_desbloqueados.emit()


func _cargar_progreso() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(RUTA_PARTIDA) == OK:
		desbloqueados = cfg.get_value("partida", "desbloqueados", [])
		niveles_completados = cfg.get_value("partida", "niveles_completados", [])
		monedero = cfg.get_value("partida", "monedero", 0)
		mochila.merge(cfg.get_value("partida", "mochila", {}), true)
		mejoras = cfg.get_value("partida", "mejoras", {})
		var i := indice_de(cfg.get_value("partida", "personaje", "topo"))
		if i >= 0 and esta_disponible(i):
			indice_actual = i
	elif cfg.load(RUTA_PROGRESO) == OK:  # progreso de antes de que existiera la casa de Teddy
		desbloqueados = cfg.get_value("progreso", "desbloqueados", [])
		niveles_completados = cfg.get_value("progreso", "niveles_completados", [])
	sin_guardar = false


func hay_partida() -> bool:
	return FileAccess.file_exists(RUTA_PARTIDA) or FileAccess.file_exists(RUTA_PROGRESO)


func continuar_partida() -> void:
	_cargar_progreso()
	monedero_cambiado.emit(monedero)
	mochila_cambiada.emit()


func nueva_partida() -> void:
	desbloqueados = []
	niveles_completados = []
	monedero = 0
	mochila = {"cura": 0, "ctrlz": 0}
	mejoras = {}
	indice_actual = maxi(0, indice_de("topo"))
	sin_guardar = false
	monedero_cambiado.emit(monedero)
	mochila_cambiada.emit()


## Se llama desde la casa de Teddy.
func guardar_partida() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("partida", "desbloqueados", desbloqueados)
	cfg.set_value("partida", "niveles_completados", niveles_completados)
	cfg.set_value("partida", "monedero", monedero)
	cfg.set_value("partida", "mochila", mochila)
	cfg.set_value("partida", "mejoras", mejoras)
	cfg.set_value("partida", "personaje", personaje_actual()["id"])
	cfg.save(RUTA_PARTIDA)
	sin_guardar = false


# --------------------------------------------------------------------- tienda
func _cargar_tienda() -> void:
	var datos = JSON.parse_string(FileAccess.get_file_as_string(RUTA_TIENDA))
	if typeof(datos) == TYPE_DICTIONARY:
		tienda = datos


func objeto(id: String) -> Dictionary:
	for o in tienda.get("objetos", []):
		if o["id"] == id:
			return o
	return {}


func objetos_de(vendedor: String) -> Array:
	return tienda.get("objetos", []).filter(func(o): return o["vendedor"] == vendedor)


## Cuántas veces se compró una mejora (0 = no la tienes).
func nivel_mejora(id: String) -> int:
	return int(mejoras.get(id, 0))


func tiene_mejora(id: String) -> bool:
	return nivel_mejora(id) > 0


## Precio actual, o -1 si ya no se puede comprar más.
func precio(o: Dictionary) -> int:
	if o["tipo"] == "pocion":
		return o["precio"] if int(mochila.get(o["id"], 0)) < int(o["maximo"]) else -1
	var n := nivel_mejora(o["id"])
	return int(o["precios"][n]) if n < o["precios"].size() else -1


## Devuelve "" si se compró, o el motivo por el que no se pudo.
func comprar(id: String) -> String:
	var o := objeto(id)
	if o.is_empty():
		return "Ese objeto no existe"
	var p := precio(o)
	if p < 0:
		return "¡Ya tienes el máximo!" if o["tipo"] == "pocion" else "¡Ya tienes esta mejora!"
	if monedero < p:
		return "Te faltan %d estrellas" % (p - monedero)
	monedero -= p
	if o["tipo"] == "pocion":
		mochila[id] = int(mochila.get(id, 0)) + 1
		mochila_cambiada.emit()
	else:
		mejoras[id] = nivel_mejora(id) + 1
	sin_guardar = true
	monedero_cambiado.emit(monedero)
	return ""


## Gasta una poción de la mochila. Devuelve false si no quedaban.
func usar_pocion(id: String) -> bool:
	if int(mochila.get(id, 0)) <= 0:
		return false
	mochila[id] -= 1
	sin_guardar = true
	mochila_cambiada.emit()
	return true


# ------------------------------------------------------------------ estrellas
func sumar_estrella() -> void:
	estrellas += 1
	estrellas_cambiadas.emit(estrellas)
	sonido("estrella")


func nivel_iniciado() -> void:
	estrellas = 0  # las estrellas se cuentan por nivel
	_estrellas_al_iniciar_nivel = estrellas


# --------------------------------------------------------------------- niveles
func archivo_nivel() -> String:
	return NIVELES[clampi(nivel_actual, 0, NIVELES.size() - 1)]["archivo"]


func nivel_disponible(i: int) -> bool:
	if i <= 0:
		return true
	if i >= NIVELES.size():
		return false
	# El nivel 2 también se abre si ya venciste a Clau y Mariel en una versión anterior
	return (i - 1) in niveles_completados or (i == 1 and "clau" in desbloqueados)


## Marca el nivel como terminado y pasa las estrellas al monedero. Devuelve cuántas.
func completar_nivel() -> int:
	if not nivel_actual in niveles_completados:
		niveles_completados.append(nivel_actual)
	monedero += estrellas
	sin_guardar = true
	monedero_cambiado.emit(monedero)
	return estrellas


func jugar_nivel(i: int) -> void:
	nivel_actual = i
	get_tree().call_deferred("change_scene_to_file", ESCENA_NIVEL)


## Va a un lugar del mundo: "mapa", "casa", "tienda" o "castillo".
## `desde` indica en qué puerta aparece el personaje.
func ir_a(nuevo_lugar: String, desde := "inicio") -> void:
	lugar = nuevo_lugar
	entrada = desde
	get_tree().call_deferred("change_scene_to_file", ESCENA_MUNDO)


func volver_al_castillo() -> void:
	ir_a("castillo", "puerta%d" % nivel_actual)


func ir_al_titulo() -> void:
	get_tree().call_deferred("change_scene_to_file", ESCENA_TITULO)


func reiniciar_nivel() -> void:
	estrellas = _estrellas_al_iniciar_nivel
	get_tree().call_deferred("reload_current_scene")


# ---------------------------------------------------------------------- audio
func _preparar_audio() -> void:
	_musica = AudioStreamPlayer.new()
	_musica.volume_db = -8.0
	add_child(_musica)
	for i in 8:
		var r := AudioStreamPlayer.new()
		r.volume_db = -6.0
		add_child(r)
		_reproductores.append(r)


## nombre: "nivel", "jefe", "victoria" o "" para silencio.
func musica(nombre: String) -> void:
	if nombre == _musica_actual:
		return
	_musica_actual = nombre
	_musica.stop()
	if nombre == "":
		return
	var ruta := "res://assets/audio/victoria.ogg" if nombre == "victoria" \
		else "res://assets/audio/musica_%s.ogg" % nombre
	var stream: AudioStreamOggVorbis = load(ruta)
	stream.loop = nombre != "victoria"
	_musica.stream = stream
	_musica.play()


func sonido(nombre: String) -> void:
	if not _sonidos.has(nombre):
		var ruta := "res://assets/audio/%s.wav" % nombre
		if not ResourceLoader.exists(ruta):
			return
		_sonidos[nombre] = load(ruta)
	for r in _reproductores:
		if not r.playing:
			r.stream = _sonidos[nombre]
			r.play()
			return


# ------------------------------------------------------------------ controles
func _registrar_controles() -> void:
	_accion("izquierda", [KEY_A, KEY_LEFT], [JOY_BUTTON_DPAD_LEFT], JOY_AXIS_LEFT_X, -1.0)
	_accion("derecha", [KEY_D, KEY_RIGHT], [JOY_BUTTON_DPAD_RIGHT], JOY_AXIS_LEFT_X, 1.0)
	_accion("abajo", [KEY_S, KEY_DOWN], [JOY_BUTTON_DPAD_DOWN], JOY_AXIS_LEFT_Y, 1.0)
	_accion("arriba", [KEY_W, KEY_UP], [JOY_BUTTON_DPAD_UP], JOY_AXIS_LEFT_Y, -1.0)
	_accion("usar_pocion", [KEY_F], [JOY_BUTTON_LEFT_STICK])
	_accion("saltar", [KEY_SPACE, KEY_W, KEY_UP], [JOY_BUTTON_A])
	_accion("atacar", [KEY_J, KEY_Z], [JOY_BUTTON_X])
	_accion("super", [KEY_K, KEY_X], [JOY_BUTTON_Y, JOY_BUTTON_B])
	_accion("personaje_anterior", [KEY_Q], [JOY_BUTTON_LEFT_SHOULDER])
	_accion("personaje_siguiente", [KEY_E], [JOY_BUTTON_RIGHT_SHOULDER])
	_accion("reiniciar", [KEY_R], [JOY_BUTTON_BACK])
	_accion("aceptar", [KEY_ENTER, KEY_KP_ENTER], [JOY_BUTTON_START])
	_accion("menu", [KEY_ESCAPE], [JOY_BUTTON_GUIDE])
	for i in MAX_PERSONAJES:
		# teclas 1..9 y luego 0 para el personaje 10 (del 11 en adelante: Q / E)
		var teclas := [KEY_1 + i] if i < 9 else ([KEY_0] if i == 9 else [])
		_accion("personaje_%d" % (i + 1), teclas, [])


func _accion(nombre: String, teclas: Array, botones: Array,
		eje: int = -1, direccion: float = 0.0) -> void:
	if InputMap.has_action(nombre):
		return  # ya definida en el editor: se respeta
	InputMap.add_action(nombre, 0.3)
	for tecla in teclas:
		var ev := InputEventKey.new()
		ev.physical_keycode = tecla
		InputMap.action_add_event(nombre, ev)
	for boton in botones:
		var ev := InputEventJoypadButton.new()
		ev.button_index = boton
		InputMap.action_add_event(nombre, ev)
	if eje >= 0:
		var ev := InputEventJoypadMotion.new()
		ev.axis = eje
		ev.axis_value = direccion
		InputMap.action_add_event(nombre, ev)
