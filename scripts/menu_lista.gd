class_name MenuLista
extends Control
## Ventanita con una lista de opciones (casa de Teddy, tienda, pausa).
## Arriba/abajo para elegir, J o Enter para aceptar, K o Esc para cerrar.
##
## Cada opción es un diccionario:
##   {"texto": "...", "detalle": "...", "icono": 0, "precio": 5, "marca": "LISTO", "apagada": false}

signal elegida(indice: int)
signal cerrado

const ANCHO := 236.0
const ALTO_FILA := 11.0
const OBJETOS := preload("res://assets/sprites/mundo/objetos.png")
const ITEMS := preload("res://assets/sprites/items.png")

var abierto := false
var _opciones: Array = []
var _elegida := 0
var _cuadro_apertura := -1  # el mismo toque que abrió el menú no debe elegir nada
var _panel: ColorRect
var _titulo: Label
var _cabecera: Label
var _filas: Control
var _detalle: Label
var _monedero: Label


func _ready() -> void:
	visible = false
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var borde := ColorRect.new()
	borde.color = Color("1b1428")
	add_child(borde)
	_panel = ColorRect.new()
	_panel.color = Color("2e2448")
	borde.add_child(_panel)
	_titulo = Efectos.etiqueta("", 9, Color("ffd23f"))
	_panel.add_child(_titulo)
	_cabecera = Efectos.etiqueta("", 6, Color("c8f0ff"))
	_cabecera.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_panel.add_child(_cabecera)
	_filas = Control.new()
	_panel.add_child(_filas)
	_detalle = Efectos.etiqueta("", 6, Color("e8e0ff"))
	_detalle.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_detalle.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_panel.add_child(_detalle)
	_monedero = Efectos.etiqueta("", 7, Color("ffd23f"))
	_monedero.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_panel.add_child(_monedero)


## Abre el menú. `mostrar_monedero` agrega "Tus estrellas: N" arriba a la derecha.
func abrir(titulo: String, cabecera: String, opciones: Array, mostrar_monedero := false) -> void:
	abierto = true
	visible = true
	_elegida = 0
	_cuadro_apertura = Engine.get_process_frames()
	_titulo.text = titulo
	_cabecera.text = cabecera
	_monedero.visible = mostrar_monedero
	actualizar(opciones)


func actualizar(opciones: Array, cabecera := "") -> void:
	_opciones = opciones
	_elegida = clampi(_elegida, 0, maxi(0, opciones.size() - 1))
	if cabecera != "":
		_cabecera.text = cabecera
	_monedero.text = "Tus estrellas: %d" % Juego.monedero
	_armar()


func cerrar() -> void:
	abierto = false
	visible = false
	cerrado.emit()


func _armar() -> void:
	var alto_cabecera := 18.0 if _cabecera.text.length() > 52 else 10.0
	var alto := 16.0 + alto_cabecera + _opciones.size() * ALTO_FILA + 26.0
	var borde: ColorRect = _panel.get_parent()
	borde.size = Vector2(ANCHO + 2, alto + 2)
	borde.position = Vector2((320.0 - ANCHO) / 2.0 - 1, maxf(4.0, (180.0 - alto) / 2.0 - 6.0))
	_panel.position = Vector2(1, 1)
	_panel.size = Vector2(ANCHO, alto)
	_titulo.position = Vector2(0, 2)
	_titulo.size = Vector2(ANCHO, 12)
	_monedero.position = Vector2(ANCHO - 96, 4)
	_monedero.size = Vector2(90, 10)
	if _monedero.visible:
		_titulo.position.x = -40
	_cabecera.position = Vector2(8, 14)
	_cabecera.size = Vector2(ANCHO - 16, alto_cabecera)
	_filas.position = Vector2(8, 16 + alto_cabecera)
	for h in _filas.get_children():
		h.queue_free()
	for i in _opciones.size():
		var o: Dictionary = _opciones[i]
		var fila := Control.new()
		fila.position = Vector2(0, i * ALTO_FILA)
		_filas.add_child(fila)
		if i == _elegida:
			var marca := ColorRect.new()
			marca.color = Color(1, 0.82, 0.25, 0.25)
			marca.size = Vector2(ANCHO - 16, ALTO_FILA - 1)
			fila.add_child(marca)
		var x := 2.0
		if o.has("icono"):
			var t := TextureRect.new()
			var at := AtlasTexture.new()
			at.atlas = OBJETOS
			at.region = Rect2(int(o["icono"]) * 16, 0, 16, 16)
			t.texture = at
			t.scale = Vector2(0.625, 0.625)
			t.position = Vector2(x, 0)
			fila.add_child(t)
			x += 12.0
		var color := Color("8a7a9a") if o.get("apagada", false) else \
			(Color("ffd23f") if i == _elegida else Color.WHITE)
		var texto := Efectos.etiqueta(("> " if i == _elegida else "") + o["texto"], 7, color)
		texto.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		texto.position = Vector2(x, -1)
		texto.size = Vector2(150, ALTO_FILA)
		fila.add_child(texto)
		if o.has("marca"):
			var m := Efectos.etiqueta(o["marca"], 6, Color("7ff08a"))
			m.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
			m.position = Vector2(ANCHO - 76, 0)
			m.size = Vector2(56, ALTO_FILA)
			fila.add_child(m)
		elif o.has("precio"):
			var p := Efectos.etiqueta(str(o["precio"]), 7,
				Color("ffd23f") if Juego.monedero >= int(o["precio"]) else Color("ff7f7f"))
			p.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
			p.position = Vector2(ANCHO - 86, -1)
			p.size = Vector2(56, ALTO_FILA)
			fila.add_child(p)
			var estrella := TextureRect.new()
			var at2 := AtlasTexture.new()
			at2.atlas = ITEMS
			at2.region = Rect2(0, 0, 8, 8)
			estrella.texture = at2
			estrella.position = Vector2(ANCHO - 28, 1)
			fila.add_child(estrella)
	_detalle.position = Vector2(8, 18 + alto_cabecera + _opciones.size() * ALTO_FILA)
	_detalle.size = Vector2(ANCHO - 16, 22)
	_detalle.text = _opciones[_elegida].get("detalle", "") if not _opciones.is_empty() else ""


func _process(_delta: float) -> void:
	if not abierto:
		return
	if Engine.get_process_frames() == _cuadro_apertura:
		return
	if Input.is_action_just_pressed("arriba") or Input.is_action_just_pressed("ui_up"):
		_elegida = posmod(_elegida - 1, _opciones.size())
		Juego.sonido("salto")
		_armar()
	elif Input.is_action_just_pressed("abajo") or Input.is_action_just_pressed("ui_down"):
		_elegida = posmod(_elegida + 1, _opciones.size())
		Juego.sonido("salto")
		_armar()
	elif Input.is_action_just_pressed("atacar") or Input.is_action_just_pressed("aceptar"):
		elegida.emit(_elegida)
	elif Input.is_action_just_pressed("super") or Input.is_action_just_pressed("menu"):
		cerrar()
