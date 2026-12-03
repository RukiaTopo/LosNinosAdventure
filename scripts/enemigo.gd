class_name Enemigo
extends CharacterBody2D
## "Trámite": una hoja de papeleo gruñona que camina de lado a lado.
## Se da la vuelta al chocar con una pared o al llegar a un borde.

const FRASES_DERROTA := ["¡Aprobado!", "¡Archivado!", "¡Resuelto!", "¡Firmado!"]

@export var velocidad := 28.0
@export var vida := 2

var _direccion := -1
var _sprite: AnimatedSprite2D
var _rayo_suelo: RayCast2D
var _zona_contacto: Area2D
var _derrotado := false
var _congelado := 0.0


func _ready() -> void:
	add_to_group("enemigos")
	collision_layer = 4
	collision_mask = 1
	add_child(_forma(Vector2(12, 12), Vector2(0, 2)))

	var hoja: Texture2D = preload("res://assets/sprites/enemigo.png")
	var sf := SpriteFrames.new()
	sf.add_animation("caminar")
	sf.set_animation_speed("caminar", 4.0)
	for i in 2:
		var at := AtlasTexture.new()
		at.atlas = hoja
		at.region = Rect2(i * 16, 0, 16, 16)
		sf.add_frame("caminar", at)
	_sprite = AnimatedSprite2D.new()
	_sprite.sprite_frames = sf
	_sprite.play("caminar")
	add_child(_sprite)

	_rayo_suelo = RayCast2D.new()
	_rayo_suelo.target_position = Vector2(0, 12)
	_rayo_suelo.collision_mask = 1
	add_child(_rayo_suelo)

	_zona_contacto = Area2D.new()
	_zona_contacto.collision_layer = 0
	_zona_contacto.collision_mask = 2
	_zona_contacto.add_child(_forma(Vector2(12, 12), Vector2(0, 2)))
	add_child(_zona_contacto)


func _forma(tamano: Vector2, pos: Vector2) -> CollisionShape2D:
	var forma := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = tamano
	forma.shape = rect
	forma.position = pos
	return forma


func _physics_process(delta: float) -> void:
	if _derrotado:
		return
	if _congelado > 0.0:
		_congelado -= delta
		if _congelado <= 0.0:
			_sprite.modulate = Color.WHITE
			_sprite.play()
		return
	velocity.y = minf(velocity.y + 760.0 * delta, 340.0)
	velocity.x = _direccion * velocidad
	move_and_slide()

	_rayo_suelo.position = Vector2(_direccion * 7, 0)
	_rayo_suelo.force_raycast_update()
	if is_on_wall() or (is_on_floor() and not _rayo_suelo.is_colliding()):
		_direccion *= -1
	_sprite.flip_h = _direccion > 0  # el dibujo mira a la izquierda

	for cuerpo in _zona_contacto.get_overlapping_bodies():
		if cuerpo.has_method("tocar_enemigo"):
			cuerpo.tocar_enemigo(self)


func recibir_dano(cantidad: int) -> void:
	if _derrotado:
		return
	vida -= cantidad
	Juego.sonido("golpe")
	_sprite.modulate = Color(4, 4, 4)
	create_tween().tween_property(_sprite, "modulate",
		Color(0.6, 0.8, 1.0) if _congelado > 0.0 else Color.WHITE, 0.15)
	if vida <= 0:
		_derrotar()


func _derrotar() -> void:
	_derrotado = true
	remove_from_group("enemigos")
	collision_layer = 0
	_zona_contacto.set_deferred("monitoring", false)
	Efectos.texto_flotante(get_parent(), global_position + Vector2(0, -10),
		FRASES_DERROTA.pick_random(), Color("ffd166"), 6)
	Efectos.polvo(get_parent(), global_position, Color("fbfbf2"), 8)
	var t := create_tween()
	t.tween_property(self, "scale", Vector2(1.4, 0.2), 0.15)
	t.parallel().tween_property(self, "modulate:a", 0.0, 0.2)
	t.tween_callback(queue_free)


## Duda Existencial de Mariel: se queda quieto pensando.
func congelar(segundos: float) -> void:
	if _derrotado:
		return
	_congelado = segundos
	_sprite.modulate = Color(0.6, 0.8, 1.0)
	_sprite.pause()
	Efectos.texto_flotante(get_parent(), global_position + Vector2(0, -10), "¿...?", Color("cfe8ff"), 6)
