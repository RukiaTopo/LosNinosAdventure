extends Node2D
## Construye un nivel a partir de un mapa de texto (ver niveles/nivel_01.txt).
## Así se pueden diseñar niveles con cualquier editor de texto.
##
## Además de los bloques, el mapa admite "instrucciones" en líneas de comentario:
##   ;@titulo=Nivel 1: Las Afueras
##   ;@tema=pradera | montana
##   ;@musica=nivel            (assets/audio/musica_<nombre>.ogg)
##   ;@musica_jefe=jefe
##   ;@jefes=clau,mariel       (los caracteres 1 y 2 del mapa)
##   ;@minijefe=anita          (el caracter 3: mini jefa a mitad de nivel, entre "a" y "z")
##   ;@pista=Texto del cartel | la barra hace un salto de línea

const TAM := 16
const PASTO := Vector2i(0, 0)
const TIERRA := Vector2i(1, 0)
const SUELO := Vector2i(2, 0)
const PLATAFORMA := Vector2i(3, 0)
const SELLO := Vector2i(4, 0)
const PINCHOS := Vector2i(5, 0)
const REJA := Vector2i(6, 0)
const ROCA_VOLCANICA := Vector2i(7, 0)
const LAVA := Vector2i(8, 0)
const PIEDRA := Vector2i(9, 0)
const ESTALACTITAS := Vector2i(10, 0)

@export_file("*.txt") var archivo_mapa := "res://niveles/nivel_01.txt"

var mapa: TileMapLayer
var jugador: Jugador
var hud: Hud
var total_estrellas := 0
var punto_control := Vector2.ZERO
var jefes: Array[Jefe] = []
var config := {
	"titulo": "", "tema": "pradera", "musica": "nivel", "musica_jefe": "jefe",
	"jefes": "clau,mariel", "minijefe": "",
}
var pistas_texto: Array[String] = []

var _ancho := 0
var _alto := 0
var _fondo: TextureRect
var _tinte: ColorRect
var _brasas: CPUParticles2D
var _modulador: CanvasModulate
var _camara: Camera2D
var _celda_reja := Vector2i(-1, -1)
var _pelea_activa := false
var _pelea_ganada := false
# Mini arena (a mitad de nivel): reja de entrada "a", reja de salida "z", mini jefa "3"
var jefes_mini: Array[Jefe] = []
var _celda_mini := Vector2i(-1, -1)
var _celda_salida := Vector2i(-1, -1)
var _mini_activa := false
var _mini_ganada := false
var _nivel_terminado := false
var _pos_meta := Vector2.ZERO
var _hay_meta := false


func _ready() -> void:
	add_to_group("nivel")
	archivo_mapa = Juego.archivo_nivel()
	Juego.nivel_iniciado()
	var filas := _leer_mapa()
	_crear_fondo()
	mapa = TileMapLayer.new()
	mapa.tile_set = _crear_tileset()
	add_child(mapa)
	_construir(filas)
	hud = Hud.new()
	add_child(hud)
	hud.iniciar(jugador, total_estrellas)
	Juego.musica(config["musica"])
	if config["titulo"] != "":
		hud.mostrar_aviso(config["titulo"])


func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("reiniciar"):
		Juego.reiniciar_nivel()
	if Input.is_action_just_pressed("menu"):
		Juego.ir_al_titulo()
	if _nivel_terminado and Input.is_action_just_pressed("aceptar"):
		if Juego.nivel_actual + 1 < Juego.NIVELES.size():
			Juego.jugar_nivel(Juego.nivel_actual + 1)
		else:
			Juego.ir_al_titulo()
	if _camara:
		var centro := _camara.get_screen_center_position()
		# el fondo se mueve más lento que el nivel (efecto parallax)
		_fondo.position.x = -fposmod(centro.x * 0.3, 320.0)
		if config["tema"] == "montana":
			_actualizar_calor(centro.y)
	# Entrada a la mini arena
	if _celda_mini.x >= 0 and not _mini_activa and not _mini_ganada and jugador \
			and _dentro_de_arena(_celda_mini):
		_empezar_mini()
	# Entrada a la arena de los jefes
	if _celda_reja.x >= 0 and not _pelea_activa and not _pelea_ganada and jugador \
			and _dentro_de_arena(_celda_reja):
		_empezar_pelea()


