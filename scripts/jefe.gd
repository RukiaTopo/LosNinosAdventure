class_name Jefe
extends CharacterBody2D
## Jefes de nivel. Usan el sprite del personaje al doble de tamaño.
## - Clau: salta hacia el jugador y lanza una lluvia de comida desde el aire.
## - Mariel: dispara código binario; a veces le da flojera y se duerme
##   (mientras duerme recibe el doble de daño).

signal vida_cambiada(actual: int, maxima: int)
signal derrotada(jefe: Jefe)

const GRAVEDAD := 760.0
const FRASES := {
	"clau": ["¡A comer!", "¡Esto es por la Blanca!", "¡Hora de la vacuna!",
		"¡Tirada de iniciativa!"],
	"mariel": ["¿Y si nada existe?", "Pienso, luego... zzz", "Qué flojera pelear",
		"En mi PC sí compila", "¿La jefa soy yo o eres tú?"],
	"benjis": ["¿Una partidita de Catán?", "Esto te va a doler... ¡pero te hará bien!",
		"Relaja los hombros", "Signos vitales: estables", "Tienes una contractura aquí"],
	"nati": ["¡Headshot!", "¿Sabías que el trigo...?", "¡Cinco estrellas de búsqueda!",
		"Esto lo cosecho yo", "¡Respawneando!"],
	"anita": ["¡Saranghae!", "Esto no cuadra...", "Te voy a cobrar el IVA",
		"¡Como en el episodio 16!", "¡Fighting!", "Boleta o factura?"],
	"caro": ["¡Modo difícil activado!", "El manga es mejor", "¡Hemograma completo!",
		"¡Combo x10!", "Esto lo vi en un anime"],
	"maikol": ["¿Lo quiere agrandado?", "¡Pedido listo!", "¿Con papas y bebida?",
		"Salgo de turno a las once", "Muestra tomada... ¡de papas!"],
}
## Tamaño de la colisión, desplazamiento y color de la barra de vida de cada jefe.
const CONFIG := {
	"clau": {"forma": Vector2(22, 26), "desfase": Vector2(0, 3), "color": "ff5d8f"},
	"mariel": {"forma": Vector2(22, 26), "desfase": Vector2(0, 3), "color": "3fbf6f"},
	"benjis": {"forma": Vector2(26, 18), "desfase": Vector2(0, 7), "color": "c8a27a"},
	"nati": {"forma": Vector2(22, 26), "desfase": Vector2(0, 3), "color": "e8b45a"},
	"anita": {"forma": Vector2(24, 24), "desfase": Vector2(0, 4), "color": "ff7fb0"},
	"caro": {"forma": Vector2(18, 22), "desfase": Vector2(0, 5), "color": "ecd08a"},
	"maikol": {"forma": Vector2(20, 22), "desfase": Vector2(0, 5), "color": "e8384f"},
}
const ENOJO := {
	"clau": "¡Ahora sí me enojé!",
	"mariel": "Ok, ahora es personal.",
	"benjis": "¡Se acabó el masaje gratis!",
	"nati": "¡Nivel de búsqueda: 5 estrellas!",
	"anita": "¡Esto no cuadra para nada!",
	"caro": "¡Fase 2 del jefe final!",
	"maikol": "¡Ahora sí, hora punta!",
}

var id := "clau"
var nombre := "Clau"
var vida_maxima := 18
var vida := 18
var activa := false
var derrotada_ya := false

var _sprite: AnimatedSprite2D
var _zona: Area2D
var _inicio := Vector2.ZERO
var _reloj := 1.5
var _invulnerable := 0.0
var _congelada := 0.0
var _durmiendo := 0.0
var _enojada := false
var _en_el_aire := false
var _ya_lanzo := false
# Benjis
var _preparando := 0.0
var _carrera := 0.0
var _masaje := 0.0
var _tic_masaje := 0.0
var _dir_carrera := 1.0
# Nati
var _rafaga := 0
var _tic_rafaga := 0.0
var _tractor_t := 0.0
var _dir_tractor := 1.0
var _tractor: Sprite2D
# Caro
var _saltos_aire := 0
var _cargando := 0.0
var _rayo_t := 0.0
var _rayo_y := 0.0
var _rayo_dir := 1.0
var _rayo: ColorRect
# Maikol
var _ya_comio := false


