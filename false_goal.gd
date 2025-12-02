extends Node2D

func _process(delta):
	if Input.is_action_just_pressed("goal"):
		LevelManager.go_next_level()