## El jugador cruzó la reja (3 bloques más allá) y está en el piso de la arena.
func _dentro_de_arena(reja: Vector2i) -> bool:
	return jugador.global_position.x > (reja.x + 3) * TAM \
		and jugador.global_position.y < (reja.y + 1) * TAM \
		and jugador.global_position.y > (reja.y - 12) * TAM


## Montaña: mientras más alto, más rojizo el cielo y más brasas.
func _actualizar_calor(y: float) -> void:
	var altura := clampf(1.0 - y / float(_alto * TAM), 0.0, 1.0)
	var calor := clampf((altura - 0.15) / 0.75, 0.0, 1.0)
	_fondo.modulate = Color.WHITE.lerp(Color(1.0, 0.55, 0.42), calor)
	_tinte.color = Color(0.9, 0.15, 0.05, 0.28 * calor)
	_modulador.color = Color.WHITE.lerp(Color(1.0, 0.86, 0.8), calor)
	_brasas.emitting = calor > 0.15
	_brasas.modulate.a = calor


# --------------------------------------------------------------- construcción
func _leer_mapa() -> PackedStringArray:
	var filas := PackedStringArray()
	for linea in FileAccess.get_file_as_string(archivo_mapa).split("\n"):
		linea = linea.strip_edges(false, true)
		if linea.begins_with(";@"):
			var partes := linea.substr(2).split("=", true, 1)
			if partes.size() == 2:
				var clave := partes[0].strip_edges()
				var valor := partes[1].strip_edges()
				if clave == "pista":
					pistas_texto.append(valor.replace(" | ", "\n").replace("|", "\n"))
				else:
					config[clave] = valor
		elif not linea.begins_with(";"):
			filas.append(linea)
	while filas.size() > 0 and filas[filas.size() - 1] == "":
		filas.remove_at(filas.size() - 1)
	return filas


func _bloque_solido(y: int) -> Vector2i:
	if config["tema"] == "volcan":
		return ROCA_VOLCANICA
	if config["tema"] != "montana":
		return SUELO
	var altura := 1.0 - float(y) / _alto
	if altura > 0.55:
		return ROCA_VOLCANICA
	return PIEDRA


