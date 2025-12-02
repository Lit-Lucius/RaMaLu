extends Node

@export var main_menu: PackedScene
@export var levels: Array[PackedScene]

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
		go_to_credits()

func go_to_main_menu():
	get_tree().change_scene_to_packed(main_menu)

func go_to_credits():
	print("¡Fin del juego! Aquí iría la escena de créditos.")
