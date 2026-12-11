class_name Jugador
extends CharacterBody2D
## Personaje controlado por quien juega.
## Su aspecto, estadísticas, ataque básico, súper poder y pasiva salen de
## data/personajes.json, así que cambiar de personaje cambia todo eso.

signal vida_cambiada(actual: int, maxima: int)
signal super_cambiado(proporcion: float)  # 1.0 = listo para usar
signal murio

const GRAVEDAD := 760.0
const CAIDA_MAXIMA := 340.0
const TIEMPO_COYOTE := 0.1        # margen para saltar justo después de un borde
const TIEMPO_BUFFER_SALTO := 0.12 # margen para pulsar salto antes de tocar suelo
const TIEMPO_INVULNERABLE := 1.2
const ENFRIAMIENTO_ATAQUE := 0.35
const VELOCIDAD_TREPAR := 85.0

## Ajustes de cada ataque básico (clave = id en personajes.json).
const ATAQUES := {
	"mirada_escarlata": {"cuadro": 0, "velocidad": 260.0, "duracion": 0.35, "dano": 1},
	"descorche": {"cuadro": 1, "velocidad": 140.0, "duracion": 1.5, "dano": 1,
		"gravedad": 520.0, "impulso": -170.0, "gira": true},
	"libro_arcano": {"cuadro": 2, "velocidad": 170.0, "duracion": 1.0, "dano": 2},
	"tizazo": {"cuadro": 3, "velocidad": 290.0, "duracion": 0.7, "dano": 1, "gira": true},
	"tirada_dados": {"cuadro": 4, "velocidad": 190.0, "duracion": 0.8, "dano": 1,
		"d20": true, "gira": true},
	"mochilazo": {"cuerpo_a_cuerpo": true, "dano": 2},
	"bocadito_rico": {"cuadros": [6, 7, 8], "velocidad": 150.0, "duracion": 1.5, "dano": 2,
		"gravedad": 500.0, "impulso": -160.0},
	"codigo_binario": {"textos": ["01", "10", "{ }", "101", "0x1"], "velocidad": 230.0,
		"duracion": 0.8, "dano": 1},
	"jeringa_certera": {"cuadro": 9, "velocidad": 310.0, "duracion": 0.6, "dano": 1},
	"rafaga_semillas": {"cuadro": 12, "velocidad": 260.0, "duracion": 0.45, "dano": 1, "rafaga": 3},
	"boleta_con_iva": {"textos": ["$", "+IVA", "19%", "$$$", "Debe"], "velocidad": 210.0,
		"duracion": 0.9, "dano": 1, "atraviesa": true, "color_texto": "ffd166"},
	"tubo_de_ensayo": {"cuadro": 14, "velocidad": 170.0, "duracion": 1.3, "dano": 2,
		"gravedad": 480.0, "impulso": -170.0, "gira": true},
	"papas_express": {"cuadro": 15, "velocidad": 340.0, "duracion": 0.45, "dano": 1},
}

## Enfriamiento y duración (segundos) de cada súper poder.
const SUPERS := {
	"despertar_milenario": {"enfriamiento": 10.0, "duracion": 5.0},
	"auditoria": {"enfriamiento": 8.0, "duracion": 0.0},
	"caparazon_viajero": {"enfriamiento": 3.0, "duracion": 0.8},
	"paper_definitivo": {"enfriamiento": 6.0, "duracion": 0.0},
	"camuflaje": {"enfriamiento": 6.0, "duracion": 3.0},
	"escarbar": {"enfriamiento": 0.2, "duracion": 0.0},
	"consulta_veterinaria": {"enfriamiento": 12.0, "duracion": 1.5},
	"duda_existencial": {"enfriamiento": 10.0, "duracion": 0.0},
	"masaje_descontracturante": {"enfriamiento": 8.0, "duracion": 0.0},
	"tractor_gta": {"enfriamiento": 8.0, "duracion": 2.5},
	"comeback_kpop": {"enfriamiento": 9.0, "duracion": 3.0},
	"rayo_nono": {"enfriamiento": 7.0, "duracion": 0.0},
	"pedido_agrandado": {"enfriamiento": 9.0, "duracion": 0.0},
}
const FRASES_KPOP := ["¡Saranghae!", "¡Fighting!", "¡Daebak!", "¡Aegyo!", "¡Hwaiting!"]

const SIMBOLOS_CIENCIA := ["π", "Σ", "σ", "μ", "β", "Δ", "χ²", "R²", "p<0.05",
	"E=mc²", "r=0.98", "n=420", "f(x)", "IC 95%", "t-test", "ANOVA"]
