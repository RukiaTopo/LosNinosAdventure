class_name PuntoControl
extends Area2D
## Farol de punto de control: al tocarlo, aquí reapareces si pierdes.

signal activado(punto: PuntoControl)

var encendido := false
var _sprite: Sprite2D


func _ready() -> void:
	collision_layer = 0
	collision_mask = 2
	var forma := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(12, 16)
	forma.shape = rect
	add_child(forma)
	_sprite = Sprite2D.new()
	_sprite.texture = preload("res://assets/sprites/control.png")
	_sprite.region_enabled = true
	_sprite.region_rect = Rect2(0, 0, 16, 16)
	add_child(_sprite)
	body_entered.connect(_al_tocar)


func _al_tocar(cuerpo: Node) -> void:
	if encendido or not cuerpo is Jugador:
		return
	encendido = true
	_sprite.region_rect = Rect2(16, 0, 16, 16)
	Juego.sonido("control")
	Efectos.texto_flotante(get_parent(), global_position + Vector2(0, -14),
		"¡Punto de control!", Color("ffd23f"), 6)
	activado.emit(self)
