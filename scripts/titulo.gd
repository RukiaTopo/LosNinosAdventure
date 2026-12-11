extends Node2D
## Pantalla de título: nombre del juego, la pandilla y el menú de niveles.

var _opciones: Array[Label] = []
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

	for i in Juego.NIVELES.size():
		var l := Efectos.etiqueta("", 9, Color.WHITE)
		l.size = Vector2(320, 12)
		l.position = Vector2(0, 104 + i * 14)
		add_child(l)
		_opciones.append(l)
	_nota = Efectos.etiqueta("", 6, Color("ff9db8"))
	_nota.size = Vector2(320, 10)
	_nota.position = Vector2(0, 104 + Juego.NIVELES.size() * 14 + 2)
	add_child(_nota)
	var texto_ayuda := "Usa los botones para elegir nivel y jugar" if DisplayServer.is_touchscreen_available() \
		else "Flechas: elegir nivel · Enter o Espacio: jugar"
	var ayuda := Efectos.etiqueta(texto_ayuda, 6, Color("c8bfe0"))
	ayuda.size = Vector2(320, 10)
	ayuda.position = Vector2(0, 166)
	add_child(ayuda)

	# Empieza en el primer nivel que falte por completar
	for i in Juego.NIVELES.size():
		if Juego.nivel_disponible(i):
			_elegida = i
			if not i in Juego.niveles_completados:
				break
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
		var nombre: String = Juego.NIVELES[i]["nombre"]
		var abierto := Juego.nivel_disponible(i)
		var hecho := i in Juego.niveles_completados
		var texto := nombre + ("  (¡listo!)" if hecho else "") if abierto else "Bloqueado: " + nombre
		_opciones[i].text = ("> " + texto + " <") if i == _elegida else texto
		var color := Color("ffd23f") if i == _elegida else Color.WHITE
		if not abierto:
			color = Color("8a7a9a")
		_opciones[i].add_theme_color_override("font_color", color)
	_nota.text = "" if Juego.nivel_disponible(_elegida) \
		else "Primero vence a los jefes del nivel anterior"


func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("ui_up"):
		_elegida = posmod(_elegida - 1, _opciones.size())
		Juego.sonido("salto")
		_actualizar()
	elif Input.is_action_just_pressed("ui_down"):
		_elegida = posmod(_elegida + 1, _opciones.size())
		Juego.sonido("salto")
		_actualizar()
	elif Input.is_action_just_pressed("aceptar") or Input.is_action_just_pressed("saltar") \
			or Input.is_action_just_pressed("atacar"):
		if Juego.nivel_disponible(_elegida):
			Juego.sonido("estrella")
			Juego.jugar_nivel(_elegida)
		else:
			Juego.sonido("golpe")