func _ready() -> void:
	add_to_group("jefes")
	collision_layer = 4
	collision_mask = 1
	_inicio = position
	vida = vida_maxima
	var cfg: Dictionary = CONFIG.get(id, CONFIG["clau"])
	add_child(_forma(cfg["forma"], cfg["desfase"]))
	_sprite = AnimatedSprite2D.new()
	_sprite.sprite_frames = Jugador.animaciones(id)
	_sprite.scale = Vector2(2, 2)
	_sprite.play("quieto")
	add_child(_sprite)
	_zona = Area2D.new()
	_zona.collision_layer = 0
	_zona.collision_mask = 2
	_zona.add_child(_forma(cfg["forma"] - Vector2(2, 2), cfg["desfase"]))
	add_child(_zona)
	if id == "nati":
		_tractor = Sprite2D.new()
		_tractor.texture = preload("res://assets/sprites/tractor.png")
		_tractor.scale = Vector2(2, 2)
		_tractor.position = Vector2(0, 2)
		_tractor.visible = false
		add_child(_tractor)
		move_child(_tractor, 0)


func color() -> Color:
	return Color(CONFIG.get(id, CONFIG["clau"])["color"])


func _forma(tamano: Vector2, pos: Vector2) -> CollisionShape2D:
	var forma := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = tamano
	forma.shape = rect
	forma.position = pos
	return forma


func activar() -> void:
	activa = true
	add_to_group("enemigos")  # así le afectan el Paper Definitivo y la Duda Existencial
	_decir(FRASES[id].pick_random())


func reiniciar() -> void:
	activa = false
	derrotada_ya = false
	remove_from_group("enemigos")
	position = _inicio
	velocity = Vector2.ZERO
	vida = vida_maxima
	_enojada = false
	_durmiendo = 0.0
	_congelada = 0.0
	_preparando = 0.0
	_carrera = 0.0
	_masaje = 0.0
	_rafaga = 0
	_tractor_t = 0.0
	_cargando = 0.0
	_rayo_t = 0.0
	_ya_comio = false
	if is_instance_valid(_rayo):
		_rayo.queue_free()
	if _tractor:
		_tractor.visible = false
	visible = true
	modulate = Color.WHITE
	collision_layer = 4
	_sprite.rotation = 0.0
	vida_cambiada.emit(vida, vida_maxima)


func _jugador() -> Jugador:
	return get_tree().get_first_node_in_group("jugador")


func _physics_process(delta: float) -> void:
	velocity.y = minf(velocity.y + GRAVEDAD * delta, 340.0)
	if not activa or derrotada_ya:
		velocity.x = 0.0
		move_and_slide()
		return
	_invulnerable -= delta
	if _congelada > 0.0:
		_congelada -= delta
		if _congelada <= 0.0:
			modulate = Color.WHITE
		velocity.x = 0.0
		move_and_slide()
		return

	var j := _jugador()
	if j == null:
		return
	var hacia := signf(j.global_position.x - global_position.x)
	if hacia != 0.0:
		_sprite.flip_h = hacia < 0.0
	var ritmo := 1.4 if _enojada else 1.0

	match id:
		"clau": _ia_clau(delta * ritmo, j, hacia)
		"mariel": _ia_mariel(delta * ritmo, j, hacia)
		"benjis": _ia_benjis(delta * ritmo, j, hacia)
		"nati": _ia_nati(delta * ritmo, j, hacia)
		"anita": _ia_anita(delta * ritmo, j, hacia)
		"caro": _ia_caro(delta * ritmo, j, hacia)
		"maikol": _ia_maikol(delta * ritmo, j, hacia)
	move_and_slide()

	for cuerpo in _zona.get_overlapping_bodies():
		if cuerpo.has_method("tocar_enemigo") and _durmiendo <= 0.0 and _masaje <= 0.0 \
				and _cargando <= 0.0:
			cuerpo.tocar_enemigo(self)


