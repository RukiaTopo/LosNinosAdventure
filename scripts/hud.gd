class_name Hud
extends CanvasLayer
## Interfaz en pantalla: vida, estrellas, personaje actual, carga del súper,
## retratos de la pandilla y barras de vida de las jefas.

const ITEMS := preload("res://assets/sprites/items.png")
const ANCHO := 320.0

var _jugador: Jugador
var _total_estrellas := 0
var _caja_corazones: Control
var _caja_retratos: Control
var _texto_estrellas: Label
var _nombre: Label
var _detalle: Label
var _barra: ColorRect
var _retratos := {}  # indice de personaje -> TextureRect
var _mensaje: Label
var _submensaje: Label
var _aviso: Label
var _caja_jefes: Control
var _barras_jefes := {}
var _pociones := {}  # id -> Label con la cantidad


func iniciar(jugador: Jugador, total_estrellas: int) -> void:
	layer = 10
	_jugador = jugador
	_total_estrellas = total_estrellas

	_caja_corazones = Control.new()
	_caja_corazones.position = Vector2(6, 5)
	add_child(_caja_corazones)

	_icono(Rect2(0, 0, 8, 8), Vector2(6, 15))
	_texto_estrellas = _etiqueta(Vector2(16, 13), 60, 7)

	# Pociones de la mochila (solo se ven si tienes)
	for n in 2:
		var id: String = ["cura", "ctrlz"][n]
		var caja := Control.new()
		caja.position = Vector2(5 + n * 22, 23)
		add_child(caja)
		var icono := TextureRect.new()
		var at := AtlasTexture.new()
		at.atlas = preload("res://assets/sprites/mundo/objetos.png")
		at.region = Rect2(n * 16, 0, 16, 16)
		icono.texture = at
		icono.scale = Vector2(0.625, 0.625)
		caja.add_child(icono)
		var l := _etiqueta(Vector2(10, 0), 14, 6, HORIZONTAL_ALIGNMENT_LEFT, caja)
		_pociones[id] = l
	var tecla := _etiqueta(Vector2(48, 23), 30, 5)
	tecla.text = "F: curar"
	tecla.modulate.a = 0.7
	_pociones["tecla"] = tecla
	Juego.mochila_cambiada.connect(_al_cambiar_mochila)
	_al_cambiar_mochila()

	_caja_retratos = Control.new()
	add_child(_caja_retratos)
	_crear_retratos()

	# Personaje actual (arriba a la derecha)
	_nombre = _etiqueta(Vector2(ANCHO - 70, 2), 64, 8, HORIZONTAL_ALIGNMENT_RIGHT)
	_detalle = _etiqueta(Vector2(ANCHO - 186, 22), 180, 5, HORIZONTAL_ALIGNMENT_RIGHT)
	var fondo_barra := ColorRect.new()
	fondo_barra.color = Color("1b1428")
	fondo_barra.position = Vector2(ANCHO - 56, 14)
	fondo_barra.size = Vector2(50, 4)
	add_child(fondo_barra)
	_barra = ColorRect.new()
	_barra.position = fondo_barra.position + Vector2(1, 1)
	_barra.size = Vector2(48, 2)
	add_child(_barra)

	var ayuda := _etiqueta(Vector2(0, 170), ANCHO, 5, HORIZONTAL_ALIGNMENT_CENTER)
	ayuda.text = "A/D mover · Espacio saltar · J atacar · K súper · F poción · Q/E o 1-9,0 cambiar · R reiniciar · Esc castillo"
	ayuda.modulate.a = 0.75
	ayuda.visible = not DisplayServer.is_touchscreen_available()  # en celular están los botones

	_caja_jefes = Control.new()
	_caja_jefes.visible = false
	add_child(_caja_jefes)

	_aviso = _etiqueta(Vector2(0, 40), ANCHO, 9, HORIZONTAL_ALIGNMENT_CENTER)
	_aviso.size.y = 30
	_mensaje = _etiqueta(Vector2(0, 64), ANCHO, 16, HORIZONTAL_ALIGNMENT_CENTER)
	_submensaje = _etiqueta(Vector2(0, 88), ANCHO, 7, HORIZONTAL_ALIGNMENT_CENTER)

	jugador.vida_cambiada.connect(_al_cambiar_vida)
	jugador.super_cambiado.connect(_al_cambiar_super)
	Juego.estrellas_cambiadas.connect(_al_cambiar_estrellas)
	Juego.personaje_cambiado.connect(_al_cambiar_personaje)
	Juego.personajes_desbloqueados.connect(_crear_retratos)
	_al_cambiar_vida(jugador.vida, jugador.vida_maxima)
	_al_cambiar_super(1.0)
	_al_cambiar_estrellas(Juego.estrellas)
	_al_cambiar_personaje(Juego.personaje_actual())


func _etiqueta(pos: Vector2, ancho: float, tamano: int,
		alineacion := HORIZONTAL_ALIGNMENT_LEFT, padre: Node = self) -> Label:
	var l := Efectos.etiqueta("", tamano, Color.WHITE)
	l.horizontal_alignment = alineacion
	l.position = pos
	l.size = Vector2(ancho, tamano + 4)
	padre.add_child(l)
	return l