const COLORES_CIENCIA := ["ff5d8f", "ffd166", "06d6a0", "4cc9f0", "b388ff", "ff9f1c"]

static var _cache_animaciones := {}

var datos: Dictionary
var velocidad := 100.0
var fuerza_salto := 280.0
var vida_maxima := 3
var vida := 3
var mirando := 1
var limite_caida := 100000.0

var _sprite: AnimatedSprite2D
var _rect: RectangleShape2D
var _forma: CollisionShape2D
var _tractor: Sprite2D
var _agachado := false
var _tiempo_coyote := 0.0
var _buffer_salto := 0.0
var _saltos_extra := 0
var _invulnerable := 0.0
var _enfriamiento_ataque := 0.0
var _enfriamiento_super := 0.0
var _poder_activo := 0.0  # segundos que le quedan al súper activo
var _bloqueo_control := 0.0
var _trepando := false
var _quieto := 0.0          # para la siesta de Mariel
var _siete_vidas_usada := false
var _escudo := false          # mejora "Firewall": bloquea un golpe
var _burbuja: Line2D
var _suelo_seguro := Vector2.ZERO  # último lugar firme pisado (para la Poción Ctrl+Z)
var _muerto := false
var _gano := false


func _ready() -> void:
	add_to_group("jugador")
	collision_layer = 2
	collision_mask = 1
	floor_snap_length = 4.0
	_forma = CollisionShape2D.new()
	_rect = RectangleShape2D.new()
	_rect.size = Vector2(10, 13)
	_forma.shape = _rect
	_forma.position = Vector2(0, 1.5)
	add_child(_forma)
	_tractor = Sprite2D.new()
	_tractor.texture = preload("res://assets/sprites/tractor.png")
	_tractor.position = Vector2(0, 2)
	_tractor.visible = false
	add_child(_tractor)
	_sprite = AnimatedSprite2D.new()
	add_child(_sprite)
	_burbuja = Line2D.new()
	_burbuja.width = 1.0
	_burbuja.default_color = Color(0.5, 0.85, 1.0, 0.8)
	for i in 17:
		_burbuja.add_point(Vector2.from_angle(TAU * i / 16.0) * 11.0)
	_burbuja.visible = false
	add_child(_burbuja)
	_suelo_seguro = position
	aplicar_personaje(Juego.personaje_actual())
	vida = vida_maxima
	recargar_escudo()
	vida_cambiada.emit(vida, vida_maxima)
	Juego.personaje_cambiado.connect(_al_cambiar_personaje)
	Juego.estrellas_cambiadas.connect(_al_sumar_estrella)


# ---------------------------------------------------------------- personaje
func aplicar_personaje(d: Dictionary) -> void:
	datos = d
	var stats: Dictionary = d["stats"]
	velocidad = (60.0 + 14.0 * stats["velocidad"]) * (1.1 if Juego.tiene_mejora("zapatillas") else 1.0)
	fuerza_salto = 240.0 + 24.0 * stats["salto"]
	# Al cambiar de personaje se conserva la proporción de vida (no se pierde vida).
	var proporcion := float(vida) / float(maxi(vida_maxima, 1))
	vida_maxima = int(stats["vida"]) + (1 if pasiva() == "aguante" else 0) + Juego.nivel_mejora("corazon")
	vida = clampi(ceili(proporcion * vida_maxima), 1, vida_maxima)
	_sprite.sprite_frames = animaciones(d["id"])
	_sprite.play("quieto")
	vida_cambiada.emit(vida, vida_maxima)
	super_cambiado.emit(1.0)


func pasiva() -> String:
	return datos["pasiva"]["id"]


func id_super() -> String:
	return datos["habilidad"]["id"]


func super_activo(id: String) -> bool:
	return _poder_activo > 0.0 and id_super() == id


func esta_camuflado() -> bool:
	return super_activo("camuflaje")


func _al_cambiar_personaje(d: Dictionary) -> void:
	if _muerto:
		return
	_terminar_super()
	_enfriamiento_super = 0.0
	if _agachado:
		_ponerse_de_pie()
	aplicar_personaje(d)
	Efectos.polvo(get_parent(), global_position, Color.WHITE, 10)
	Efectos.texto_flotante(get_parent(), global_position + Vector2(0, -12), d["nombre"])


static func animaciones(id: String) -> SpriteFrames:
	if _cache_animaciones.has(id):
		return _cache_animaciones[id]
	var hoja: Texture2D = load("res://assets/sprites/personajes/%s.png" % id)
	var sf := SpriteFrames.new()
	_agregar_animacion(sf, hoja, "quieto", [0], 1.0)
	_agregar_animacion(sf, hoja, "correr", [1, 0, 2, 0], 10.0)
	_agregar_animacion(sf, hoja, "saltar", [3], 1.0)
	_cache_animaciones[id] = sf
	return sf


