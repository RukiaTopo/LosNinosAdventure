class_name Peligro
extends Area2D
## Peligro que hace daño al tocarlo:
## - "fuego": chorro de llamas que se enciende y apaga cada cierto tiempo
## - "planta": planta espinosa que siembra la Nati (desaparece sola)
## - "bola": bola de lava que salta desde la lava y vuelve a caer
## - "roca": roca volcánica que cae del cielo (avisa con una sombra en el suelo)

const TEXTURA := preload("res://assets/sprites/peligros.png")

var tipo := "fuego"
var periodo := 2.6        # segundos de un ciclo completo (solo fuego)
var tiempo_encendido := 1.1
var desfase := 0.0        # para que no se enciendan todos a la vez
var duracion := -1.0      # < 0 = para siempre
var altura_caida := 160.0  # roca: desde cuánto más arriba cae

var _y := 0.0             # bola / roca: altura actual respecto a su celda
var _vy := 0.0
var _sombra: ColorRect

var _reloj := 0.0
var _activo := true
var _sprite: Sprite2D
var _forma: CollisionShape2D


func _ready() -> void:
	collision_layer = 0
	collision_mask = 2
	_forma = CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	_sprite = Sprite2D.new()
	_sprite.texture = TEXTURA
	_sprite.region_enabled = true
	if tipo == "bola" or tipo == "roca":
		rect.size = Vector2(10, 10)
		_sprite.region_rect = Rect2(64, 0 if tipo == "bola" else 16, 16, 16)
		_reloj = desfase
		_activo = false
		_sprite.visible = false
		if tipo == "roca":
			_sombra = ColorRect.new()
			_sombra.color = Color(0, 0, 0, 0.0)
			_sombra.size = Vector2(12, 3)
			_sombra.position = Vector2(-6, 5)
			add_child(_sombra)
	elif tipo == "fuego":
		rect.size = Vector2(8, 26)
		_forma.position = Vector2(0, -6)
		_sprite.position = Vector2(0, -8)  # la base queda sobre el suelo de la celda
		_reloj = desfase
	else:
		rect.size = Vector2(12, 10)
		_forma.position = Vector2(0, 3)
		_sprite.position = Vector2(0, -8)
		_sprite.region_rect = Rect2(48, 0, 16, 32)
		_sprite.scale = Vector2(1, 0.1)
		create_tween().tween_property(_sprite, "scale", Vector2.ONE, 0.3)
	_forma.shape = rect
	add_child(_sprite)
	add_child(_forma)


func _physics_process(delta: float) -> void:
	if duracion > 0.0:
		duracion -= delta
		if duracion <= 0.0:
			var t := create_tween()
			t.tween_property(self, "modulate:a", 0.0, 0.3)
			t.tween_callback(queue_free)
			set_physics_process(false)
			return
	if tipo == "bola" or tipo == "roca":
		_mover_salto(delta)
	elif tipo == "fuego":
		_reloj = fmod(_reloj + delta, periodo)
		var antes := _activo
		_activo = _reloj < tiempo_encendido
		if _activo:
			_sprite.region_rect = Rect2(16 if fmod(_reloj, 0.2) < 0.1 else 0, 0, 16, 32)
		else:
			# parpadea justo antes de encenderse para avisar
			var aviso := periodo - _reloj < 0.4 and fmod(_reloj, 0.1) < 0.05
			_sprite.region_rect = Rect2(0 if aviso else 32, 0, 16, 32)
		if _activo and not antes and _en_pantalla():
			Juego.sonido("fuego")
	if not _activo:
		return
	for cuerpo in get_overlapping_bodies():
		if cuerpo is Jugador and not cuerpo.inmune_al_fuego():
			cuerpo.recibir_dano(1, global_position + Vector2(0, 10))


func _en_pantalla() -> bool:
	var cam := get_viewport().get_camera_2d()
	return cam != null and absf(cam.get_screen_center_position().x - global_position.x) < 180.0 \
			and absf(cam.get_screen_center_position().y - global_position.y) < 110.0


## Bola de lava (sube y baja) o roca volcánica (cae desde arriba).
func _mover_salto(delta: float) -> void:
	if not _activo:
		_reloj += delta
		if tipo == "roca" and _sombra:  # la sombra avisa antes de que caiga
			_sombra.color.a = clampf((_reloj - (periodo - 0.8)) / 0.8, 0.0, 1.0) * 0.6
		if _reloj < periodo:
			return
		_reloj = 0.0
		_activo = true
		_sprite.visible = true
		if tipo == "bola":
			_y = 0.0
			_vy = -330.0
			if _en_pantalla():
				Juego.sonido("lava")
		else:
			_y = -altura_caida
			_vy = 0.0
	_vy += 700.0 * delta
	_y += _vy * delta
	if tipo == "bola":
		_sprite.flip_v = _vy > 0.0
	else:
		_sprite.rotation += 6.0 * delta
	if _y >= 0.0 and (_vy > 0.0):
		_activo = false
		_sprite.visible = false
		_y = 0.0
		if _sombra:
			_sombra.color.a = 0.0
		Efectos.polvo(get_parent(), global_position + Vector2(0, 4),
			Color("ff6a2a") if tipo == "bola" else Color("6a4a50"), 6)
	_sprite.position = Vector2(0, _y)
	_forma.position = Vector2(0, _y)