func _ia_clau(delta: float, j: Jugador, hacia: float) -> void:
	if is_on_floor():
		velocity.x = move_toward(velocity.x, 0.0, 400.0 * delta)
		if _en_el_aire:
			_en_el_aire = false
			Efectos.polvo(get_parent(), global_position + Vector2(0, 14), Color.WHITE, 6)
		_reloj -= delta
		if _reloj <= 0.0:  # salta hacia el jugador
			_reloj = randf_range(1.6, 2.4)
			velocity = Vector2(hacia * randf_range(60, 110), -330.0)
			_en_el_aire = true
			_ya_lanzo = false
			_sprite.play("saltar")
		else:
			_sprite.play("quieto")
	elif not _ya_lanzo and velocity.y > -20.0:  # en lo más alto: lluvia de comida
		_ya_lanzo = true
		if randf() < 0.35:
			_decir(FRASES["clau"].pick_random())
		for i in (4 if _enojada else 3):
			var p := ProyectilEnemigo.new()
			p.cuadro = [6, 7, 8].pick_random()
			p.gravedad = 400.0
			var dx := j.global_position.x - global_position.x
			p.velocidad = Vector2(dx * 0.9 + (i - 1) * 40.0, -60.0 - i * 20.0)
			p.velocidad.x = clampf(p.velocidad.x, -200.0, 200.0)
			p.position = position + Vector2(0, -10)
			get_parent().add_child(p)


func _ia_mariel(delta: float, j: Jugador, hacia: float) -> void:
	if _durmiendo > 0.0:
		_durmiendo -= delta
		velocity.x = 0.0
		_sprite.rotation = -0.4
		if fmod(_durmiendo, 1.0) < delta:
			_decir("Zzz...")
		if _durmiendo <= 0.0:
			_sprite.rotation = 0.0
			_decir("¿Eh? ¿Qué me perdí?")
		return
	# Mantiene distancia: se aleja si estás cerca, se acerca si estás lejos
	var dist := absf(j.global_position.x - global_position.x)
	var objetivo := 0.0
	if dist < 70.0:
		objetivo = -hacia * 45.0
	elif dist > 140.0:
		objetivo = hacia * 45.0
	velocity.x = move_toward(velocity.x, objetivo, 300.0 * delta)
	_sprite.play("correr" if absf(velocity.x) > 5.0 else "quieto")
	if is_on_wall() and is_on_floor():
		velocity.y = -260.0
	_reloj -= delta
	if _reloj <= 0.0:
		_reloj = randf_range(1.8, 2.6)
		if randf() < 0.22 and not _enojada:  # le da flojera...
			_durmiendo = 3.0
			_decir("Qué flojera... zzz")
			return
		if randf() < 0.3:
			_decir(FRASES["mariel"].pick_random())
		for i in (3 if _enojada else 2):
			var p := ProyectilEnemigo.new()
			p.texto = ["01", "10", "{ }", "404", "NaN"].pick_random()
			var dir := (j.global_position - global_position).normalized()
			p.velocidad = dir.rotated((i - 0.5) * 0.25) * 130.0
			p.position = position + Vector2(hacia * 12, -4)
			get_parent().add_child(p)


