extends StaticBody2D

var is_selected := false
var offset := Vector2.ZERO

@export var speed := 200.0
@export var use_mouse_control := true 

@export var limit_left := 0.0
@export var limit_right := 1024.0
@export var limit_top := 0.0
@export var limit_bottom := 600.0

func _input(event):
	if not use_mouse_control:
		return

	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				if get_global_rect().has_point(event.position):
					is_selected = true
					offset = global_position - event.position
			else:
				is_selected = false

func _process(delta):
	if use_mouse_control:
		_process_mouse_move()
	else:
		_process_keyboard_move(delta)


func _process_mouse_move():
	if is_selected:
		var new_pos = get_viewport().get_mouse_position() + offset
		new_pos.x = clamp(new_pos.x, limit_left, limit_right)
		new_pos.y = clamp(new_pos.y, limit_top, limit_bottom)
		global_position = new_pos


func _process_keyboard_move(delta):
	var input_vec = Vector2(
		Input.get_action_strength("ui_right") - Input.get_action_strength("ui_left"),
		Input.get_action_strength("ui_down") - Input.get_action_strength("ui_up")
	)
	var new_pos = global_position + input_vec * speed * delta
	new_pos.x = clamp(new_pos.x, limit_left, limit_right)
	new_pos.y = clamp(new_pos.y, limit_top, limit_bottom)
	global_position = new_pos
# Función auxiliar: detectar el área clickeable (depende del Sprite)
func get_global_rect() -> Rect2:
	var sprite := $Sprite2D
	var tex_size = sprite.texture.get_size() * sprite.scale
	return Rect2(global_position - tex_size / 2, tex_size)
	
