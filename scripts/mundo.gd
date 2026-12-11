extends Node2D
## El mundo: el mapa verde y sus lugares (casa de Teddy, tienda y castillo).
## Todos se ven desde arriba; el personaje camina y con J (ataque básico)
## entra a los lugares o habla con quien esté cerca.
##
## Cada lugar se describe en _salas(): imagen de fondo, paredes (rectángulos
## donde no se puede caminar), personajes y "zonas" (puertas, mostradores...).

const ITEMS := preload("res://assets/sprites/items.png")
const OBJETOS := preload("res://assets/sprites/mundo/objetos.png")
const ARBOLES := [Vector2(14, 30), Vector2(36, 20), Vector2(78, 34), Vector2(96, 52), Vector2(226, 36),
	Vector2(250, 24), Vector2(284, 28), Vector2(308, 46), Vector2(10, 70), Vector2(306, 84),
	Vector2(112, 92), Vector2(210, 92), Vector2(300, 120), Vector2(108, 160), Vector2(216, 160),
	Vector2(300, 168), Vector2(252, 150)]
const PUERTAS_X := [80, 160, 240]  # puertas de los niveles en el castillo

var _sala: Dictionary
var _jugador: Caminante
var _menu: MenuLista
var _abierto_por := ""  # "teddy", "gringo", "xelox" o "pausa"
var _npcs := {}
var _bloqueo := 2
var _saliendo := false
var _aviso: Label
var _monedero: Label
var _sin_guardar: Label
var _pociones: Label
var _nombre: Label


func _salas() -> Dictionary:
	var bordes := [Rect2(-16, -16, 352, 16), Rect2(-16, 180, 352, 16),
		Rect2(-16, 0, 16, 180), Rect2(320, 0, 16, 180)]
	var paredes_mapa := bordes + [
		Rect2(104, 0, 112, 64),   # castillo
		Rect2(36, 64, 51, 40),    # casita de Teddy
		Rect2(84, 102, 13, 8),    # platito
		Rect2(98, 98, 12, 8),     # Teddy
		Rect2(228, 56, 68, 48),   # tienda
		Rect2(16, 140, 76, 30),   # laguna
	]
	for a in ARBOLES:
		paredes_mapa.append(Rect2(a.x - 9, a.y - 12, 18, 20))
	var zonas_castillo := []
	for i in Juego.NIVELES.size():
		zonas_castillo.append({"rect": Rect2(PUERTAS_X[i] - 20, 102, 40, 18), "accion": "nivel", "nivel": i})
	zonas_castillo.append({"rect": Rect2(136, 170, 48, 12), "accion": "salir"})
	return {
		"mapa": {
			"nombre": "El Mapa", "fondo": "mapa", "musica": "mapa",
			"paredes": paredes_mapa,
			"npcs": {"teddy": Vector2(104, 106)},
			"zonas": [
				{"rect": Rect2(142, 62, 36, 18), "accion": "ir", "destino": "castillo", "texto": "entrar al Castillo"},
				{"rect": Rect2(44, 102, 34, 16), "accion": "ir", "destino": "casa", "texto": "entrar a la Casa de Teddy"},
				{"rect": Rect2(245, 102, 34, 16), "accion": "ir", "destino": "tienda", "texto": "entrar a la Tienda"},
			],
			"puntos": {"inicio": Vector2(160, 124), "casa": Vector2(61, 116), "tienda": Vector2(262, 116),
				"castillo": Vector2(160, 80)},
			"letreros": [["Casa de Teddy", Vector2(61, 58), 6], ["TIENDA", Vector2(262, 50), 5]],
		},
		"casa": {
			"nombre": "Casa de Teddy", "fondo": "casa_teddy", "musica": "hogar",
			"paredes": bordes + [Rect2(0, 0, 320, 70), Rect2(222, 90, 76, 46), Rect2(32, 112, 48, 16)],
			"npcs": {"teddy": Vector2(260, 114)},
			"zonas": [
				{"rect": Rect2(190, 80, 130, 72), "accion": "teddy", "texto": "hablar con Teddy"},
				{"rect": Rect2(136, 170, 48, 12), "accion": "salir"},
			],
			"puntos": {"inicio": Vector2(160, 158)},
			"letreros": [],
		},
		"tienda": {
			"nombre": "Tienda de Gringo y Xelox", "fondo": "tienda", "musica": "hogar",
			"paredes": bordes + [Rect2(0, 0, 320, 72), Rect2(58, 70, 206, 30),
				Rect2(2, 126, 24, 40), Rect2(284, 126, 24, 40)],
			"npcs": {"gringo": Vector2(128, 72), "xelox": Vector2(192, 72)},
			"zonas": [
				{"rect": Rect2(92, 100, 68, 24), "accion": "vendedor", "id": "gringo", "texto": "comprarle pociones a Gringo"},
				{"rect": Rect2(160, 100, 68, 24), "accion": "vendedor", "id": "xelox", "texto": "comprarle mejoras a Xelox"},
				{"rect": Rect2(136, 170, 48, 12), "accion": "salir"},
			],
			"puntos": {"inicio": Vector2(160, 158)},
			"letreros": [["POCIONES", Vector2(126, 85), 6], ["MEJORAS", Vector2(194, 85), 6]],
		},
		"castillo": {
			"nombre": "Castillo", "fondo": "castillo", "musica": "castillo",
			"paredes": bordes + [Rect2(0, 0, 320, 104)],
			"npcs": {},
			"zonas": zonas_castillo,
			"puntos": {"inicio": Vector2(160, 158), "puerta0": Vector2(80, 124), "puerta1": Vector2(160, 124),
				"puerta2": Vector2(240, 124)},
			"letreros": [],
		},
	}


