extends Node2D

@export var main_menu: PackedScene
@export var levels: Array[PackedScene]

# -1 significa que aún no se ha cargado ningún nivel
var current_level: int = -1

# Carga un nivel por índice y actualiza current_level
func load_level(index: int) -> void:
	if index >= 0 and index < levels.size():
		current_level = index
		get_tree().change_scene_to_packed(levels[current_level])
	else:
		push_error("Índice de nivel inválido: " + str(index))

# Recargar el nivel actual (para Retry)
func reload_current_level() -> void:
	if current_level >= 0 and current_level < levels.size():
		get_tree().change_scene_to_packed(levels[current_level])
	else:
		push_error("No hay nivel cargado para recargar.")

# Avanzar al siguiente nivel
func go_next_level() -> void:
	if current_level + 1 < levels.size():
		load_level(current_level + 1)
	else:
		go_to_credits()

# Volver al menú principal
func go_to_main_menu() -> void:
	get_tree().change_scene_to_packed(main_menu)

# Créditos / fin de juego
func go_to_credits() -> void:
	print("¡Fin del juego! Aquí iría la escena de créditos.")