## Benjis: carrera de hurón, lanza jeringas y meeples, y a veces se cura con un masajito.
func _ia_benjis(delta: float, j: Jugador, hacia: float) -> void:
	if _masaje > 0.0:
		velocity.x = 0.0
		_masaje -= delta
		_tic_masaje -= delta
		_sprite.play("quieto")
		if _tic_masaje <= 0.0 and vida < vida_maxima:
			_tic_masaje = 0.6
			vida += 1
			vida_cambiada.emit(vida, vida_maxima)
			Efectos.texto_flotante(get_parent(), global_position + Vector2(0, -16), "+1",
				Color("06d6a0"), 7)
		return
	if _carrera > 0.0:
		_carrera -= delta
		velocity.x = _dir_carrera * 240.0
		_sprite.flip_h = _dir_carrera < 0.0
		_sprite.play("correr")
		if is_on_wall():
			_carrera = 0.0
			Efectos.polvo(get_parent(), global_position + Vector2(_dir_carrera * 14, 6), Color.WHITE, 8)
		return
	if _preparando > 0.0:
		_preparando -= delta
		velocity.x = 0.0
		_sprite.position.x = randf_range(-1, 1)  # tiembla antes de correr
		if _preparando <= 0.0:
			_sprite.position.x = 0.0
			_carrera = 1.4
			_dir_carrera = hacia if hacia != 0.0 else 1.0
		return
	velocity.x = move_toward(velocity.x, hacia * 40.0, 300.0 * delta)
	_sprite.play("correr" if absf(velocity.x) > 5.0 else "quieto")
	_reloj -= delta
	if _reloj > 0.0:
		return
	_reloj = randf_range(1.5, 2.3)
	var r := randf()
	if r < 0.4:
		_preparando = 0.5
		_decir("¡Carrera de hurón!")
	elif r < 0.82 or vida >= vida_maxima - 2:
		if randf() < 0.3:
			_decir(FRASES["benjis"].pick_random())
		var jer := ProyectilEnemigo.new()
		jer.cuadro = 9
		jer.velocidad = (j.global_position - global_position).normalized() * 170.0
		jer.position = position + Vector2(hacia * 14, 2)
		get_parent().add_child(jer)
		for i in (3 if _enojada else 2):
			var meeple := ProyectilEnemigo.new()
			meeple.cuadro = 11
			meeple.gravedad = 420.0
			meeple.velocidad = Vector2(hacia * (70.0 + i * 45.0), -200.0)
			meeple.position = position + Vector2(0, -6)
			get_parent().add_child(meeple)
	else:
		_masaje = 3.0
		_tic_masaje = 0.6
		_decir("Pausa para un masajito...")


## Nati: ráfagas de semillas, siembra plantas espinosas y a veces sale en tractor.
func _ia_nati(delta: float, j: Jugador, hacia: float) -> void:
	if _tractor_t > 0.0:
		_tractor_t -= delta
		velocity.x = _dir_tractor * 210.0
		_sprite.flip_h = _dir_tractor < 0.0
		_tractor.flip_h = _dir_tractor < 0.0
		if is_on_wall():
			_dir_tractor *= -1.0
		if _tractor_t <= 0.0:
			_tractor.visible = false
			_decir("¡Me bajo aquí!")
		return
	if _rafaga > 0:
		velocity.x = 0.0
		_tic_rafaga -= delta
		if _tic_rafaga <= 0.0:
			_tic_rafaga = 0.13
			_rafaga -= 1
			var s := ProyectilEnemigo.new()
			s.cuadro = 12
			var dir := (j.global_position - global_position).normalized()
			s.velocidad = dir.rotated(randf_range(-0.12, 0.12)) * 200.0
			s.position = position + Vector2(hacia * 14, -2)
			get_parent().add_child(s)
		return
	# Como Mariel: mantiene distancia
	var dist := absf(j.global_position.x - global_position.x)
	var objetivo := 0.0
	if dist < 80.0:
		objetivo = -hacia * 55.0
	elif dist > 150.0:
		objetivo = hacia * 55.0
	velocity.x = move_toward(velocity.x, objetivo, 300.0 * delta)
	_sprite.play("correr" if absf(velocity.x) > 5.0 else "quieto")
	if is_on_wall() and is_on_floor():
		velocity.y = -280.0
	_reloj -= delta
	if _reloj > 0.0:
		return
	_reloj = randf_range(1.6, 2.4)
	var r := randf()
	if r < 0.45:
		_rafaga = 6 if _enojada else 4
		_tic_rafaga = 0.0
		if randf() < 0.4:
			_decir(FRASES["nati"].pick_random())
	elif r < 0.75:
		_decir("¡A sembrar!")
		for i in 2:
			var semilla := ProyectilEnemigo.new()
			semilla.cuadro = 12
			semilla.gravedad = 450.0
			semilla.velocidad = Vector2((j.global_position.x - global_position.x) * (0.6 + i * 0.5),
				-220.0)
			semilla.velocidad.x = clampf(semilla.velocidad.x, -180.0, 180.0)
			semilla.position = position + Vector2(0, -8)
			semilla.al_aterrizar = _plantar
			get_parent().add_child(semilla)
	else:
		_decir("¡Bip bip! ¡Modo GTA!")
		Juego.sonido("tractor")
		_tractor_t = 2.2
		_dir_tractor = hacia if hacia != 0.0 else 1.0
		_tractor.visible = true


