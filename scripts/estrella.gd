class_name Estrella
extends Area2D
## Estrella coleccionable. Si es "secreta" está oculta hasta que la
## Auditoría de Pavito la revela.

var secreta := false
var _sprite: Sprite2D


func _ready() -> void:
	collision_layer = 0
	collision_mask = 2
	var forma := CollisionShape2D.new()
	var circulo := CircleShape2D.new()
	circulo.radius = 5.0
	forma.shape = circulo
	add_child(forma)
	_sprite = Sprite2D.new()
	_sprite.texture = preload("res://assets/sprites/items.png")
	_sprite.region_enabled = true
	_sprite.region_rect = Rect2(0, 0, 8, 8)
	add_child(_sprite)
	var t := _sprite.create_tween().set_loops()
	t.tween_property(_sprite, "position:y", -2.0, 0.5).set_trans(Tween.TRANS_SINE)
	t.tween_property(_sprite, "position:y", 0.0, 0.5).set_trans(Tween.TRANS_SINE)
	body_entered.connect(_al_tocar)
	add_to_group("estrellas")
	if secreta:
		add_to_group("secretos")
		visible = false
		monitoring = false


func revelar() -> void:
	if visible:
		return
	remove_from_group("secretos")
	visible = true
	set_deferred("monitoring", true)
	Efectos.polvo(get_parent(), global_position, Color("ffd23f"), 8)


func _al_tocar(cuerpo: Node) -> void:
	if cuerpo is Jugador:
		Juego.sumar_estrella()
		Efectos.polvo(get_parent(), global_position, Color("ffd23f"), 5)
		queue_free()