static func _agregar_animacion(sf: SpriteFrames, hoja: Texture2D, nombre: String,
		cuadros: Array, fps: float) -> void:
	sf.add_animation(nombre)
	sf.set_animation_speed(nombre, fps)
	for c in cuadros:
		var at := AtlasTexture.new()
		at.atlas = hoja
		at.region = Rect2(c * 16, 0, 16, 16)
		sf.add_frame(nombre, at)


func _nivel() -> Node:
	return get_tree().get_first_node_in_group("nivel")


# --------------------------------------------------------------- movimiento
func _physics_process(delta: float) -> void:
	if _muerto or _gano:
		velocity.x = move_toward(velocity.x, 0.0, 600.0 * delta)
		velocity.y = minf(velocity.y + GRAVEDAD * delta, CAIDA_MAXIMA)
		move_and_slide()
		_animar(delta)
		return

	_actualizar_temporizadores(delta)
	_revisar_cambio_de_personaje()

	var eje := Input.get_axis("izquierda", "derecha")
	var rodando := super_activo("caparazon_viajero")
	_agacharse()

	# Movimiento horizontal
	if rodando:
		velocity.x = mirando * 260.0
	elif super_activo("tractor_gta"):
		velocity.x = mirando * 230.0
	elif _bloqueo_control <= 0.0:
		var acel := 900.0 if is_on_floor() else 800.0
		velocity.x = move_toward(velocity.x, eje * velocidad * _multiplicador_velocidad(), acel * delta)
		if eje != 0.0:
			mirando = 1 if eje > 0.0 else -1

	# Gravedad
	velocity.y = minf(velocity.y + GRAVEDAD * delta, CAIDA_MAXIMA)

	# Pasivas de movimiento
	if pasiva() == "aleteo" and Input.is_action_pressed("saltar") and velocity.y > 0.0:
		velocity.y = minf(velocity.y, 45.0)  # Pavito planea
	_trepar(eje)

	# Salto
	if is_on_floor():
		_tiempo_coyote = TIEMPO_COYOTE
		_saltos_extra = {"doble_salto": 1, "triple_salto": 2}.get(pasiva(), 0)
	if Input.is_action_just_pressed("saltar"):
		_buffer_salto = TIEMPO_BUFFER_SALTO
	if _buffer_salto > 0.0 and not _trepando:
		if _tiempo_coyote > 0.0:
			_saltar(1.0)
		elif _saltos_extra > 0:
			_saltos_extra -= 1
			_saltar(0.85)
			Efectos.polvo(get_parent(), global_position + Vector2(0, 8), Color.WHITE, 4)
	if Input.is_action_just_released("saltar") and velocity.y < 0.0 and not _trepando:
		velocity.y *= 0.5  # salto corto si sueltas el botón

	# Ataques
	if Input.is_action_just_pressed("atacar") and _enfriamiento_ataque <= 0.0:
		_atacar()
	if Input.is_action_just_pressed("super") and _enfriamiento_super <= 0.0:
		_usar_super()
	if Input.is_action_just_pressed("usar_pocion"):
		tomar_pocion()

	move_and_slide()
	_revisar_entorno()
	_animar(delta)
	_siesta(delta, eje)
	_olfato()
	_microscopio()
	_bailar(delta)

	if is_on_floor() and _invulnerable <= 0.0:
		_suelo_seguro = global_position
	if _burbuja.visible:
		_burbuja.rotation += delta * 2.0

	if global_position.y > limite_caida:
		morir()


## Chivo: empuja contra una pared y mantén "saltar" para escalarla.
func _trepar(eje: float) -> void:
	var estaba_trepando := _trepando
	_trepando = false
	if pasiva() != "trepar" or not is_on_wall() or eje == 0.0:
		if estaba_trepando and not is_on_floor():
			velocity.y = minf(velocity.y, -170.0)  # impulso final para subir al borde
		return
	if signf(eje) != -signf(get_wall_normal().x):
		return
	if Input.is_action_pressed("saltar"):
		_trepando = true
		velocity.y = -VELOCIDAD_TREPAR
	elif velocity.y > 0.0:
		velocity.y = minf(velocity.y, 40.0)  # se desliza despacio


func _saltar(factor: float) -> void:
	velocity.y = -fuerza_salto * factor
	_buffer_salto = 0.0
	_tiempo_coyote = 0.0
	Juego.sonido("salto")


