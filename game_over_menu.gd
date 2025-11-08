extends CanvasLayer

func _ready():
	visible = true 
	process_mode = Node.PROCESS_MODE_ALWAYS

func show_game_over():
	get_tree().paused = true
	visible = true

func _on_retry_button_pressed() -> void:
	get_tree().paused = false
	await get_tree().create_timer(0.02).timeout
	var err = get_tree().change_scene_to_file("res://Jueguito/Main.tscn")


func _on_main_menu_button_pressed() -> void:
	get_tree().paused = false
	await get_tree().create_timer(0.02).timeout
	var err = get_tree().change_scene_to_file("res://Jueguito/main_menu.tscn")


func _on_quit_button_pressed() -> void:
	get_tree().quit()
