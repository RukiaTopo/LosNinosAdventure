extends Node
## Captura pantallas de un nivel en varios puntos (para pruebas).
## Uso: godot res://tools/captura_nivel.tscn -- <nivel> <carpeta> x,y x,y ...
var _carpeta := ""
var _puntos := []
var _frame := 0


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	Juego.nivel_actual = int(args[0])
	_carpeta = args[1]
	for a in args.slice(2):
		var p = a.split(",")
		_puntos.append(Vector2(float(p[0]) * 16 + 8, float(p[1]) * 16 + 8))
	add_child(load("res://scenes/main.tscn").instantiate())


func _physics_process(_d: float) -> void:
	_frame += 1
	var j = get_tree().get_first_node_in_group("jugador")
	if j == null:
		return
	var i := _frame / 50
	if i >= _puntos.size():
		get_tree().quit()
		return
	if _frame % 50 == 5:
		j.teletransportar(_puntos[i])
	if _frame % 50 == 45:
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(
			"%s/n%d_%02d.png" % [_carpeta, Juego.nivel_actual, i])