func _multiplicador_velocidad() -> float:
	if super_activo("despertar_milenario"):
		return 1.25
	if _agachado:
		return 1.15  # el hurón se escurre rápido
	return 1.0


func _actualizar_temporizadores(delta: float) -> void:
	_tiempo_coyote -= delta
	_buffer_salto -= delta
	_enfriamiento_ataque -= delta
	_bloqueo_control -= delta
	if _enfriamiento_super > 0.0:
		_enfriamiento_super -= delta * (1.3 if Juego.tiene_mejora("ram") else 1.0)
		var total: float = SUPERS.get(id_super(), {"enfriamiento": 1.0})["enfriamiento"]
		super_cambiado.emit(1.0 - clampf(_enfriamiento_super / total, 0.0, 1.0))
	if _poder_activo > 0.0:
		_poder_activo -= delta
		if _poder_activo <= 0.0:
			_terminar_super()
	if _invulnerable > 0.0:
		_invulnerable -= delta
		_sprite.visible = _invulnerable <= 0.0 or fmod(_invulnerable, 0.16) > 0.08


func _revisar_cambio_de_personaje() -> void:
	if Input.is_action_just_pressed("personaje_siguiente"):
		Juego.cambiar_personaje(1)
	elif Input.is_action_just_pressed("personaje_anterior"):
		Juego.cambiar_personaje(-1)
	for i in Juego.MAX_PERSONAJES:
		if Input.is_action_just_pressed("personaje_%d" % (i + 1)):
			Juego.elegir_personaje(i)


## Sellos malditos (Conejito) y pinchos (Tortugo).
func _revisar_entorno() -> void:
	var nivel := _nivel()
	if nivel == null:
		return
	if super_activo("despertar_milenario"):
		for desfase in [Vector2(mirando * 10, -5), Vector2(mirando * 10, 4),
				Vector2(0, -10), Vector2(0, 12), Vector2(-mirando * 10, 0)]:
			nivel.romper_sello(global_position + desfase)
	var pie := global_position + Vector2(0, 5)
	if (nivel.es_pincho(pie) or nivel.es_lava(pie)) and not inmune_al_fuego():
		var texto := "¡Ay, pinchos!" if nivel.es_pincho(pie) else "¡Quema, quema!"
		recibir_dano(1, global_position + Vector2(-mirando * 10, 0))
		if not _muerto:
			nivel.volver_a_control(self, texto)


## Caparazón de Tortugo y tractor de Nati: inmunes a fuego, lava y pinchos.
func inmune_al_fuego() -> bool:
	return super_activo("caparazon_viajero") or super_activo("tractor_gta")


## Benjis: mantén abajo para agacharte y pasar por pasadizos bajitos.
func _agacharse() -> void:
	var quiere := pasiva() == "escurridizo" and Input.is_action_pressed("abajo") and is_on_floor()
	if quiere and not _agachado:
		_agachado = true
		_rect.size = Vector2(10, 6)
		_forma.position = Vector2(0, 5)
		_sprite.scale = Vector2(1.1, 0.6)
		_sprite.position = Vector2(0, 3)
	elif not quiere and _agachado and _cabe_de_pie():
		_ponerse_de_pie()


func _ponerse_de_pie() -> void:
	_agachado = false
	_rect.size = Vector2(10, 13)
	_forma.position = Vector2(0, 1.5)
	_sprite.scale = Vector2.ONE
	_sprite.position = Vector2.ZERO


func _cabe_de_pie() -> bool:
	var forma := RectangleShape2D.new()
	forma.size = Vector2(9, 12)
	var consulta := PhysicsShapeQueryParameters2D.new()
	consulta.shape = forma
	consulta.transform = Transform2D(0.0, global_position + Vector2(0, 1.5))
	consulta.collision_mask = 1
	return get_world_2d().direct_space_state.intersect_shape(consulta, 1).is_empty()


## Nati: atrae las estrellas cercanas.
## Mejora "Imán USB": lo mismo para toda la pandilla, con menos alcance.
func _olfato() -> void:
	var alcance := 64.0 if pasiva() == "olfato_pastor" else (48.0 if Juego.tiene_mejora("iman") else 0.0)
	if alcance <= 0.0:
		return
	for e in get_tree().get_nodes_in_group("estrellas"):
		if e.visible and e.global_position.distance_to(global_position) < alcance:
			e.global_position = e.global_position.move_toward(global_position, 3.0)


## Maikol: las estrellas ocultas cercanas se revelan solas.
func _microscopio() -> void:
	if pasiva() != "ojo_de_microscopio":
		return
	for s in get_tree().get_nodes_in_group("secretos"):
		if global_position.distance_to(s.global_position) < 56.0:
			s.revelar()


