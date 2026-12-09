extends Node
## Abre directamente un nivel (para pruebas): godot res://tools/abrir_nivel.tscn -- <n>
func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	Juego.nivel_actual = int(args[0]) if args.size() > 0 else 1
	add_child(load("res://scenes/main.tscn").instantiate())
