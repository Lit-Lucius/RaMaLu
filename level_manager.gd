extends Node

@export var main_menu: PackedScene
@export var levels: Array[PackedScene]
@export var you_won_scene: PackedScene     # Escena YOU WON
@export var credits_scene: PackedScene     # Escena Créditos

var current_level := 0

func start_game():
	current_level = 0
	load_level(current_level)

func load_level(idx: int):
	current_level = idx
	get_tree().change_scene_to_packed(levels[current_level])

func reload_current_level():
	load_level(current_level)

func go_next_level():
	if current_level + 1 < levels.size():
		load_level(current_level + 1)
	else:
		_show_you_won()

func _show_you_won():
	get_tree().change_scene_to_packed(you_won_scene)

func go_to_main_menu():
	get_tree().change_scene_to_packed(main_menu)

func go_to_credits():
	get_tree().change_scene_to_packed(credits_scene)