func _construir(filas: PackedStringArray) -> void:
	_alto = filas.size()
	var inicio := Vector2(TAM * 2, TAM * 2)
	var pistas := []
	var ids_jefes: PackedStringArray = config["jefes"].split(",")
	for y in _alto:
		var fila := filas[y]
		_ancho = maxi(_ancho, fila.length())
		for x in fila.length():
			var celda := Vector2i(x, y)
			var centro := Vector2(x * TAM + TAM / 2.0, y * TAM + TAM / 2.0)
			match fila[x]:
				"#":
					var arriba := filas[y - 1][x] if y > 0 and x < filas[y - 1].length() else "."
					var expuesto := not arriba in ["#", "D"]
					var bloque := _bloque_solido(y)
					if expuesto and (config["tema"] == "pradera" or
							(config["tema"] == "montana" and float(y) / _alto > 0.8)):
						bloque = PASTO
					mapa.set_cell(celda, 0, bloque)
				"D":
					mapa.set_cell(celda, 0, TIERRA)
				"M":
					mapa.set_cell(celda, 0, SELLO)
				"W":
					mapa.set_cell(celda, 0, PINCHOS)
				"L":
					mapa.set_cell(celda, 0, LAVA)
				"b":  # lava con una bola de fuego que salta
					mapa.set_cell(celda, 0, LAVA)
					var bola := Peligro.new()
					bola.tipo = "bola"
					bola.periodo = 2.4
					bola.desfase = fmod(x * 0.53, 2.4)
					bola.position = centro
					add_child(bola)
				"R":  # aquí caen rocas volcánicas del cielo
					var roca := Peligro.new()
					roca.tipo = "roca"
					roca.periodo = 3.2
					roca.desfase = fmod(x * 0.41, 3.2)
					roca.altura_caida = minf(y * TAM + 8.0, 170.0)
					roca.position = centro
					add_child(roca)
				"T":
					mapa.set_cell(celda, 0, ESTALACTITAS)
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
				"f":
					var fuego := Peligro.new()
					fuego.tipo = "fuego"
					fuego.desfase = fmod(x * 0.37, 2.6)
					fuego.position = centro
					add_child(fuego)
				"V":
					var v := Vigilante.new()
					v.position = centro
					var arriba_v := y
					while arriba_v > 0 and filas[arriba_v - 1].length() > x + 1 \
							and not filas[arriba_v - 1][x + 1] in ["#", "D", "M", "T"]:
						arriba_v -= 1
					var abajo_v := y
					while abajo_v + 1 < _alto and filas[abajo_v + 1].length() > x + 1 \
							and not filas[abajo_v + 1][x + 1] in ["#", "D", "M", "-", "L", "W"]:
						abajo_v += 1
					v.configurar((y - arriba_v) * TAM + TAM / 2.0, (abajo_v - y) * TAM + TAM / 2.0)
					add_child(v)
				"A":
					_celda_reja = celda
				"a":
					_celda_mini = celda
				"z":
					_celda_salida = celda
				"3":
					var id_mini: String = config["minijefe"] if config["minijefe"] != "" else "anita"
					var mini := Jefe.new()
					mini.id = id_mini
					mini.nombre = Juego.personajes[maxi(Juego.indice_de(id_mini), 0)]["nombre"]
					mini.vida_maxima = 14
					mini.position = centro
					mini.derrotada.connect(_mini_derrotada)
					add_child(mini)
					jefes_mini.append(mini)
				"1", "2":
					var indice := 0 if fila[x] == "1" else 1
					var id_jefe := ids_jefes[indice].strip_edges() if indice < ids_jefes.size() else "clau"
					var jefe := Jefe.new()
					jefe.id = id_jefe
					var datos_jefe: Dictionary = Juego.personajes[maxi(Juego.indice_de(id_jefe), 0)]
					jefe.nombre = datos_jefe["nombre"]
					jefe.position = centro
					jefe.derrotada.connect(_jefa_derrotada)
					add_child(jefe)
					jefes.append(jefe)
				"F":
					_pos_meta = centro + Vector2(0, -8)
					_hay_meta = true
				"i":
					pistas.append(centro)

	# Carteles: de abajo hacia arriba y de izquierda a derecha
	pistas.sort_custom(func(a, b): return a.y > b.y or (a.y == b.y and a.x < b.x))
	for i in mini(pistas.size(), pistas_texto.size()):
		var l := Efectos.etiqueta(pistas_texto[i], 6, Color("fff6d5"))
		l.size = Vector2(170, 20)
		l.position = pistas[i] - Vector2(85, 14)
		l.modulate.a = 0.9
		l.z_index = 20
		add_child(l)

	# La salida de la mini arena empieza cerrada
	if _celda_salida.x >= 0:
		_poner_reja(true, _celda_salida)

	# Sin arena de jefes, la meta aparece desde el principio
	if _hay_meta and jefes.is_empty():
		call_deferred("_crear_meta")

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
	for coords in [PASTO, TIERRA, SUELO, PLATAFORMA, SELLO, PINCHOS, REJA,
			ROCA_VOLCANICA, LAVA, PIEDRA, ESTALACTITAS]:
		fuente.create_tile(coords)
		if coords == PINCHOS or coords == LAVA:
			continue  # no son sólidos: hacen daño al pisarlos
		var datos := fuente.get_tile_data(coords, 0)
		datos.add_collision_polygon(0)
		var abajo := mitad
		if coords == PLATAFORMA:
			abajo = -mitad + 5
		elif coords == ESTALACTITAS:
			abajo = 1.0  # techo bajito: solo se pasa agachado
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
	match config["tema"]:
		"montana": _fondo.texture = preload("res://assets/sprites/fondo_montana.png")
		"volcan": _fondo.texture = preload("res://assets/sprites/fondo_volcan.png")
		_: _fondo.texture = preload("res://assets/sprites/fondo.png")
	_fondo.stretch_mode = TextureRect.STRETCH_TILE
	_fondo.size = Vector2(320 * 3, 180)
	capa.add_child(_fondo)
	_tinte = ColorRect.new()
	_tinte.size = Vector2(320, 180)
	_tinte.color = Color(0, 0, 0, 0)
	capa.add_child(_tinte)
	_brasas = CPUParticles2D.new()
	_brasas.position = Vector2(160, 190)
	_brasas.emitting = false
	_brasas.amount = 40
	_brasas.lifetime = 4.0
	_brasas.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	_brasas.emission_rect_extents = Vector2(170, 4)
	_brasas.direction = Vector2(0, -1)
	_brasas.spread = 25.0
	_brasas.gravity = Vector2(0, -10)
	_brasas.initial_velocity_min = 20.0
	_brasas.initial_velocity_max = 50.0
	_brasas.scale_amount_min = 1.0
	_brasas.scale_amount_max = 2.0
	var degradado := Gradient.new()
	degradado.set_color(0, Color("ffd23f"))
	degradado.set_color(1, Color(1, 0.3, 0.1, 0))
	_brasas.color_ramp = degradado
	capa.add_child(_brasas)
	_modulador = CanvasModulate.new()
	add_child(_modulador)
	if config["tema"] == "volcan":
		_brasas.emitting = true
		_modulador.color = Color(1.0, 0.9, 0.85)
		for i in 3:  # el volcán del fondo está en erupción
			_fondo.add_child(_erupcion(Vector2(160 + i * 320, 50)))


