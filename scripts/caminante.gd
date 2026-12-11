class_name Caminante
extends CharacterBody2D
## El personaje principal caminando por el mapa y por dentro de las casas
## (vista desde arriba: se mueve en las 4 direcciones, sin saltar).

const VELOCIDAD := 78.0

var bloqueado := false  # true mientras hay un menú abierto
var _sprite: AnimatedSprite2D


func _ready() -> void:
	collision_layer = 2
	collision_mask = 1
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	var forma := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(10, 5)
	forma.shape = rect
	forma.position = Vector2(0, 5)  # solo los pies chocan
	add_child(forma)
	_sprite = AnimatedSprite2D.new()
	add_child(_sprite)
	_al_cambiar_personaje(Juego.personaje_actual())
	Juego.personaje_cambiado.connect(_al_cambiar_personaje)


## Punto de los pies: es el que se usa para saber si estás frente a una puerta.
func pies() -> Vector2:
	return global_position + Vector2(0, 6)


func _physics_process(_delta: float) -> void:
	var dir := Vector2.ZERO
	if not bloqueado:
		dir = Input.get_vector("izquierda", "derecha", "arriba", "abajo")
		_revisar_cambio_de_personaje()
	velocity = dir * VELOCIDAD
	move_and_slide()
	if dir.x != 0.0:
		_sprite.flip_h = dir.x < 0.0
	_sprite.play("correr" if dir != Vector2.ZERO else "quieto")


func _revisar_cambio_de_personaje() -> void:
	if Input.is_action_just_pressed("personaje_siguiente"):
		Juego.cambiar_personaje(1)
	elif Input.is_action_just_pressed("personaje_anterior"):
		Juego.cambiar_personaje(-1)
	for i in Juego.personajes.size():
		if InputMap.has_action("personaje_%d" % (i + 1)) \
				and Input.is_action_just_pressed("personaje_%d" % (i + 1)):
			Juego.elegir_personaje(i)


func _al_cambiar_personaje(d: Dictionary) -> void:
	_sprite.sprite_frames = Jugador.animaciones(d["id"])
	_sprite.play("quieto")
	if is_inside_tree():
		Efectos.polvo(get_parent(), global_position, Color.WHITE, 8)