## Distancia cómoda: se aleja si estás cerca y se acerca si estás lejos.
func _mantener_distancia(delta: float, j: Jugador, hacia: float, cerca: float, lejos: float,
		rapidez: float) -> void:
	var dist := absf(j.global_position.x - global_position.x)
	var objetivo := 0.0
	if dist < cerca:
		objetivo = -hacia * rapidez
	elif dist > lejos:
		objetivo = hacia * rapidez
	velocity.x = move_toward(velocity.x, objetivo, 300.0 * delta)
	_sprite.play("correr" if absf(velocity.x) > 5.0 else "quieto")
	if is_on_wall() and is_on_floor():
		velocity.y = -280.0


func _disparar(cuadro: int, pos: Vector2, vel: Vector2, gravedad := 0.0) -> ProyectilEnemigo:
	var p := ProyectilEnemigo.new()
	p.cuadro = cuadro
	p.velocidad = vel
	p.gravedad = gravedad
	p.position = pos
	get_parent().add_child(p)
	return p


## Anita (mini jefa): boletas, corazones k-pop, baile giratorio... y k-dramas.
func _ia_anita(delta: float, j: Jugador, hacia: float) -> void:
	if _durmiendo > 0.0:  # viendo su k-drama: llora y no se defiende
		_durmiendo -= delta
		velocity.x = 0.0
		_sprite.play("quieto")
		if fmod(_durmiendo, 0.8) < delta:
			_decir("¡Snif! ¡Snif!")
			Efectos.polvo(get_parent(), global_position + Vector2(0, -6), Color("8ad0ff"), 4)
		if _durmiendo <= 0.0:
			_decir("¡No me hagas spoiler!")
		return
	if _carrera > 0.0:  # baile giratorio por la arena
		_carrera -= delta
		velocity.x = _dir_carrera * 170.0
		_sprite.rotation += 12.0 * delta * _dir_carrera
		if is_on_floor():
			velocity.y = -200.0
		if is_on_wall():
			_dir_carrera *= -1.0
		if _carrera <= 0.0:
			_sprite.rotation = 0.0
		return
	_mantener_distancia(delta, j, hacia, 70.0, 140.0, 50.0)
	_reloj -= delta
	if _reloj > 0.0:
		return
	_reloj = randf_range(1.5, 2.3)
	var r := randf()
	if r < 0.35:
		if randf() < 0.4:
			_decir(FRASES["anita"].pick_random())
		for i in (5 if _enojada else 3):
			var b := ProyectilEnemigo.new()
			b.texto = ["$", "+IVA", "19%", "$$$"].pick_random()
			b.color_texto = Color("ffd166")
			var dir := (j.global_position - global_position).normalized()
			b.velocidad = dir.rotated((i - 1) * 0.3) * 130.0
			b.position = position + Vector2(hacia * 12, -2)
			get_parent().add_child(b)
	elif r < 0.65:
		_decir("¡Saranghae!")
		var n := 12 if _enojada else 8
		for i in n:
			_disparar(13, position + Vector2(0, -4), Vector2.from_angle(i * TAU / n) * 110.0)
	elif r < 0.85 or _enojada:
		_decir("¡Coreografía!")
		_carrera = 1.6
		_dir_carrera = hacia if hacia != 0.0 else 1.0
	else:
		_durmiendo = 2.5
		_decir("¡Ay, el episodio final!")


