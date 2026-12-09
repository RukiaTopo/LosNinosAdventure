class_name Vigilante
extends Node2D
## "El Supervisor": un ojo gigante que vigila una zona del nivel.
## Si te ve (y no estás camuflado con Cris), te manda de vuelta al punto de control.

const ANCHO_ZONA := 16  # bloques que vigila hacia la derecha

var _ojo: Sprite2D
var _zona: Area2D
var _franja: ColorRect
var _arriba := 112.0  # cuánto vigila hacia arriba desde el ojo
var _alto := 224.0


## Vigila solo el pasillo donde está (de techo a suelo).
func configurar(arriba: float, abajo: float) -> void:
	_arriba = arriba
	_alto = arriba + abajo


func _ready() -> void:
	var ancho := ANCHO_ZONA * 16.0
	# Franja roja translúcida: muestra lo que vigila
	_franja = ColorRect.new()
	_franja.color = Color(1, 0.2, 0.3, 0.14)
	_franja.position = Vector2(8, -_arriba)
	_franja.size = Vector2(ancho, _alto)
	_franja.z_index = -1
	add_child(_franja)

	_zona = Area2D.new()
	_zona.collision_layer = 0
	_zona.collision_mask = 2
	var forma := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(ancho, _alto)
	forma.shape = rect
	forma.position = Vector2(8 + ancho / 2.0, -_arriba + _alto / 2.0)
	_zona.add_child(forma)
	add_child(_zona)

	_ojo = Sprite2D.new()
	_ojo.texture = preload("res://assets/sprites/vigilante.png")
	_ojo.region_enabled = true
	_ojo.region_rect = Rect2(0, 0, 16, 16)
	_ojo.scale = Vector2(2, 2)
	_ojo.position = Vector2(8 + ancho / 2.0, 0)
	add_child(_ojo)
	var t := _ojo.create_tween().set_loops()
	t.tween_property(_ojo, "position:x", 8 + ancho * 0.25, 1.6).set_trans(Tween.TRANS_SINE)
	t.tween_property(_ojo, "position:x", 8 + ancho * 0.75, 1.6).set_trans(Tween.TRANS_SINE)


func _physics_process(_delta: float) -> void:
	var visto := false
	var confundido := false
	for cuerpo in _zona.get_overlapping_bodies():
		if cuerpo is Jugador and _dentro(cuerpo.global_position.x):
			if cuerpo.esta_camuflado():
				confundido = true
			else:
				visto = true
				_atrapar(cuerpo)
	_ojo.region_rect = Rect2(16 if confundido else 0, 0, 16, 16)
	_franja.color.a = 0.3 if visto else 0.14


## Comprueba la posición actual (la lista de solapes es del cuadro anterior).
func _dentro(x: float) -> bool:
	var inicio := global_position.x + 8.0
	return x >= inicio and x <= inicio + ANCHO_ZONA * 16.0


func _atrapar(j: Jugador) -> void:
	Juego.sonido("alarma")
	var nivel := get_tree().get_first_node_in_group("nivel")
	if nivel:
		nivel.volver_a_control(j, "¡TE VI! Vuelve a la fila.")