## Anita: cada 5 estrellas recupera un corazón.
func _al_sumar_estrella(total: int) -> void:
	if pasiva() == "balance_cuadrado" and total > 0 and total % 5 == 0 and vida < vida_maxima:
		vida += 1
		vida_cambiada.emit(vida, vida_maxima)
		_texto("¡Balance cuadrado! +1", Color("ffd166"))


## Anita (Comeback K-pop): cada paso de baile lanza una onda de corazones.
var _paso_baile := 0.0


func _bailar(delta: float) -> void:
	if not super_activo("comeback_kpop"):
		return
	_sprite.position.y = -absf(sin(_poder_activo * 10.0)) * 3.0
	_paso_baile -= delta
	if _paso_baile > 0.0:
		return
	_paso_baile = 0.5
	mirando *= -1
	for i in 8:
		var corazon := Sprite2D.new()
		corazon.texture = preload("res://assets/sprites/proyectiles.png")
		corazon.region_enabled = true
		corazon.region_rect = Rect2(13 * 8, 0, 8, 8)
		corazon.position = global_position
		corazon.z_index = 30
		get_parent().add_child(corazon)
		var t := corazon.create_tween()
		t.tween_property(corazon, "position", global_position + Vector2.from_angle(i * TAU / 8) * 64.0, 0.35)
		t.parallel().tween_property(corazon, "modulate:a", 0.0, 0.35)
		t.tween_callback(corazon.queue_free)
	for e in get_tree().get_nodes_in_group("enemigos"):
		if e.global_position.distance_to(global_position) < 72.0:
			e.recibir_dano(1)
	if randf() < 0.5:
		_texto(FRASES_KPOP.pick_random(), Color("ff7fb0"))


func _animar(delta: float) -> void:
	_sprite.flip_h = mirando < 0
	_tractor.flip_h = mirando < 0
	_tractor.visible = super_activo("tractor_gta")
	if super_activo("caparazon_viajero"):
		_sprite.rotation += mirando * 20.0 * delta
	if not is_on_floor():
		_sprite.play("saltar")
	elif absf(velocity.x) > 5.0:
		_sprite.play("correr")
	else:
		_sprite.play("quieto")


## Mariel: si se queda quieta 3 segundos se duerme y recupera vida.
func _siesta(delta: float, eje: float) -> void:
	if pasiva() != "siesta_filosofica" or eje != 0.0 or not is_on_floor() or vida >= vida_maxima:
		_quieto = 0.0
		return
	_quieto += delta
	if _quieto >= 3.0:
		_quieto = 0.0
		vida += 1
		vida_cambiada.emit(vida, vida_maxima)
		_texto("Zzz... +1 vida", Color("cfe8ff"))


# ------------------------------------------------------------ ataque básico
func _atacar() -> void:
	_enfriamiento_ataque = ENFRIAMIENTO_ATAQUE * (0.75 if Juego.tiene_mejora("teclado") else 1.0)
	Juego.sonido("ataque")
	var cfg: Dictionary = ATAQUES.get(datos["ataque_basico"]["id"], ATAQUES["tizazo"])
	if cfg.get("cuerpo_a_cuerpo", false):
		_golpe_cuerpo_a_cuerpo(cfg["dano"])
		return
	for i in cfg.get("rafaga", 1):
		var p := Proyectil.new()
		p.configurar(cfg, mirando)
		p.position = position + Vector2(mirando * (8 + i * 6), (i - 1) * 3 if cfg.has("rafaga") else 0)
		get_parent().add_child(p)


func _golpe_cuerpo_a_cuerpo(dano: int) -> void:
	var centro := global_position + Vector2(mirando * 12, 1)
	for enemigo in _enemigos_en_rectangulo(centro, Vector2(18, 16)):
		enemigo.recibir_dano(dano)
	# Efecto visual del mochilazo
	var golpe := Sprite2D.new()
	golpe.texture = preload("res://assets/sprites/proyectiles.png")
	golpe.region_enabled = true
	golpe.region_rect = Rect2(40, 0, 8, 8)
	golpe.flip_h = mirando < 0
	golpe.scale = Vector2(2, 2)
	golpe.position = Vector2(mirando * 12, 0)
	add_child(golpe)
	var t := golpe.create_tween()
	t.tween_property(golpe, "modulate:a", 0.0, 0.15)
	t.tween_callback(golpe.queue_free)