func _ready() -> void:
	add_to_group("mundo")
	var salas := _salas()
	if not salas.has(Juego.lugar):
		Juego.lugar = "mapa"
	_sala = salas[Juego.lugar]

	var fondo := Sprite2D.new()
	fondo.texture = load("res://assets/sprites/mundo/%s.png" % _sala["fondo"])
	fondo.centered = false
	add_child(fondo)

	var muros := StaticBody2D.new()
	muros.collision_layer = 1
	add_child(muros)
	for r: Rect2 in _sala["paredes"]:
		var forma := CollisionShape2D.new()
		var rect := RectangleShape2D.new()
		rect.size = r.size
		forma.shape = rect
		forma.position = r.get_center()
		muros.add_child(forma)

	for l in _sala["letreros"]:
		var e := Efectos.etiqueta(l[0], l[2], Color.WHITE)
		e.size = Vector2(90, 10)
		e.position = l[1] - Vector2(45, 4)
		add_child(e)

	for id in _sala["npcs"]:
		_npcs[id] = _crear_npc(id, _sala["npcs"][id])

	if Juego.lugar == "castillo":
		_decorar_castillo()

	_jugador = Caminante.new()
	var puntos: Dictionary = _sala["puntos"]
	_jugador.position = puntos.get(Juego.entrada, puntos["inicio"])
	add_child(_jugador)

	_crear_hud()
	Juego.musica(_sala["musica"])
	if Juego.lugar == "mapa":
		_ladrar_de_vez_en_cuando()


func _crear_npc(id: String, pies: Vector2) -> AnimatedSprite2D:
	var s := AnimatedSprite2D.new()
	s.sprite_frames = Jugador.animaciones(id)
	s.play("quieto")
	s.offset = Vector2(0, -8)
	s.position = pies
	if id == "xelox" or (id == "teddy" and Juego.lugar == "casa"):
		s.flip_h = true
	add_child(s)
	# respira / mueve la colita
	var t := s.create_tween().set_loops()
	t.tween_property(s, "scale", Vector2(1.06, 0.92), 0.45).set_trans(Tween.TRANS_SINE)
	t.tween_property(s, "scale", Vector2.ONE, 0.45).set_trans(Tween.TRANS_SINE)
	return s


