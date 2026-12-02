class_name Meta
extends Area2D
## Bandera de llegada: al tocarla se completa el nivel.

signal alcanzada

var _usada := false


func _ready() -> void:
	collision_layer = 0
	collision_mask = 2
	var forma := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(10, 32)
	forma.shape = rect
	add_child(forma)
	var sprite := Sprite2D.new()
	sprite.texture = preload("res://assets/sprites/meta.png")
	add_child(sprite)
	body_entered.connect(_al_tocar)


func _al_tocar(cuerpo: Node) -> void:
	if _usada or not cuerpo is Jugador:
		return
	_usada = true
	cuerpo.ganar()
	alcanzada.emit()
