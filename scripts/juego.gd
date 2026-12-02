extends Node
## Estado global del juego (autoload llamado "Juego").
## - Carga los personajes desde data/personajes.json
## - Registra los controles (teclado y mando)
## - Guarda el progreso: estrellas y personaje elegido

signal personaje_cambiado(datos: Dictionary)
signal estrellas_cambiadas(total: int)

const RUTA_PERSONAJES := "res://data/personajes.json"

var personajes: Array = []
var indice_actual := 0
var estrellas := 0
var _estrellas_al_iniciar_nivel := 0


func _ready() -> void:
	_cargar_personajes()
	_registrar_controles()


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


func cambiar_personaje(paso: int) -> void:
	elegir_personaje(wrapi(indice_actual + paso, 0, personajes.size()))


func elegir_personaje(indice: int) -> void:
	if indice < 0 or indice >= personajes.size() or indice == indice_actual:
		return
	indice_actual = indice
	personaje_cambiado.emit(personaje_actual())


func sumar_estrella() -> void:
	estrellas += 1
	estrellas_cambiadas.emit(estrellas)


func nivel_iniciado() -> void:
	_estrellas_al_iniciar_nivel = estrellas


func reiniciar_nivel() -> void:
	estrellas = _estrellas_al_iniciar_nivel
	get_tree().call_deferred("reload_current_scene")


# ------------------------------------------------------------------ controles
func _registrar_controles() -> void:
	_accion("izquierda", [KEY_A, KEY_LEFT], [JOY_BUTTON_DPAD_LEFT], JOY_AXIS_LEFT_X, -1.0)
	_accion("derecha", [KEY_D, KEY_RIGHT], [JOY_BUTTON_DPAD_RIGHT], JOY_AXIS_LEFT_X, 1.0)
	_accion("abajo", [KEY_S, KEY_DOWN], [JOY_BUTTON_DPAD_DOWN], JOY_AXIS_LEFT_Y, 1.0)
	_accion("saltar", [KEY_SPACE, KEY_W, KEY_UP], [JOY_BUTTON_A])
	_accion("atacar", [KEY_J, KEY_Z], [JOY_BUTTON_X])
	_accion("super", [KEY_K, KEY_X], [JOY_BUTTON_Y, JOY_BUTTON_B])
	_accion("personaje_anterior", [KEY_Q], [JOY_BUTTON_LEFT_SHOULDER])
	_accion("personaje_siguiente", [KEY_E], [JOY_BUTTON_RIGHT_SHOULDER])
	_accion("reiniciar", [KEY_R], [JOY_BUTTON_BACK])
	for i in 6:
		_accion("personaje_%d" % (i + 1), [KEY_1 + i], [])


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
