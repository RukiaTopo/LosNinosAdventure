extends CanvasLayer
## Botones en pantalla para jugar en celular o tablet.
## Solo aparecen si el aparato tiene pantalla táctil. Cada botón "aprieta"
## la misma acción que la tecla del teclado, así que el juego no nota la diferencia.

const ANCHO := 320.0
const ALTO := 180.0

var forzar := false  # para probar en el computador (ver tools/prueba_tactil.gd)

var _juego: Array[Node] = []   # botones durante el nivel
var _titulo: Array[Node] = []  # botones del menú de niveles
var _fin: Array[Node] = []     # botón "siguiente" al ganar un nivel
var _mundo: Array[Node] = []   # botones en el mapa, la casa de Teddy, la tienda y el castillo
var _girar: Label
var _activo := false


func _ready() -> void:
	layer = 50
	process_mode = Node.PROCESS_MODE_ALWAYS
	_activo = DisplayServer.is_touchscreen_available()

	# --- durante el nivel ---
	# Cruceta a la izquierda
	_juego.append(_boton("izquierda", "<izq>", "", Vector2(4, 134), 36))
	_juego.append(_boton("derecha", "<der>", "", Vector2(44, 134), 36))
	_juego.append(_boton("abajo", "<abajo>", "", Vector2(28, 104), 26))
	# Acciones a la derecha
	_juego.append(_boton("saltar", "<arriba>", "saltar", Vector2(280, 134), 36))
	_juego.append(_boton("atacar", "J", "atacar", Vector2(242, 142), 30))
	_juego.append(_boton("super", "K", "súper", Vector2(266, 102), 28))
	# Cambiar de personaje
	_juego.append(_boton("personaje_anterior", "Q", "", Vector2(250, 62), 22))
	_juego.append(_boton("personaje_siguiente", "E", "", Vector2(292, 62), 22))
	var cambiar := Efectos.etiqueta("cambiar", 5, Color.WHITE)
	cambiar.size = Vector2(30, 8)
	cambiar.position = Vector2(267, 85)
	cambiar.modulate.a = 0.7
	add_child(cambiar)
	_juego.append(cambiar)
	# Menú y reiniciar, pequeñitos abajo al centro
	_juego.append(_boton("menu", "<menu>", "", Vector2(136, 162), 16))
	_juego.append(_boton("reiniciar", "R", "", Vector2(168, 162), 16))
	# Poción de cura
	_juego.append(_boton("usar_pocion", "F", "poción", Vector2(226, 108), 20))

	# --- mapa y lugares (vista desde arriba) ---
	_mundo.append(_boton("arriba", "<arriba>", "", Vector2(30, 98), 28))
	_mundo.append(_boton("abajo", "<abajo>", "", Vector2(30, 148), 28))
	_mundo.append(_boton("izquierda", "<izq>", "", Vector2(4, 123), 28))
	_mundo.append(_boton("derecha", "<der>", "", Vector2(56, 123), 28))
	_mundo.append(_boton("atacar", "J", "entrar", Vector2(276, 122), 36))
	_mundo.append(_boton("super", "K", "volver", Vector2(246, 150), 24))
	_mundo.append(_boton("personaje_anterior", "Q", "", Vector2(250, 62), 22))
	_mundo.append(_boton("personaje_siguiente", "E", "", Vector2(292, 62), 22))
	_mundo.append(_boton("menu", "<menu>", "", Vector2(152, 162), 16))

	# --- menú de niveles ---
	_titulo.append(_boton("arriba", "<arriba>", "", Vector2(8, 104), 30))
	_titulo.append(_boton("abajo", "<abajo>", "", Vector2(8, 140), 30))
	_titulo.append(_boton("aceptar", "<der>", "jugar", Vector2(276, 122), 38))

	# --- nivel terminado ---
	_fin.append(_boton("aceptar", "<der>", "seguir", Vector2(276, 122), 38))
	_fin.append(_boton("menu", "<menu>", "menú", Vector2(8, 140), 30))

	_girar = Efectos.etiqueta("Gira tu celular para jugar", 9, Color("ffd23f"))
	_girar.size = Vector2(ANCHO, 14)
	_girar.position = Vector2(0, 150)
	add_child(_girar)