func _erupcion(pos: Vector2) -> CPUParticles2D:
	var p := CPUParticles2D.new()
	p.position = pos
	p.amount = 24
	p.lifetime = 1.6
	p.direction = Vector2(0, -1)
	p.spread = 30.0
	p.gravity = Vector2(0, 90)
	p.initial_velocity_min = 40.0
	p.initial_velocity_max = 85.0
	p.scale_amount_min = 1.5
	p.scale_amount_max = 3.0
	var degradado := Gradient.new()
	degradado.set_color(0, Color("ffd23f"))
	degradado.set_color(1, Color(1, 0.25, 0.1, 0))
	p.color_ramp = degradado
	return p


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


func es_lava(pos_global: Vector2) -> bool:
	return _es(_celda(pos_global), LAVA)


## Pinchos, lava o Supervisor: el jugador vuelve al último punto de control.
func volver_a_control(j: Jugador, texto: String) -> void:
	Efectos.texto_flotante(self, j.global_position + Vector2(0, -14), texto, Color("ff5d8f"), 7)
	j.teletransportar(punto_control)


## Tras perder toda la vida: reaparece en el punto de control.
func reaparecer_jugador() -> void:
	if _pelea_activa and not _pelea_ganada:
		_reiniciar_pelea()
	if _mini_activa and not _mini_ganada:
		_reiniciar_mini()
	jugador.reaparecer(punto_control)


# ---------------------------------------------------------- pelea de jefes
## La reja ocupa la columna de la "A": desde ahí hacia arriba y abajo hasta tocar roca.
func _celdas_reja(base: Vector2i) -> Array:
	var celdas := [base]
	var y := base.y - 1
	while y >= 0 and (mapa.get_cell_source_id(Vector2i(base.x, y)) == -1
			or _es(Vector2i(base.x, y), REJA)):
		celdas.append(Vector2i(base.x, y))
		y -= 1
	y = base.y + 1
	while y < _alto and (mapa.get_cell_source_id(Vector2i(base.x, y)) == -1
			or _es(Vector2i(base.x, y), REJA)):
		celdas.append(Vector2i(base.x, y))
		y += 1
	return celdas


