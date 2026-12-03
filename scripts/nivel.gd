extends Node2D
## Construye un nivel a partir de un mapa de texto (ver niveles/nivel_01.txt).
## Así se pueden diseñar niveles con cualquier editor de texto.

const TAM := 16
const PASTO := Vector2i(0, 0)
const TIERRA := Vector2i(1, 0)
const SUELO := Vector2i(2, 0)
const PLATAFORMA := Vector2i(3, 0)
const SELLO := Vector2i(4, 0)
const PINCHOS := Vector2i(5, 0)
const REJA := Vector2i(6, 0)

## Textos de los carteles "i" del mapa, en orden de izquierda a derecha.
const PISTAS := [
	"← → moverse   Espacio: saltar",
	"J / Z: ataque básico",
	"¿Tierra blanda? Cambia a Topo (6)\ny escarba con K / X",
	"¡Muro alto! Chivo (4) trepa: empuja\ncontra la pared y mantén Espacio",
	"Sello maldito: solo el Despertar Milenario\nde Conejito (1) lo rompe. ¡Tócalo!",
	"Algo huele raro... la Auditoría de\nPavito (2) revela secretos",
	"¡Pinchos! Tortugo (3) pasa rodando\ncon su Caparazón Viajero (K)",
	"¡El Supervisor vigila! Cris (5) pasa\ncamuflado (K) sin que lo vea",
	"¡Muchos Trámites! El Paper Definitivo\nde Chivo (4) los resuelve todos",
	"Se escuchan maullidos... ¡prepárate!",
]

@export_file("*.txt") var archivo_mapa := "res://niveles/nivel_01.txt"

var mapa: TileMapLayer
var jugador: Jugador
var hud: Hud
var total_estrellas := 0
var punto_control := Vector2.ZERO
var jefes: Array[Jefe] = []

var _ancho := 0
var _alto := 0
var _fondo: TextureRect
var _camara: Camera2D
var _columna_reja := -1
var _pelea_activa := false
var _pelea_ganada := false
var _pos_meta := Vector2.ZERO
var _hay_meta := false


func _ready() -> void:
	add_to_group("nivel")
	Juego.nivel_iniciado()
	_crear_fondo()
	mapa = TileMapLayer.new()
	mapa.tile_set = _crear_tileset()
	add_child(mapa)
	_construir(_leer_mapa())
	hud = Hud.new()
	add_child(hud)
	hud.iniciar(jugador, total_estrellas)
	Juego.musica("nivel")


func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("reiniciar"):
		Juego.reiniciar_nivel()
	if _camara:  # el fondo se mueve más lento que el nivel (efecto parallax)
		var x := _camara.get_screen_center_position().x
		_fondo.position.x = -fposmod(x * 0.3, 320.0)
	# Entrada a la arena de las jefas
	if _columna_reja >= 0 and not _pelea_activa and not _pelea_ganada and jugador \
			and jugador.global_position.x > (_columna_reja + 3) * TAM:
		_empezar_pelea()


# --------------------------------------------------------------- construcción
func _leer_mapa() -> PackedStringArray:
	var filas := PackedStringArray()
	for linea in FileAccess.get_file_as_string(archivo_mapa).split("\n"):
		linea = linea.strip_edges(false, true)
		if not linea.begins_with(";"):
			filas.append(linea)
	while filas.size() > 0 and filas[filas.size() - 1] == "":
		filas.remove_at(filas.size() - 1)
	return filas


