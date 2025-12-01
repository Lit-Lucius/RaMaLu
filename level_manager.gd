extends Node2D

@export var main_menu: PackedScene
@export var levels: Array[PackedScene]

var current_level = -1

func go_next_level():
	current_level += 1
	if levels.size() > current_level:
		get_tree().change_scene_to_packed(levels[current_level])
	else:
		go_to_credits()
		
func go_to_main_menu():
	pass
	
func go_to_credits():
	pass
