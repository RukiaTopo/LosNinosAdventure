class_name Efectos
extends RefCounted
## Pequeños efectos visuales reutilizables (texto flotante, polvo...).


static func etiqueta(texto: String, tamano: int, color: Color) -> Label:
	var l := Label.new()
	l.text = texto
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", tamano)
	l.add_theme_color_override("font_color", color)
	l.add_theme_color_override("font_outline_color", Color("1b1428"))
	l.add_theme_constant_override("outline_size", 2)
	return l


## Texto que sube y se desvanece, centrado en `pos`.
static func texto_flotante(padre: Node, pos: Vector2, texto: String,
		color := Color.WHITE, tamano := 7) -> void:
	var l := etiqueta(texto, tamano, color)
	l.size = Vector2(160, tamano + 4)
	l.position = pos - Vector2(80, tamano)
	l.z_index = 50
	padre.add_child(l)
	var t := l.create_tween()
	t.tween_property(l, "position:y", l.position.y - 14, 0.9)
	t.parallel().tween_property(l, "modulate:a", 0.0, 0.9).set_delay(0.4)
	t.tween_callback(l.queue_free)


## Puñado de partículas cuadradas que saltan en todas direcciones.
static func polvo(padre: Node, pos: Vector2, color: Color, cantidad := 6) -> void:
	for i in cantidad:
		var p := ColorRect.new()
		p.color = color
		p.size = Vector2(2, 2)
		p.position = pos
		p.z_index = 40
		padre.add_child(p)
		var destino := pos + Vector2(randf_range(-12, 12), randf_range(-14, 4))
		var t := p.create_tween()
		t.tween_property(p, "position", destino, 0.35).set_ease(Tween.EASE_OUT)
		t.parallel().tween_property(p, "modulate:a", 0.0, 0.35)
		t.tween_callback(p.queue_free)
