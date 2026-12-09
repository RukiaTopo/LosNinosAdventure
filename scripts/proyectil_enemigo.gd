class_name ProyectilEnemigo
extends Area2D
## Proyectil que lanzan las jefas (comida de Clau, código de Mariel).
## Daña al jugador y desaparece al chocar con el mundo.

const TEXTURA := preload("res://assets/sprites/proyectiles.png")

var velocidad := Vector2.ZERO
var gravedad := 0.0
var duracion := 3.0
var cuadro := 6
var texto := ""
var color_texto := Color("3fbf6f")
var al_aterrizar := Callable()  # se llama con la posición al chocar con el mundo


func _ready() -> void:
	collision_layer = 0
	collision_mask = 1 | 2  # mundo + jugador
	var forma := CollisionShape2D.new()
	var circulo := CircleShape2D.new()
	circulo.radius = 3.5
	forma.shape = circulo
	add_child(forma)
	if texto != "":
		var l := Efectos.etiqueta(texto, 7, color_texto)
		l.size = Vector2(30, 11)
		l.position = Vector2(-15, -7)
		add_child(l)
	else:
		var s := Sprite2D.new()
		s.texture = TEXTURA
		s.region_enabled = true
		s.region_rect = Rect2(cuadro * 8, 0, 8, 8)
		add_child(s)
	body_entered.connect(_al_chocar)


func _physics_process(delta: float) -> void:
	velocidad.y += gravedad * delta
	position += velocidad * delta
	duracion -= delta
	if duracion <= 0.0:
		queue_free()


func _al_chocar(cuerpo: Node) -> void:
	if cuerpo is Jugador:
		cuerpo.recibir_dano(1, global_position)
	elif al_aterrizar.is_valid():
		al_aterrizar.call(global_position)
	queue_free()
