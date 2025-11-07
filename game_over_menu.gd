extends CanvasLayer

func _ready():
	visible = false  
	process_mode = Node.PROCESS_MODE_ALWAYS

func show_game_over():
	get_tree().paused = true
	visible = true

func _on_Reiniciar_pressed():
	get_tree().paused = false
	get_tree().reload_current_scene()

func _on_MenuPrincipal_pressed():
	get_tree().paused = false
	get_tree().change_scene_to_file("res://Jueguito/main_menu.tscn")  # cambia la ruta si tu menú principal está en otra carpeta

func _on_Salir_pressed():
	get_tree().quit()