func _decorar_castillo() -> void:
	for i in Juego.NIVELES.size():
		var x: float = PUERTAS_X[i]
		var abierto := Juego.nivel_disponible(i)
		var hecho := i in Juego.niveles_completados
		var l := Efectos.etiqueta("Nivel %d%s" % [i + 1, " (listo)" if hecho else ""], 6,
			Color("7ff08a") if hecho else (Color.WHITE if abierto else Color("8a7a9a")))
		l.size = Vector2(70, 10)
		l.position = Vector2(x - 35, 101)
		add_child(l)
		if not abierto:
			var reja := Sprite2D.new()
			reja.texture = preload("res://assets/sprites/mundo/reja.png")
			reja.centered = false
			reja.position = Vector2(x - 18, 50)
			add_child(reja)
	for x in [24.0, 296.0]:  # llamas de las antorchas
		var p := CPUParticles2D.new()
		p.position = Vector2(x, 40)
		p.amount = 14
		p.lifetime = 0.5
		p.direction = Vector2.UP
		p.spread = 25.0
		p.gravity = Vector2(0, -40)
		p.initial_velocity_min = 8.0
		p.initial_velocity_max = 16.0
		p.scale_amount_min = 1.5
		p.scale_amount_max = 2.5
		var g := Gradient.new()
		g.set_color(0, Color("ffd23f"))
		g.set_color(1, Color(1, 0.3, 0.1, 0))
		p.color_ramp = g
		add_child(p)


func _ladrar_de_vez_en_cuando() -> void:
	while is_inside_tree():
		await get_tree().create_timer(5.0 + randf() * 4.0).timeout
		if is_inside_tree() and _npcs.has("teddy") and not _menu.abierto:
			Efectos.texto_flotante(self, _npcs["teddy"].position + Vector2(0, -20), "¡Guau!", Color.WHITE, 6)


# --------------------------------------------------------------------- HUD
func _crear_hud() -> void:
	var hud := CanvasLayer.new()
	hud.layer = 10
	add_child(hud)
	var estrella := TextureRect.new()
	var at := AtlasTexture.new()
	at.atlas = ITEMS
	at.region = Rect2(0, 0, 8, 8)
	estrella.texture = at
	estrella.position = Vector2(6, 5)
	hud.add_child(estrella)
	_monedero = _etiqueta(hud, Vector2(16, 3), 60, 7, HORIZONTAL_ALIGNMENT_LEFT)
	_pociones = _etiqueta(hud, Vector2(6, 13), 120, 6, HORIZONTAL_ALIGNMENT_LEFT)
	_sin_guardar = _etiqueta(hud, Vector2(6, 22), 140, 5, HORIZONTAL_ALIGNMENT_LEFT)
	_sin_guardar.add_theme_color_override("font_color", Color("ff9db8"))
	var lugar := _etiqueta(hud, Vector2(0, 2), 320, 8, HORIZONTAL_ALIGNMENT_CENTER)
	lugar.text = _sala["nombre"]
	lugar.add_theme_color_override("font_color", Color("ffd23f"))
	_nombre = _etiqueta(hud, Vector2(250, 3), 64, 7, HORIZONTAL_ALIGNMENT_RIGHT)
	var cambiar := _etiqueta(hud, Vector2(230, 13), 84, 5, HORIZONTAL_ALIGNMENT_RIGHT)
	cambiar.text = "Q / E: cambiar personaje"
	cambiar.modulate.a = 0.8
	_aviso = _etiqueta(hud, Vector2(0, 150), 320, 7, HORIZONTAL_ALIGNMENT_CENTER)
	var ayuda := _etiqueta(hud, Vector2(0, 170), 320, 5, HORIZONTAL_ALIGNMENT_CENTER)
	ayuda.text = "Flechas o WASD: caminar · J: entrar / hablar · Q/E: personaje · Esc: %s" \
		% ("pausa" if Juego.lugar == "mapa" else "salir")
	ayuda.modulate.a = 0.75
	ayuda.visible = not DisplayServer.is_touchscreen_available()

	_menu = MenuLista.new()
	hud.add_child(_menu)
	_menu.elegida.connect(_al_elegir)
	_menu.cerrado.connect(_al_cerrar_menu)

	var negro := ColorRect.new()  # aparece desde negro
	negro.color = Color.BLACK
	negro.size = Vector2(320, 180)
	negro.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.add_child(negro)
	negro.create_tween().tween_property(negro, "modulate:a", 0.0, 0.3)

	Juego.monedero_cambiado.connect(func(_t): _actualizar_hud())
	Juego.mochila_cambiada.connect(_actualizar_hud)
	Juego.personaje_cambiado.connect(func(_d): _actualizar_hud())
	_actualizar_hud()