func _construir(filas: PackedStringArray) -> void:
	_alto = filas.size()
	var inicio := Vector2(TAM * 2, TAM * 2)
	var pistas := []
	for y in _alto:
		var fila := filas[y]
		_ancho = maxi(_ancho, fila.length())
		for x in fila.length():
			var celda := Vector2i(x, y)
			var centro := Vector2(x * TAM + TAM / 2.0, y * TAM + TAM / 2.0)
			match fila[x]:
				"#":
					var arriba := filas[y - 1][x] if y > 0 and x < filas[y - 1].length() else "."
					mapa.set_cell(celda, 0, SUELO if arriba in ["#", "D"] else PASTO)
				"D":
					mapa.set_cell(celda, 0, TIERRA)
				"M":
					mapa.set_cell(celda, 0, SELLO)
				"W":
					mapa.set_cell(celda, 0, PINCHOS)
				"-":
					mapa.set_cell(celda, 0, PLATAFORMA)
				"P":
					inicio = centro
				"E":
					var e := Enemigo.new()
					e.position = centro
					add_child(e)
				"*", "?":
					var s := Estrella.new()
					s.secreta = fila[x] == "?"
					s.position = centro
					add_child(s)
					total_estrellas += 1
				"C":
					var c := PuntoControl.new()
					c.position = centro
					c.activado.connect(func(p): punto_control = p.global_position)
					add_child(c)
				"V":
					var v := Vigilante.new()
					v.position = centro
					v.configurar(_alto * TAM)
					add_child(v)
				"A":
					_columna_reja = x
				"1", "2":
					var jefe := Jefe.new()
					jefe.id = "clau" if fila[x] == "1" else "mariel"
					jefe.nombre = "Clau" if fila[x] == "1" else "Mariel"
					jefe.position = centro
					jefe.derrotada.connect(_jefa_derrotada)
					add_child(jefe)
					jefes.append(jefe)
				"F":
					_pos_meta = centro + Vector2(0, -8)
					_hay_meta = true
				"i":
					pistas.append(centro)

	pistas.sort_custom(func(a, b): return a.x < b.x)
	for i in mini(pistas.size(), PISTAS.size()):
		var l := Efectos.etiqueta(PISTAS[i], 6, Color("fff6d5"))
		l.size = Vector2(170, 20)
		l.position = pistas[i] - Vector2(85, 14)
		l.modulate.a = 0.9
		add_child(l)

	# Sin arena de jefas, la meta aparece desde el principio
	if _hay_meta and jefes.is_empty():
		_crear_meta()

	punto_control = inicio
	jugador = Jugador.new()
	jugador.position = inicio
	jugador.limite_caida = _alto * TAM + 48
	add_child(jugador)

	_camara = Camera2D.new()
	_camara.limit_left = 0
	_camara.limit_top = 0
	_camara.limit_right = _ancho * TAM
	_camara.limit_bottom = _alto * TAM
	_camara.position_smoothing_enabled = true
	_camara.position_smoothing_speed = 8.0
	jugador.add_child(_camara)


func _crear_meta() -> void:
	var m := Meta.new()
	m.position = _pos_meta
	m.alcanzada.connect(_nivel_completado)
	add_child(m)
	Efectos.polvo(self, _pos_meta, Color("ffd23f"), 12)


func _crear_tileset() -> TileSet:
	var ts := TileSet.new()
	ts.tile_size = Vector2i(TAM, TAM)
	ts.add_physics_layer()
	ts.set_physics_layer_collision_layer(0, 1)
	var fuente := TileSetAtlasSource.new()
	fuente.texture = preload("res://assets/sprites/bloques.png")
	fuente.texture_region_size = Vector2i(TAM, TAM)
	ts.add_source(fuente, 0)
	var mitad := TAM / 2.0
	for coords in [PASTO, TIERRA, SUELO, PLATAFORMA, SELLO, PINCHOS, REJA]:
		fuente.create_tile(coords)
		if coords == PINCHOS:
			continue  # los pinchos no son sólidos: hacen daño al pisarlos
		var datos := fuente.get_tile_data(coords, 0)
		datos.add_collision_polygon(0)
		var abajo := -mitad + 5 if coords == PLATAFORMA else mitad
		datos.set_collision_polygon_points(0, 0, PackedVector2Array([
			Vector2(-mitad, -mitad), Vector2(mitad, -mitad),
			Vector2(mitad, abajo), Vector2(-mitad, abajo)]))
		if coords == PLATAFORMA:
			datos.set_collision_polygon_one_way(0, 0, true)
	return ts


