extends TileMapLayer

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("escape"):
		get_tree().quit()

func _ready() -> void:
	var cam = $PP/Camera2D   
	cam.zoom = Vector2(4, 4) 
