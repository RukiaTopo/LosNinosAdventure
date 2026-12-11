class_name Proyectil
extends Area2D
## Proyectil de un ataque básico (mirada, corcho, orbe, tiza, dado...).
## Su comportamiento viene de Jugador.ATAQUES.

const TEXTURA := preload("res://assets/sprites/proyectiles.png")

var _velocidad := Vector2.ZERO
var _gravedad := 0.0
var _duracion := 1.0
var _dano := 1
var _d20 := false
var _gira := false
var _cuadro := 0
var _direccion := 1
var _usado := false
var _texto := ""
var _color_texto := Color("3fbf6f")
var _atraviesa := false
var _golpeados := []
var _sprite: Sprite2D


func configurar(cfg: Dictionary, direccion: int) -> void:
	_direccion = direccion
	_velocidad = Vector2(cfg["velocidad"] * direccion, cfg.get("impulso", 0.0))
	_gravedad = cfg.get("gravedad", 0.0)
	_duracion = cfg["duracion"]
	_dano = cfg["dano"]
	_d20 = cfg.get("d20", false)
	_gira = cfg.get("gira", false)
	_cuadro = cfg["cuadros"].pick_random() if cfg.has("cuadros") else cfg.get("cuadro", 0)
	_texto = cfg["textos"].pick_random() if cfg.has("textos") else ""
	_color_texto = Color(cfg.get("color_texto", "3fbf6f"))
	_atraviesa = cfg.get("atraviesa", false)


func _ready() -> void:
	collision_layer = 8
	collision_mask = 1 | 4  # mundo + enemigos
	var forma := CollisionShape2D.new()
	var circulo := CircleShape2D.new()
	circulo.radius = 3.0
	forma.shape = circulo
	add_child(forma)
	if _texto != "":  # proyectil hecho de texto (código binario de Mariel)
		var l := Efectos.etiqueta(_texto, 7, _color_texto)
		l.size = Vector2(30, 11)
		l.position = Vector2(-15, -7)
		add_child(l)
	_sprite = Sprite2D.new()
	_sprite.texture = TEXTURA
	_sprite.region_enabled = true
	_sprite.region_rect = Rect2(_cuadro * 8, 0, 8, 8)
	_sprite.flip_h = _direccion < 0
	_sprite.visible = _texto == ""
	add_child(_sprite)
	body_entered.connect(_al_chocar)


func _physics_process(delta: float) -> void:
	_velocidad.y += _gravedad * delta
	position += _velocidad * delta
	if _gira:
		_sprite.rotation += 14.0 * delta * _direccion
	_duracion -= delta
	if _duracion <= 0.0:
		queue_free()


func _al_chocar(cuerpo: Node) -> void:
	if _usado:
		return
	# Las boletas de Anita atraviesan a los enemigos (pero no las paredes)
	if _atraviesa and cuerpo.has_method("recibir_dano"):
		if not cuerpo in _golpeados:
			_golpeados.append(cuerpo)
			cuerpo.recibir_dano(_dano)
		return
	_usado = true
	if cuerpo.has_method("recibir_dano"):
		var dano := _dano
		if _d20:
			dano = _tirar_d20()
		if dano > 0:
			cuerpo.recibir_dano(dano)
	queue_free()


## Topo: el daño depende de una tirada de d20.
func _tirar_d20() -> int:
	var tirada := randi_range(1, 20)
	var pos := global_position + Vector2(0, -12)
	if tirada == 20:
		Efectos.texto_flotante(get_parent(), pos, "¡20 CRÍTICO!", Color("ffd166"), 8)
		return 3
	if tirada == 1:
		Efectos.texto_flotante(get_parent(), pos, "¡Pifia! (1)", Color("aaaaaa"))
		return 0
	Efectos.texto_flotante(get_parent(), pos, str(tirada), Color.WHITE)
	return 1
