extends CharacterBody2D

var is_selected := false
var offset := Vector2.ZERO

@export var speed := 400.0
@export var acceleration := 8.0     # Qué tan rápido acelera
@export var use_mouse_control := false

@export var limit_left := 0.0
@export var limit_right := 1024.0

var velocity_x := 0.0   # Velocidad actual en X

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

# --- Movimiento con mouse ---
func _process_mouse_move():
	if is_selected:
		var new_pos = get_viewport().get_mouse_position() + offset
		new_pos.x = clamp(new_pos.x, limit_left, limit_right)
		global_position.x = new_pos.x

# --- Movimiento con teclado (suave) ---
func _process_keyboard_move(delta):
	var input_x = Input.get_action_strength("ui_right") - Input.get_action_strength("ui_left")

	# Interpolamos suavemente la velocidad hacia el objetivo
	var target_velocity = input_x * speed
	velocity_x = lerp(velocity_x, target_velocity, acceleration * delta)

	# Movemos la plataforma según la velocidad interpolada
	var new_pos_x = global_position.x + velocity_x * delta
	global_position.x = clamp(new_pos_x, limit_left, limit_right)

# --- Detectar clic sobre el sprite ---
func get_global_rect() -> Rect2:
	var sprite := $Sprite2D
	var tex_size = sprite.texture.get_size() * sprite.scale
	return Rect2(global_position - tex_size / 2, tex_size)