func _etiqueta(padre: Node, pos: Vector2, ancho: float, tam: int, alineacion) -> Label:
	var l := Efectos.etiqueta("", tam, Color.WHITE)
	l.horizontal_alignment = alineacion
	l.position = pos
	l.size = Vector2(ancho, tam + 4)
	padre.add_child(l)
	return l


func _actualizar_hud() -> void:
	_monedero.text = str(Juego.monedero)
	var partes := []
	if int(Juego.mochila.get("cura", 0)) > 0:
		partes.append("Cura x%d" % Juego.mochila["cura"])
	if int(Juego.mochila.get("ctrlz", 0)) > 0:
		partes.append("Ctrl+Z x%d" % Juego.mochila["ctrlz"])
	_pociones.text = "  ".join(partes)
	_sin_guardar.text = "Partida sin guardar" if Juego.sin_guardar else ""
	_nombre.text = Juego.personaje_actual()["nombre"]


# ----------------------------------------------------------- interacción
func zona_actual() -> Dictionary:
	if _jugador == null:
		return {}
	for z in _sala["zonas"]:
		if z["rect"].has_point(_jugador.pies()):
			return z
	return {}


func _process(_delta: float) -> void:
	_jugador.bloqueado = _menu.abierto or _saliendo
	if _bloqueo > 0:
		_bloqueo -= 1
		return
	if _menu.abierto or _saliendo:
		_aviso.text = ""
		return
	var z := zona_actual()
	_aviso.text = _texto_zona(z)
	if z.get("accion", "") == "salir":
		_ir("mapa", Juego.lugar)
		return
	if not z.is_empty() and (Input.is_action_just_pressed("atacar") or Input.is_action_just_pressed("aceptar")):
		_usar(z)
	elif Input.is_action_just_pressed("menu") or (Juego.lugar != "mapa" and Input.is_action_just_pressed("super")):
		if Juego.lugar == "mapa":
			_abrir_pausa()
		else:
			_ir("mapa", Juego.lugar)


func _texto_zona(z: Dictionary) -> String:
	match z.get("accion", ""):
		"ir", "teddy", "vendedor":
			return "J: " + z["texto"]
		"nivel":
			var i: int = z["nivel"]
			if Juego.nivel_disponible(i):
				return "J: jugar %s" % Juego.NIVELES[i]["nombre"]
			return "Bloqueado: primero vence a los jefes del nivel anterior"
	return ""


func _usar(z: Dictionary) -> void:
	match z["accion"]:
		"ir":
			_ir(z["destino"], "inicio")
		"teddy":
			_abrir_teddy()
		"vendedor":
			_abrir_tienda(z["id"])
		"nivel":
			if Juego.nivel_disponible(z["nivel"]):
				_saliendo = true
				Juego.sonido("puerta")
				Juego.jugar_nivel(z["nivel"])
			else:
				Juego.sonido("golpe")


func _ir(lugar: String, desde: String) -> void:
	if _saliendo:
		return
	_saliendo = true
	Juego.sonido("puerta")
	Juego.ir_a(lugar, desde)


# ------------------------------------------------------------------ menús
func _abrir_teddy() -> void:
	_abierto_por = "teddy"
	Juego.sonido("ladrido")
	var cabecera := "Teddy: ¡Guau! ¿Guardamos tu aventura?"
	if Juego.sin_guardar:
		cabecera += " (Tienes cosas sin guardar)"
	_menu.abrir("Casa de Teddy", cabecera, _opciones_teddy())


func _opciones_teddy() -> Array:
	return [
		{"texto": "Guardar partida", "detalle": "Guarda personajes, niveles, estrellas, pociones y mejoras."},
		{"texto": "Acariciar a Teddy", "detalle": "A Teddy le encanta que le hagan cariño."},
		{"texto": "Salir", "detalle": ""},
	]