## Caro: triple salto por la arena, tubos de ensayo y el Rayo Ñoño (¡sáltalo!).
func _ia_caro(delta: float, j: Jugador, hacia: float) -> void:
	if _rayo_t > 0.0:
		_rayo_t -= delta
		velocity.x = 0.0
		var dx := (j.global_position.x - global_position.x) * _rayo_dir
		if dx > 0.0 and dx < 260.0 and absf(j.global_position.y - _rayo_y) < 12.0:
			j.recibir_dano(1, global_position)
		if _rayo_t <= 0.0 and is_instance_valid(_rayo):
			_rayo.queue_free()
		return
	if _cargando > 0.0:  # cargando el rayo: brilla y tiembla
		_cargando -= delta
		velocity.x = 0.0
		_sprite.position.x = randf_range(-1, 1)
		_sprite.modulate = Color(1.6, 2.2, 2.6) if fmod(_cargando, 0.2) < 0.1 else Color.WHITE
		if _cargando <= 0.0:
			_sprite.position.x = 0.0
			_sprite.modulate = Color.WHITE
			_disparar_rayo()
		return
	if is_on_floor():
		_saltos_aire = 2
		velocity.x = move_toward(velocity.x, 0.0, 500.0 * delta)
		_sprite.play("quieto")
	elif _saltos_aire > 0 and velocity.y > 40.0 and randf() < 0.05:
		_saltos_aire -= 1  # salto en el aire (¡como su hermana, pero dos veces!)
		velocity.y = -250.0
		Efectos.polvo(get_parent(), global_position + Vector2(0, 12), Color.WHITE, 4)
	_reloj -= delta
	if _reloj > 0.0:
		return
	_reloj = randf_range(1.0, 1.7)
	var r := randf()
	if r < 0.35 and is_on_floor():
		velocity = Vector2(hacia * randf_range(-80, 120), -320.0)
		_sprite.play("saltar")
	elif r < 0.75:
		if randf() < 0.35:
			_decir(FRASES["caro"].pick_random())
		for i in (3 if _enojada else 2):
			var dx := j.global_position.x - global_position.x
			_disparar(14, position + Vector2(0, -8),
				Vector2(clampf(dx * (0.7 + i * 0.35), -190, 190), -210.0 - i * 30.0), 450.0)
	elif is_on_floor():
		_cargando = 0.7 if _enojada else 1.0
		_rayo_dir = hacia if hacia != 0.0 else 1.0
		_decir("¡Rayo Ñoño...!")


func _disparar_rayo() -> void:
	_rayo_t = 0.35
	_rayo_y = global_position.y + 4.0
	Juego.sonido("rayo")
	_rayo = ColorRect.new()
	_rayo.color = Color("4cc9f0")
	_rayo.size = Vector2(260, 10)
	_rayo.position = Vector2(global_position.x + (10.0 if _rayo_dir > 0 else -270.0), _rayo_y - 5.0)
	_rayo.z_index = 35
	var nucleo := ColorRect.new()
	nucleo.color = Color.WHITE
	nucleo.size = Vector2(260, 4)
	nucleo.position = Vector2(0, 3)
	_rayo.add_child(nucleo)
	get_parent().add_child(_rayo)
	_decir("¡SUPREMO!")


