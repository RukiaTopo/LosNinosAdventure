class_name Hud
extends CanvasLayer
## Interfaz en pantalla: vida, estrellas, personaje actual, carga del súper
## y retratos de la pandilla.

const ITEMS := preload("res://assets/sprites/items.png")
const ANCHO := 320.0

var _jugador: Jugador
var _total_estrellas := 0
var _caja_corazones: Control
var _texto_estrellas: Label
var _nombre: Label
var _detalle: Label
var _barra: ColorRect
var _retratos: Array[TextureRect] = []
var _mensaje: Label
var _submensaje: Label


func iniciar(jugador: Jugador, total_estrellas: int) -> void:
	layer = 10
	_jugador = jugador
	_total_estrellas = total_estrellas

	_caja_corazones = Control.new()
	_caja_corazones.position = Vector2(6, 5)
	add_child(_caja_corazones)

	_icono(Rect2(0, 0, 8, 8), Vector2(6, 15))
	_texto_estrellas = _etiqueta(Vector2(16, 13), 60, 7)

	# Retratos de la pandilla (arriba al centro)
	var inicio_x := (ANCHO - 6 * 18) / 2.0
	for i in Juego.personajes.size():
		var t := TextureRect.new()
		var at := AtlasTexture.new()
		at.atlas = load("res://assets/sprites/personajes/%s.png" % Juego.personajes[i]["id"])
		at.region = Rect2(0, 0, 16, 16)
		t.texture = at
		t.position = Vector2(inicio_x + i * 18, 3)
		add_child(t)
		_retratos.append(t)
		var n := _etiqueta(Vector2(inicio_x + i * 18 + 11, 13), 8, 5)
		n.text = str(i + 1)

	# Personaje actual (arriba a la derecha)
	_nombre = _etiqueta(Vector2(ANCHO - 106, 2), 100, 8, HORIZONTAL_ALIGNMENT_RIGHT)
	_detalle = _etiqueta(Vector2(ANCHO - 156, 13), 150, 5, HORIZONTAL_ALIGNMENT_RIGHT)
	var fondo_barra := ColorRect.new()
	fondo_barra.color = Color("1b1428")
	fondo_barra.position = Vector2(ANCHO - 56, 22)
	fondo_barra.size = Vector2(50, 4)
	add_child(fondo_barra)
	_barra = ColorRect.new()
	_barra.position = fondo_barra.position + Vector2(1, 1)
	_barra.size = Vector2(48, 2)
	add_child(_barra)

	var ayuda := _etiqueta(Vector2(0, 170), ANCHO, 5, HORIZONTAL_ALIGNMENT_CENTER)
	ayuda.text = "A/D mover · Espacio saltar · J atacar · K súper · Q/E o 1-6 cambiar · R reiniciar"
	ayuda.modulate.a = 0.75

	_mensaje = _etiqueta(Vector2(0, 64), ANCHO, 16, HORIZONTAL_ALIGNMENT_CENTER)
	_submensaje = _etiqueta(Vector2(0, 88), ANCHO, 7, HORIZONTAL_ALIGNMENT_CENTER)

	jugador.vida_cambiada.connect(_al_cambiar_vida)
	jugador.super_cambiado.connect(_al_cambiar_super)
	Juego.estrellas_cambiadas.connect(_al_cambiar_estrellas)
	Juego.personaje_cambiado.connect(_al_cambiar_personaje)
	_al_cambiar_vida(jugador.vida, jugador.vida_maxima)
	_al_cambiar_super(1.0)
	_al_cambiar_estrellas(Juego.estrellas)
	_al_cambiar_personaje(Juego.personaje_actual())


func _etiqueta(pos: Vector2, ancho: float, tamano: int,
		alineacion := HORIZONTAL_ALIGNMENT_LEFT) -> Label:
	var l := Efectos.etiqueta("", tamano, Color.WHITE)
	l.horizontal_alignment = alineacion
	l.position = pos
	l.size = Vector2(ancho, tamano + 4)
	add_child(l)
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


func _al_cambiar_vida(actual: int, maxima: int) -> void:
	for hijo in _caja_corazones.get_children():
		hijo.queue_free()
	for i in maxima:
		var lleno := i < actual
		_icono(Rect2(8 if lleno else 16, 0, 8, 8), Vector2(i * 9, 0), _caja_corazones)


func _al_cambiar_estrellas(total: int) -> void:
	_texto_estrellas.text = "%d / %d" % [total, _total_estrellas]


func _al_cambiar_super(proporcion: float) -> void:
	_barra.size.x = 48.0 * proporcion
	_barra.color = Color("ffd166") if proporcion >= 1.0 else Color("8a7a9a")


func _al_cambiar_personaje(d: Dictionary) -> void:
	_nombre.text = d["nombre"]
	_detalle.text = "%s · Súper: %s" % [d["ataque_basico"]["nombre"], d["habilidad"]["nombre"]]
	for i in _retratos.size():
		_retratos[i].modulate.a = 1.0 if i == Juego.indice_actual else 0.35


func mostrar_mensaje(titulo: String, detalle: String) -> void:
	_mensaje.text = titulo
	_submensaje.text = detalle
	_submensaje.size.y = 30
