extends Control

func _ready():
	await get_tree().create_timer(2.0).timeout
	LevelManager.go_to_credits()