## Maikol: chorros de papas fritas, hamburguesas en arco y lluvia en hora punta.
func _ia_maikol(delta: float, j: Jugador, hacia: float) -> void:
	if _rafaga > 0:
		velocity.x = 0.0
		_tic_rafaga -= delta
		if _tic_rafaga <= 0.0:
			_tic_rafaga = 0.11
			_rafaga -= 1
			var dir := (j.global_position - global_position).normalized()
			_disparar(15, position + Vector2(hacia * 12, 0), dir.rotated(randf_range(-0.1, 0.1)) * 210.0)
		return
	if not _ya_comio and vida <= vida_maxima / 3:
		_ya_comio = true
		vida = mini(vida + 4, vida_maxima)
		vida_cambiada.emit(vida, vida_maxima)
		_decir("¡Hora de colación! *ñam*")
		Efectos.polvo(get_parent(), global_position, Color("d9973a"), 10)
		return
	_mantener_distancia(delta, j, hacia, 60.0, 120.0, 85.0)
	_reloj -= delta
	if _reloj > 0.0:
		return
	_reloj = randf_range(1.4, 2.1)
	var r := randf()
	if r < 0.45:
		_rafaga = 7 if _enojada else 5
		_tic_rafaga = 0.0
		if randf() < 0.4:
			_decir(FRASES["maikol"].pick_random())
	elif r < 0.75:
		for i in (3 if _enojada else 2):
			var dx := j.global_position.x - global_position.x
			_disparar(16, position + Vector2(0, -8),
				Vector2(clampf(dx * (0.6 + i * 0.4), -200, 200), -230.0), 430.0)
	else:
		_decir("¡Hora punta! ¡Pedido para todos!")
		for i in (6 if _enojada else 4):
			var x := j.global_position.x + randf_range(-90, 90)
			_disparar(16, Vector2(x, j.global_position.y - 170 - i * 25), Vector2(0, 40), 260.0)


func _plantar(pos: Vector2) -> void:
	var nivel := get_tree().get_first_node_in_group("nivel")
	if nivel == null:
		return
	var p := Peligro.new()
	p.tipo = "planta"
	p.duracion = 6.0
	# se planta sobre el suelo más cercano
	var celda: Vector2i = nivel.mapa.local_to_map(nivel.mapa.to_local(pos + Vector2(0, -4)))
	p.position = nivel.mapa.map_to_local(celda)
	nivel.call_deferred("add_child", p)


func _decir(texto: String) -> void:
	Efectos.texto_flotante(get_parent(), global_position + Vector2(0, -30), texto,
		Color("fff6d5"), 7)


func recibir_dano(cantidad: int) -> void:
	if not activa or derrotada_ya or _invulnerable > 0.0:
		return
	var dano := mini(cantidad, 3)  # los golpes "instantáneos" no la derrotan de una
	if _durmiendo > 0.0:
		dano *= 2
		Efectos.texto_flotante(get_parent(), global_position + Vector2(0, -20), "¡x2!",
			Color("ffd166"), 7)
	if _masaje > 0.0:
		_masaje = 0.0
		_decir("¡Auch, contractura!")
	vida = maxi(vida - dano, 0)
	_invulnerable = 0.3
	vida_cambiada.emit(vida, vida_maxima)
	Juego.sonido("jefe_golpe")
	_sprite.modulate = Color(4, 4, 4)
	create_tween().tween_property(_sprite, "modulate", Color.WHITE, 0.15)
	if vida <= 0:
		_derrotar()


func congelar(segundos: float) -> void:
	if not activa or derrotada_ya:
		return
	_congelada = segundos * 0.6  # las jefas se recuperan antes
	modulate = Color(0.6, 0.8, 1.0)
	_decir("¿...?")


func enojarse() -> void:
	if derrotada_ya:
		return
	_enojada = true
	_durmiendo = 0.0
	_sprite.rotation = 0.0
	_decir(ENOJO.get(id, "¡Grrr!"))


func _derrotar() -> void:
	derrotada_ya = true
	_cargando = 0.0
	_rayo_t = 0.0
	_carrera = 0.0
	_durmiendo = 0.0
	if is_instance_valid(_rayo):
		_rayo.queue_free()
	_sprite.modulate = Color.WHITE
	_tractor_t = 0.0
	_masaje = 0.0
	if _tractor:
		_tractor.visible = false
	remove_from_group("enemigos")
	collision_layer = 0
	_sprite.rotation = 0.0
	_decir("¡Me rindo! ¡Me uno a la pandilla!")
	Efectos.polvo(get_parent(), global_position, Color.WHITE, 16)
	var t := create_tween()
	t.tween_property(self, "modulate:a", 0.0, 0.8).set_delay(0.6)
	t.tween_callback(func(): visible = false)
	derrotada.emit(self)