func _poner_reja(cerrada: bool, base := Vector2i(-1, -1)) -> void:
	if base.x < 0:
		base = _celda_reja
	for celda in _celdas_reja(base):
		if cerrada:
			mapa.set_cell(celda, 0, REJA)
		elif _es(celda, REJA):
			mapa.erase_cell(celda)


# ------------------------------------------------------- mini jefa (a mitad)
func _empezar_mini() -> void:
	_mini_activa = true
	_poner_reja(true, _celda_mini)
	Juego.musica(config.get("musica_mini", "jefe"))
	for jefe in jefes_mini:
		jefe.activar()
	hud.mostrar_jefes(jefes_mini)
	hud.mostrar_aviso("¡%s te cierra el paso!" % jefes_mini[0].nombre)


func _reiniciar_mini() -> void:
	_mini_activa = false
	_poner_reja(false, _celda_mini)
	for jefe in jefes_mini:
		jefe.reiniciar()
	hud.ocultar_jefes()
	Juego.musica(config["musica"])


func _mini_derrotada(_jefe: Jefe) -> void:
	if jefes_mini.any(func(j): return not j.derrotada_ya):
		return
	_mini_ganada = true
	_poner_reja(false, _celda_mini)
	_poner_reja(false, _celda_salida)
	Juego.musica("victoria")
	var ids := []
	for j in jefes_mini:
		ids.append(j.id)
	Juego.desbloquear(ids)
	hud.ocultar_jefes()
	hud.mostrar_aviso("¡%s se une a la pandilla!\n%s" % [jefes_mini[0].nombre, _texto_teclas(jefes_mini)])
	await get_tree().create_timer(3.0).timeout
	if not _pelea_activa and not _nivel_terminado:
		Juego.musica(config["musica"])


## "Usa la tecla 9..." o, para los personajes 11 en adelante, "Q / E".
func _texto_teclas(lista: Array) -> String:
	var teclas := []
	for j in lista:
		var n := Juego.indice_de(j.id) + 1
		if n <= 10:
			teclas.append(str(n % 10))
	if teclas.size() == lista.size():
		return "Usa %s %s para jugar con %s" % [
			"las teclas" if teclas.size() > 1 else "la tecla", " y ".join(teclas),
			"ellos" if lista.size() > 1 else "ella"]
	return "Cámbiate con Q / E para jugar con %s" % ("ellos" if lista.size() > 1 else "ella")


func _nombres_jefes() -> String:
	var nombres := []
	for j in jefes:
		nombres.append(j.nombre)
	return " y ".join(nombres)


func _empezar_pelea() -> void:
	_pelea_activa = true
	_poner_reja(true)
	Juego.musica(config["musica_jefe"])
	for jefe in jefes:
		jefe.activar()
	hud.mostrar_jefes(jefes)
	hud.mostrar_aviso("¡%s bloquean el camino!" % _nombres_jefes())


func _reiniciar_pelea() -> void:
	_pelea_activa = false
	_poner_reja(false)
	for jefe in jefes:
		jefe.reiniciar()
	hud.ocultar_jefes()
	Juego.musica(config["musica"])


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
	hud.mostrar_aviso("¡%s se unen a la pandilla!\n%s" % [_nombres_jefes(), _texto_teclas(jefes)])
	if _hay_meta:
		call_deferred("_crear_meta")
	await get_tree().create_timer(3.0).timeout
	if not _nivel_terminado:
		Juego.musica(config["musica"])


func _nivel_completado() -> void:
	_nivel_terminado = true
	Juego.completar_nivel()
	Juego.musica("victoria")
	var siguiente := "Enter: siguiente nivel" if Juego.nivel_actual + 1 < Juego.NIVELES.size() \
		else "Enter: volver al menú"
	hud.mostrar_mensaje("¡Nivel completado!",
		"Estrellas: %d / %d\n%s · R: repetir" % [Juego.estrellas, total_estrellas, siguiente])