func _crear_fondo() -> void:
	var capa := CanvasLayer.new()
	capa.layer = -1
	add_child(capa)
	_fondo = TextureRect.new()
	_fondo.texture = preload("res://assets/sprites/fondo.png")
	_fondo.stretch_mode = TextureRect.STRETCH_TILE
	_fondo.size = Vector2(320 * 3, 180)
	capa.add_child(_fondo)


# ----------------------------------------------------- consultas del jugador
func _celda(pos_global: Vector2) -> Vector2i:
	return mapa.local_to_map(mapa.to_local(pos_global))


func _es(celda: Vector2i, tipo: Vector2i) -> bool:
	return mapa.get_cell_source_id(celda) == 0 and mapa.get_cell_atlas_coords(celda) == tipo


## Topo: borra un bloque de tierra blanda. Devuelve true si escarbó.
func excavar(pos_global: Vector2) -> bool:
	var celda := _celda(pos_global)
	if not _es(celda, TIERRA):
		return false
	mapa.erase_cell(celda)
	Efectos.polvo(self, mapa.map_to_local(celda), Color("c08a52"), 10)
	return true


## Conejito (en Despertar Milenario): rompe un sello maldito.
func romper_sello(pos_global: Vector2) -> void:
	var celda := _celda(pos_global)
	if not _es(celda, SELLO):
		return
	mapa.erase_cell(celda)
	Efectos.polvo(self, mapa.map_to_local(celda), Color("d39bff"), 10)
	Juego.sonido("golpe")


func es_pincho(pos_global: Vector2) -> bool:
	return _es(_celda(pos_global), PINCHOS)


## Pinchos o Supervisor: el jugador vuelve al último punto de control.
func volver_a_control(j: Jugador, texto: String) -> void:
	Efectos.texto_flotante(self, j.global_position + Vector2(0, -14), texto, Color("ff5d8f"), 7)
	j.teletransportar(punto_control)


## Tras perder toda la vida: reaparece en el punto de control.
func reaparecer_jugador() -> void:
	if _pelea_activa and not _pelea_ganada:
		_reiniciar_pelea()
	jugador.reaparecer(punto_control)


# ---------------------------------------------------------- pelea de jefas
func _poner_reja(cerrada: bool) -> void:
	var suelo := _alto - 1
	for y in _alto:
		if mapa.get_cell_source_id(Vector2i(_columna_reja, y)) != -1 and not _es(Vector2i(_columna_reja, y), REJA):
			suelo = y
			break
	for y in suelo:
		var celda := Vector2i(_columna_reja, y)
		if cerrada:
			mapa.set_cell(celda, 0, REJA)
		elif _es(celda, REJA):
			mapa.erase_cell(celda)


func _empezar_pelea() -> void:
	_pelea_activa = true
	_poner_reja(true)
	Juego.musica("jefe")
	for jefe in jefes:
		jefe.activar()
	hud.mostrar_jefes(jefes)
	hud.mostrar_aviso("¡Clau y Mariel bloquean el camino!")


func _reiniciar_pelea() -> void:
	_pelea_activa = false
	_poner_reja(false)
	for jefe in jefes:
		jefe.reiniciar()
	hud.ocultar_jefes()
	Juego.musica("nivel")


func _jefa_derrotada(_jefe: Jefe) -> void:
	var quedan := jefes.filter(func(j): return not j.derrotada_ya)
	for j in quedan:
		j.enojarse()
	if not quedan.is_empty():
		return
	_pelea_ganada = true
	_poner_reja(false)
	Juego.musica("victoria")
	var ids := []
	for j in jefes:
		ids.append(j.id)
	Juego.desbloquear(ids)
	hud.ocultar_jefes()
	hud.mostrar_aviso("¡Clau y Mariel se unen a la pandilla!\nUsa las teclas 7 y 8 para jugar con ellas")
	if _hay_meta:
		_crear_meta()
	await get_tree().create_timer(3.0).timeout
	Juego.musica("nivel")


func _nivel_completado() -> void:
	Juego.musica("victoria")
	hud.mostrar_mensaje("¡Nivel completado!",
		"Estrellas: %d / %d\nPulsa R para jugar de nuevo" % [Juego.estrellas, total_estrellas])