func _enemigos_en_rectangulo(centro: Vector2, tamano: Vector2) -> Array:
	var forma := RectangleShape2D.new()
	forma.size = tamano
	var consulta := PhysicsShapeQueryParameters2D.new()
	consulta.shape = forma
	consulta.transform = Transform2D(0.0, centro)
	consulta.collision_mask = 4
	var resultado := []
	for choque in get_world_2d().direct_space_state.intersect_shape(consulta, 16):
		var cuerpo = choque["collider"]
		if cuerpo.has_method("recibir_dano"):
			resultado.append(cuerpo)
	return resultado


func _enemigos_en_pantalla() -> Array:
	var centro := get_viewport().get_camera_2d().get_screen_center_position()
	var lista := []
	for e in get_tree().get_nodes_in_group("enemigos"):
		var dist: Vector2 = (e.global_position - centro).abs()
		if dist.x < 175.0 and dist.y < 100.0:
			lista.append(e)
	return lista


# -------------------------------------------------------------- súper poder
func _usar_super() -> void:
	var id := id_super()
	var cfg: Dictionary = SUPERS.get(id, {"enfriamiento": 5.0, "duracion": 0.0})
	match id:
		"escarbar":
			if not _escarbar():
				return  # no había tierra: no gasta el enfriamiento
		"paper_definitivo":
			_paper_definitivo()
		"auditoria":
			_auditoria()
		"despertar_milenario":
			modulate = Color(1.0, 0.35, 0.45)
			_texto("¡DESPERTAR MILENARIO!", Color("ff5d8f"))
		"caparazon_viajero":
			velocity.y = minf(velocity.y, 0.0)
			_texto("¡Caparazón Viajero!", Color("06d6a0"))
		"camuflaje":
			modulate.a = 0.35
			_texto("Camuflaje...", Color("cfe8ff"))
		"consulta_veterinaria":
			vida = vida_maxima
			vida_cambiada.emit(vida, vida_maxima)
			_invulnerable = maxf(_invulnerable, 1.5)
			_texto("¡Paciente dado de alta!", Color("06d6a0"))
			Efectos.polvo(get_parent(), global_position, Color("ff9ecf"), 12)
		"duda_existencial":
			_texto("¿Y si nada existe?", Color("cfe8ff"))
			for e in _enemigos_en_pantalla():
				if e.has_method("congelar"):
					e.congelar(4.0)
		"masaje_descontracturante":
			_texto("¡Relaja esos hombros!", Color("ff9ecf"))
			Efectos.polvo(get_parent(), global_position, Color("ff9ecf"), 16)
			for e in get_tree().get_nodes_in_group("enemigos"):
				if e.global_position.distance_to(global_position) < 80.0:
					if e.has_method("congelar"):
						e.congelar(3.0)
					e.recibir_dano(2)
			if vida < vida_maxima:
				vida += 1
				vida_cambiada.emit(vida, vida_maxima)
		"tractor_gta":
			velocity.y = minf(velocity.y, 0.0)
			_texto("¡Bip bip! ¡Modo GTA!", Color("6fbf4a"))
			Juego.sonido("tractor")
		"comeback_kpop":
			_paso_baile = 0.0
			_texto("¡COMEBACK K-POP!", Color("ff7fb0"))
		"rayo_nono":
			_rayo_nono()
		"pedido_agrandado":
			_pedido_agrandado()
	Juego.sonido("escarbar" if id == "escarbar" else "super")
	_enfriamiento_super = cfg["enfriamiento"]
	_poder_activo = cfg["duracion"]
	super_cambiado.emit(0.0)


func _terminar_super() -> void:
	_poder_activo = 0.0
	modulate = Color.WHITE
	if _sprite:
		_sprite.rotation = 0.0
		_sprite.position.y = 0.0
	if _tractor:
		_tractor.visible = false


func _texto(texto: String, color := Color.WHITE) -> void:
	Efectos.texto_flotante(get_parent(), global_position + Vector2(0, -14), texto, color)


## Topo: escarba la tierra blanda de enfrente (o de abajo si mantienes "abajo").
func _escarbar() -> bool:
	var nivel := _nivel()
	if nivel == null:
		return false
	var objetivo := global_position + Vector2(mirando * 12, 1)
	if Input.is_action_pressed("abajo"):
		objetivo = global_position + Vector2(0, 14)
	return nivel.excavar(objetivo)