func _abrir_tienda(vendedor: String) -> void:
	_abierto_por = vendedor
	var v: Dictionary = Juego.tienda["vendedores"][vendedor]
	var frase: String = v["frases"][randi() % v["frases"].size()]
	Juego.sonido("control")
	_menu.abrir(v["titulo"], "%s: %s" % [v["nombre"], frase], _opciones_tienda(vendedor), true)


func _opciones_tienda(vendedor: String) -> Array:
	var lista := []
	for o in Juego.objetos_de(vendedor):
		var op := {"texto": o["nombre"], "icono": o["icono"], "id": o["id"]}
		var p := Juego.precio(o)
		if o["tipo"] == "pocion":
			op["detalle"] = "%s (Tienes %d de %d)" % [o["descripcion"], int(Juego.mochila.get(o["id"], 0)), o["maximo"]]
		else:
			var n := Juego.nivel_mejora(o["id"])
			if o["precios"].size() > 1:
				op["texto"] += " " + ["I", "II", "III"][mini(n, 2)] if p >= 0 else " II"
			op["detalle"] = o["descripcion"]
		if p >= 0:
			op["precio"] = p
		else:
			op["marca"] = "MÁXIMO" if o["tipo"] == "pocion" else "LISTO"
			op["apagada"] = true
		lista.append(op)
	lista.append({"texto": "Salir", "detalle": ""})
	return lista


func _abrir_pausa() -> void:
	_abierto_por = "pausa"
	var cabecera := "¡Tienes cosas sin guardar! Guárdalas con Teddy." if Juego.sin_guardar \
		else "Tu partida está guardada."
	_menu.abrir("Pausa", cabecera, [
		{"texto": "Seguir jugando", "detalle": ""},
		{"texto": "Volver al título", "detalle": "Lo que no guardaste con Teddy se pierde." if Juego.sin_guardar else ""},
	])


func _al_elegir(i: int) -> void:
	match _abierto_por:
		"teddy":
			if i == 0:
				Juego.guardar_partida()
				Juego.sonido("guardar")
				_menu.actualizar(_opciones_teddy(), "Teddy: ¡Guau guau! Partida guardada. Yo la cuido.")
				_actualizar_hud()
			elif i == 1:
				Juego.sonido("ladrido")
				var frases := ["Teddy mueve la colita feliz.", "Teddy se pone panza arriba.",
					"Teddy: ¡Más, más! ¡Guau!", "Teddy te da un besito."]
				_menu.actualizar(_opciones_teddy(), frases[randi() % frases.size()])
				var t: Node2D = _npcs["teddy"]
				Efectos.polvo(self, t.position + Vector2(0, -8), Color("ff7fb0"), 12)
				Efectos.texto_flotante(self, t.position + Vector2(0, -22), "<3", Color("ff7fb0"), 8)
			else:
				_menu.cerrar()
		"gringo", "xelox":
			var opciones := _opciones_tienda(_abierto_por)
			if i >= opciones.size() - 1:
				_menu.cerrar()
				return
			var v: Dictionary = Juego.tienda["vendedores"][_abierto_por]
			var error := Juego.comprar(opciones[i]["id"])
			if error == "":
				Juego.sonido("comprar")
				var gracias := ["¡Gracias por tu compra!", "¡Buena elección!", "¡Compilado y entregado!"]
				_menu.actualizar(_opciones_tienda(_abierto_por),
					"%s: %s" % [v["nombre"], gracias[randi() % gracias.size()]])
			else:
				Juego.sonido("golpe")
				_menu.actualizar(_opciones_tienda(_abierto_por), "%s: %s" % [v["nombre"], error])
			_actualizar_hud()
		"pausa":
			if i == 0:
				_menu.cerrar()
			else:
				_menu.cerrar()
				Juego.ir_al_titulo()


func _al_cerrar_menu() -> void:
	_abierto_por = ""
	_bloqueo = 3  # que el mismo botón que cerró no abra otra cosa
	_actualizar_hud()