func _process(_delta: float) -> void:
	var activo := _activo or forzar
	var escena := get_tree().current_scene
	var nivel := get_tree().get_first_node_in_group("nivel")
	var modo := ""
	if activo and escena:
		if get_tree().get_first_node_in_group("mundo") != null:
			modo = "mundo"
		elif nivel == null:
			modo = "titulo"
		elif nivel.get("_nivel_terminado"):
			modo = "fin"
		else:
			modo = "juego"
	for b in _juego:
		b.visible = modo == "juego"
	for b in _titulo:
		b.visible = modo == "titulo"
	for b in _fin:
		b.visible = modo == "fin"
	for b in _mundo:
		b.visible = modo == "mundo"
	var tam := DisplayServer.window_get_size()
	_girar.visible = activo and tam.y > tam.x


## Crea un botón redondo que mantiene apretada `accion` mientras se toca.
func _boton(accion: String, simbolo: String, texto: String, pos: Vector2, lado: int) -> TouchScreenButton:
	var b := TouchScreenButton.new()
	b.action = accion
	var icono := simbolo.trim_prefix("<").trim_suffix(">") if simbolo.begins_with("<") else ""
	b.texture_normal = _circulo(lado, Color(1, 1, 1, 0.22), Color(1, 1, 1, 0.55), icono)
	b.texture_pressed = _circulo(lado, Color(1, 0.82, 0.25, 0.5), Color(1, 0.9, 0.5, 0.9), icono)
	b.position = pos
	b.passby_press = accion in ["izquierda", "derecha", "abajo"]  # deslizar el dedo entre flechas
	if icono == "":
		var l := Efectos.etiqueta(simbolo, int(lado * 0.45), Color.WHITE)
		l.size = Vector2(lado, lado)
		l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(l)
	if texto != "":
		var t := Efectos.etiqueta(texto, 5, Color.WHITE)
		t.size = Vector2(lado + 20, 8)
		t.position = Vector2(-10, lado - 1)
		t.modulate.a = 0.8
		b.add_child(t)
	add_child(b)
	return b


## Dibuja un círculo relleno con borde (y un ícono opcional) para usar de botón.
## Los íconos se dibujan a mano porque la letra de la versión web no trae flechas.
static func _circulo(lado: int, relleno: Color, borde: Color, icono := "") -> ImageTexture:
	var escala := 4  # se dibuja más grande para que se vea suave en pantallas grandes
	var n := lado * escala
	var img := Image.create(n, n, false, Image.FORMAT_RGBA8)
	var c := (n - 1) / 2.0
	var r := n / 2.0 - 1.0
	for y in n:
		for x in n:
			var d := Vector2(x - c, y - c).length()
			if d <= r - 2.0 * escala:
				img.set_pixel(x, y, relleno)
			elif d <= r:
				img.set_pixel(x, y, borde)
			if icono != "" and _en_icono(icono, (x - c) / r, (y - c) / r):
				img.set_pixel(x, y, Color(1, 1, 1, 0.95))
	var tex := ImageTexture.create_from_image(img)
	tex.set_size_override(Vector2i(lado, lado))
	return tex


## ¿El punto (u, v), entre -1 y 1 desde el centro del botón, cae dentro del ícono?
static func _en_icono(icono: String, u: float, v: float) -> bool:
	match icono:
		"izq":
			return _triangulo(Vector2(u, v), Vector2(-0.45, 0), Vector2(0.3, -0.42), Vector2(0.3, 0.42))
		"der":
			return _triangulo(Vector2(u, v), Vector2(0.45, 0), Vector2(-0.3, -0.42), Vector2(-0.3, 0.42))
		"arriba":
			return _triangulo(Vector2(u, v), Vector2(0, -0.45), Vector2(-0.42, 0.3), Vector2(0.42, 0.3))
		"abajo":
			return _triangulo(Vector2(u, v), Vector2(0, 0.45), Vector2(-0.42, -0.3), Vector2(0.42, -0.3))
		"menu":
			return absf(u) < 0.45 and (absf(v) < 0.08 or absf(absf(v) - 0.3) < 0.08)
	return false


static func _triangulo(p: Vector2, a: Vector2, b: Vector2, c: Vector2) -> bool:
	var d1 := (p - b).cross(a - b)
	var d2 := (p - c).cross(b - c)
	var d3 := (p - a).cross(c - a)
	var neg := d1 < 0 or d2 < 0 or d3 < 0
	var pos := d1 > 0 or d2 > 0 or d3 > 0
	return not (neg and pos)