## Chivo: lluvia de datos científicos de colores contra los enemigos en pantalla.
func _paper_definitivo() -> void:
	_texto("¡PAPER DEFINITIVO!", Color("b388ff"))
	var objetivos := _enemigos_en_pantalla()
	var padre := get_parent()
	for i in 16:
		var color := Color(COLORES_CIENCIA[i % COLORES_CIENCIA.size()])
		var l := Efectos.etiqueta(SIMBOLOS_CIENCIA.pick_random(), 8, color)
		l.size = Vector2(40, 12)
		l.position = global_position - Vector2(20, 14)
		l.z_index = 45
		padre.add_child(l)
		var objetivo: Node2D = objetivos[i % objetivos.size()] if objetivos.size() > 0 else null
		var destino := global_position + Vector2(randf_range(-150, 150), randf_range(-90, 20))
		if objetivo:
			destino = objetivo.global_position
		var arco := global_position + Vector2(randf_range(-40, 40), randf_range(-60, -30))
		var t := l.create_tween()
		t.tween_interval(i * 0.04)
		t.tween_property(l, "position", arco - Vector2(20, 6), 0.25).set_ease(Tween.EASE_OUT)
		t.tween_property(l, "position", destino - Vector2(20, 6), 0.2).set_ease(Tween.EASE_IN)
		t.tween_callback(_impacto_ciencia.bind(objetivo, padre, destino, color))
		t.tween_property(l, "modulate:a", 0.0, 0.15)
		t.tween_callback(l.queue_free)


func _impacto_ciencia(objetivo, padre, pos: Vector2, color: Color) -> void:
	if is_instance_valid(objetivo):
		objetivo.recibir_dano(1)
	if is_instance_valid(padre):
		Efectos.polvo(padre, pos, color, 4)


## Caro: rayo de energía estilo anime hacia adelante.
func _rayo_nono() -> void:
	_texto("¡RAYO ÑOÑO SUPREMO!", Color("4cc9f0"))
	Juego.sonido("rayo")
	var largo := 230.0
	var rayo := ColorRect.new()
	rayo.color = Color("4cc9f0")
	rayo.size = Vector2(largo, 10)
	rayo.position = global_position + Vector2(8 if mirando > 0 else -8 - largo, -4)
	rayo.z_index = 35
	get_parent().add_child(rayo)
	var nucleo := ColorRect.new()
	nucleo.color = Color.WHITE
	nucleo.size = Vector2(largo, 4)
	nucleo.position = Vector2(0, 3)
	rayo.add_child(nucleo)
	var t := rayo.create_tween()
	t.tween_property(rayo, "scale:y", 0.1, 0.4).set_delay(0.15)
	t.parallel().tween_property(rayo, "position:y", rayo.position.y + 4, 0.4).set_delay(0.15)
	t.tween_callback(rayo.queue_free)
	var centro := global_position + Vector2(mirando * (8 + largo / 2.0), 1)
	for e in _enemigos_en_rectangulo(centro, Vector2(largo, 22)):
		e.recibir_dano(3)


## Maikol: lluvia de hamburguesas sobre los enemigos en pantalla, y se come una.
func _pedido_agrandado() -> void:
	_texto("¡PEDIDO AGRANDADO!", Color("ffd23f"))
	if vida < vida_maxima:
		vida += 1
		vida_cambiada.emit(vida, vida_maxima)
	var objetivos := _enemigos_en_pantalla()
	var padre := get_parent()
	var cantidad := maxi(objetivos.size(), 6)
	for i in cantidad:
		var burger := Sprite2D.new()
		burger.texture = preload("res://assets/sprites/proyectiles.png")
		burger.region_enabled = true
		burger.region_rect = Rect2(16 * 8, 0, 8, 8)
		burger.scale = Vector2(2, 2)
		burger.z_index = 40
		var objetivo: Node2D = objetivos[i] if i < objetivos.size() else null
		var destino := global_position + Vector2(randf_range(-150, 150), randf_range(-20, 20))
		if objetivo:
			destino = objetivo.global_position
		burger.position = destino + Vector2(randf_range(-20, 20), -130)
		padre.add_child(burger)
		var t := burger.create_tween()
		t.tween_interval(i * 0.08)
		t.tween_property(burger, "position", destino, 0.35).set_ease(Tween.EASE_IN)
		t.tween_callback(_impacto_burger.bind(objetivo, padre, destino))
		t.tween_callback(burger.queue_free)


func _impacto_burger(objetivo, padre, pos: Vector2) -> void:
	if is_instance_valid(objetivo):
		objetivo.recibir_dano(2)
	if is_instance_valid(padre):
		Efectos.polvo(padre, pos, Color("d9973a"), 6)


## Pavito: revela los secretos cercanos (estrellas ocultas).
func _auditoria() -> void:
	var reveladas := 0
	for s in get_tree().get_nodes_in_group("secretos"):
		if global_position.distance_to(s.global_position) < 220.0:
			s.revelar()
			reveladas += 1
	if reveladas > 0:
		_texto("Auditoría: ¡%d secretos!" % reveladas, Color("ffd166"))
	else:
		_texto("Auditoría: todo en orden", Color("ffd166"))


