extends Control

@onready var start_button: Button = %StartButton 
@onready var quit_button: Button = %QuitButton

func _ready() -> void:
	start_button.pressed.connect(_on_start_pressed)
	quit_button.pressed.connect(_on_quit_pressed)

func _on_start_pressed():
	get_tree().paused = false
	LevelManager.go_next_level()
	
func _on_quit_pressed():
	get_tree().quit()	
	