func _icono(region: Rect2, pos: Vector2, padre: Node = self) -> TextureRect:
	var at := AtlasTexture.new()
	at.atlas = ITEMS
	at.region = region
	var t := TextureRect.new()
	t.texture = at
	t.position = pos
	padre.add_child(t)
	return t


## Retratos de los personajes disponibles (arriba al centro).
func _crear_retratos() -> void:
	for hijo in _caja_retratos.get_children():
		hijo.queue_free()
	_retratos.clear()
	var disponibles := []
	for i in Juego.personajes.size():
		if Juego.esta_disponible(i):
			disponibles.append(i)
	var paso := 18.0 if disponibles.size() <= 10 else 14.0
	var inicio_x := (ANCHO - disponibles.size() * paso) / 2.0 - 10.0
	for n in disponibles.size():
		var i: int = disponibles[n]
		var t := TextureRect.new()
		var at := AtlasTexture.new()
		at.atlas = load("res://assets/sprites/personajes/%s.png" % Juego.personajes[i]["id"])
		at.region = Rect2(0, 0, 16, 16)
		t.texture = at
		t.position = Vector2(inicio_x + n * paso, 3)
		if paso < 18.0:
			t.scale = Vector2(0.8, 0.8)
		_caja_retratos.add_child(t)
		_retratos[i] = t
		var num := _etiqueta(Vector2(inicio_x + n * paso + paso - 7, 13), 8, 5,
			HORIZONTAL_ALIGNMENT_LEFT, _caja_retratos)
		num.text = str((i + 1) % 10) if i < 10 else ""
	_resaltar_retrato()


func _resaltar_retrato() -> void:
	for i in _retratos:
		_retratos[i].modulate.a = 1.0 if i == Juego.indice_actual else 0.35


func _al_cambiar_vida(actual: int, maxima: int) -> void:
	for hijo in _caja_corazones.get_children():
		hijo.queue_free()
	for i in maxima:
		var lleno := i < actual
		_icono(Rect2(8 if lleno else 16, 0, 8, 8), Vector2(i * 9, 0), _caja_corazones)


func _al_cambiar_mochila() -> void:
	for id in ["cura", "ctrlz"]:
		var n := int(Juego.mochila.get(id, 0))
		_pociones[id].text = "x%d" % n
		_pociones[id].get_parent().visible = n > 0
	_pociones["tecla"].visible = int(Juego.mochila.get("cura", 0)) > 0 \
		and not DisplayServer.is_touchscreen_available()


func _al_cambiar_estrellas(total: int) -> void:
	_texto_estrellas.text = "%d / %d" % [total, _total_estrellas]


func _al_cambiar_super(proporcion: float) -> void:
	_barra.size.x = 48.0 * proporcion
	_barra.color = Color("ffd166") if proporcion >= 1.0 else Color("8a7a9a")


func _al_cambiar_personaje(d: Dictionary) -> void:
	_nombre.text = d["nombre"]
	_detalle.text = "%s · Súper: %s" % [d["ataque_basico"]["nombre"], d["habilidad"]["nombre"]]
	_resaltar_retrato()


# ------------------------------------------------------------------- jefas
func mostrar_jefes(jefes: Array) -> void:
	for hijo in _caja_jefes.get_children():
		hijo.queue_free()
	_caja_jefes.visible = true
	for n in jefes.size():
		var jefe: Jefe = jefes[n]
		var x := 20.0 + n * 150.0
		var nombre := _etiqueta(Vector2(x, 148), 130, 7, HORIZONTAL_ALIGNMENT_LEFT, _caja_jefes)
		nombre.text = jefe.nombre
		var fondo := ColorRect.new()
		fondo.color = Color("1b1428")
		fondo.position = Vector2(x, 159)
		fondo.size = Vector2(130, 6)
		_caja_jefes.add_child(fondo)
		var barra := ColorRect.new()
		barra.color = jefe.color()
		barra.position = fondo.position + Vector2(1, 1)
		barra.size = Vector2(128, 4)
		_caja_jefes.add_child(barra)
		if not jefe.has_meta("barra_hud"):
			jefe.set_meta("barra_hud", true)
			jefe.vida_cambiada.connect(_actualizar_barra_jefe.bind(n))
		_barras_jefes[n] = barra


func _actualizar_barra_jefe(actual: int, maxima: int, n: int) -> void:
	var barra: ColorRect = _barras_jefes.get(n)
	if is_instance_valid(barra):
		barra.size.x = 128.0 * actual / maxima


func ocultar_jefes() -> void:
	_caja_jefes.visible = false


func mostrar_aviso(texto: String) -> void:
	_aviso.text = texto
	_aviso.modulate.a = 1.0
	var t := _aviso.create_tween()
	t.tween_interval(3.0)
	t.tween_property(_aviso, "modulate:a", 0.0, 0.8)


func mostrar_mensaje(titulo: String, detalle: String) -> void:
	_aviso.visible = false
	_mensaje.text = titulo
	_submensaje.text = detalle
	_submensaje.size.y = 30