# ------------------------------------------------------------ daño y muerte
## Lo llaman los enemigos y jefas mientras se tocan con el jugador.
func tocar_enemigo(enemigo: Node2D) -> void:
	if _muerto or _gano:
		return
	if _poder_activo > 0.0:
		match id_super():
			"despertar_milenario", "caparazon_viajero", "tractor_gta":
				enemigo.recibir_dano(99)
				return
			"camuflaje", "comeback_kpop":
				return
	# Saltar encima del enemigo lo derrota (a las jefas solo les hace daño)
	if velocity.y > 20.0 and global_position.y < enemigo.global_position.y - 6.0:
		enemigo.recibir_dano(99)
		velocity.y = -fuerza_salto * 0.6
		return
	recibir_dano(1, enemigo.global_position)


func recibir_dano(cantidad: int, desde: Vector2) -> void:
	if _invulnerable > 0.0 or _muerto or _gano or super_activo("comeback_kpop"):
		return
	if _escudo:
		_escudo = false
		_burbuja.visible = false
		_invulnerable = 1.0
		Juego.sonido("escudo")
		_texto("¡Firewall!", Color("7ff0ff"))
		return
	vida -= cantidad
	if vida <= 0 and pasiva() == "siete_vidas" and not _siete_vidas_usada:
		_siete_vidas_usada = true
		vida = 1
		_texto("¡Siete vidas!", Color("ffd166"))
	vida_cambiada.emit(vida, vida_maxima)
	if vida <= 0:
		morir()
		return
	Juego.sonido("dano")
	_invulnerable = TIEMPO_INVULNERABLE
	var lado := signf(global_position.x - desde.x)
	velocity = Vector2((lado if lado != 0.0 else -mirando) * 150.0, -180.0)
	_bloqueo_control = 0.25


func morir() -> void:
	if _muerto:
		return
	if _ctrl_z():
		return
	_muerto = true
	vida = 0
	vida_cambiada.emit(vida, vida_maxima)
	Juego.sonido("dano")
	_terminar_super()
	_sprite.flip_v = true
	velocity = Vector2(0, -220)
	collision_mask = 0  # cae a través del suelo
	murio.emit()
	await get_tree().create_timer(1.3).timeout
	var nivel := _nivel()
	if nivel:
		nivel.reaparecer_jugador()
	else:
		Juego.reiniciar_nivel()


## Vuelve a la vida en el último punto de control.
func reaparecer(pos: Vector2) -> void:
	_muerto = false
	collision_mask = 1
	_sprite.flip_v = false
	global_position = pos
	velocity = Vector2.ZERO
	vida = vida_maxima
	vida_cambiada.emit(vida, vida_maxima)
	_invulnerable = 1.0
	_terminar_super()
	_suelo_seguro = pos
	recargar_escudo()


## Teletransporte al punto de control (pinchos, Supervisor...).
func teletransportar(pos: Vector2) -> void:
	global_position = pos
	velocity = Vector2.ZERO
	_terminar_super()


func ganar() -> void:
	_gano = true
	_terminar_super()


# ------------------------------------------------------- objetos de la tienda
## Poción de Cura (tecla F): recupera 2 corazones.
func tomar_pocion() -> void:
	if _muerto or _gano:
		return
	if vida >= vida_maxima:
		_texto("¡Vida llena!", Color.WHITE)
		return
	if not Juego.usar_pocion("cura"):
		_texto("Sin pociones", Color("c8bfe0"))
		return
	vida = mini(vida + 2, vida_maxima)
	vida_cambiada.emit(vida, vida_maxima)
	Juego.sonido("pocion")
	_texto("+2 vida", Color("ff7f9e"))
	Efectos.polvo(get_parent(), global_position, Color("ff7f9e"), 10)


## Poción Ctrl+Z: al morir, revive en el último suelo firme con la vida llena.
func _ctrl_z() -> bool:
	if _gano or not Juego.usar_pocion("ctrlz"):
		return false
	global_position = _suelo_seguro
	velocity = Vector2.ZERO
	vida = vida_maxima
	vida_cambiada.emit(vida, vida_maxima)
	_invulnerable = 2.0
	Juego.sonido("pocion")
	_texto("¡Ctrl+Z!", Color("4fd17a"))
	Efectos.polvo(get_parent(), global_position, Color("4fd17a"), 14)
	return true


## Mejora Firewall: el escudo vuelve al encender un farol o al revivir.
func recargar_escudo() -> void:
	_escudo = Juego.tiene_mejora("firewall")
	_burbuja.visible = _escudo
