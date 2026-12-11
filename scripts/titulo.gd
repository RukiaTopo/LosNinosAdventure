extends Node2D
## Pantalla de título: nombre del juego, la pandilla y "Continuar / Nueva partida".
## Los niveles se eligen dentro del castillo, en el mapa.

var _opciones: Array[Label] = []
var _acciones: Array[String] = []
var _elegida := 0
var _nota: Label


func _ready() -> void:
	Juego.musica("nivel")
	var fondo := TextureRect.new()
	fondo.texture = preload("res://assets/sprites/fondo.png")
	fondo.stretch_mode = TextureRect.STRETCH_TILE
	fondo.size = Vector2(320 * 3, 180)
	add_child(fondo)
	var t := fondo.create_tween().set_loops()
	t.tween_property(fondo, "position:x", -320.0, 40.0).from(0.0)
	var sombra := ColorRect.new()
	sombra.color = Color(0.1, 0.07, 0.16, 0.45)
	sombra.size = Vector2(320, 180)
	add_child(sombra)

	var titulo := Efectos.etiqueta("Los Ñiños Adventure", 24, Color("ffd23f"))
	titulo.size = Vector2(320, 30)
	titulo.position = Vector2(0, 10)
	add_child(titulo)
	var rebote := titulo.create_tween().set_loops()
	rebote.tween_property(titulo, "position:y", 14.0, 0.8).set_trans(Tween.TRANS_SINE)
	rebote.tween_property(titulo, "position:y", 10.0, 0.8).set_trans(Tween.TRANS_SINE)

	_crear_pandilla()

	if Juego.hay_partida():
		_acciones.append("continuar")
	_acciones.append("nueva")
	for i in _acciones.size():
		var l := Efectos.etiqueta("", 9, Color.WHITE)
		l.size = Vector2(320, 12)
		l.position = Vector2(0, 108 + i * 16)
		add_child(l)
		_opciones.append(l)
	_nota = Efectos.etiqueta("", 6, Color("ff9db8"))
	_nota.size = Vector2(320, 10)
	_nota.position = Vector2(0, 110 + _acciones.size() * 16)
	add_child(_nota)
	var texto_ayuda := "Usa los botones para elegir y jugar" if DisplayServer.is_touchscreen_available() \
		else "Flechas: elegir · Enter o Espacio: aceptar"
	var ayuda := Efectos.etiqueta(texto_ayuda, 6, Color("c8bfe0"))
	ayuda.size = Vector2(320, 10)
	ayuda.position = Vector2(0, 166)
	add_child(ayuda)
	_actualizar()


func _crear_pandilla() -> void:
	var ids := []
	for i in Juego.personajes.size():
		if Juego.esta_disponible(i):
			ids.append(Juego.personajes[i]["id"])
	var paso := minf(28.0, 300.0 / ids.size())
	var inicio := 160.0 - paso * (ids.size() - 1) / 2.0
	for n in ids.size():
		var s := AnimatedSprite2D.new()
		s.sprite_frames = Jugador.animaciones(ids[n])
		s.play("correr")
		s.frame = n % 4
		s.scale = Vector2(2, 2) if ids.size() <= 10 else Vector2(1.6, 1.6)
		s.position = Vector2(inicio + n * paso, 72)
		add_child(s)
		var salto := s.create_tween().set_loops()
		salto.tween_interval(0.15 * n)
		salto.tween_property(s, "position:y", 62.0, 0.25).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		salto.tween_property(s, "position:y", 72.0, 0.25).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		salto.tween_interval(1.5 - 0.15 * n if 1.5 - 0.15 * n > 0.05 else 0.05)


func _actualizar() -> void:
	for i in _opciones.size():
		var texto := "Continuar" if _acciones[i] == "continuar" else "Nueva partida"
		_opciones[i].text = ("> " + texto + " <") if i == _elegida else texto
		_opciones[i].add_theme_color_override("font_color", Color("ffd23f") if i == _elegida else Color.WHITE)
	_nota.text = "Tu partida guardada no se borra hasta que guardes con Teddy" \
		if _acciones[_elegida] == "nueva" and Juego.hay_partida() else ""


func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("ui_up") or Input.is_action_just_pressed("arriba"):
		_elegida = posmod(_elegida - 1, _opciones.size())
		Juego.sonido("salto")
		_actualizar()
	elif Input.is_action_just_pressed("ui_down") or Input.is_action_just_pressed("abajo"):
		_elegida = posmod(_elegida + 1, _opciones.size())
		Juego.sonido("salto")
		_actualizar()
	elif Input.is_action_just_pressed("aceptar") or Input.is_action_just_pressed("saltar") \
			or Input.is_action_just_pressed("atacar"):
		Juego.sonido("estrella")
		if _acciones[_elegida] == "continuar":
			Juego.continuar_partida()
		else:
			Juego.nueva_partida()
		Juego.ir_a("mapa", "inicio")
