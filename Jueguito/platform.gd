extends CharacterBody2D

@export var speed := 400.0
@export var acceleration := 8.0

@export var limit_left := 0.0
@export var limit_right := 1024.0

var velocity_x := 0.0

@onready var notifier := $VisibleOnScreenNotifier2D

func _physics_process(delta):
	if not _is_on_camera():
		return

	_process_keyboard_move(delta)

	# si pega contra pared, limpiamos velocidad
	if is_on_wall():
		velocity_x = 0.0

	velocity = Vector2(velocity_x, 0.0)
	move_and_slide()

func _process(_delta):
	if _is_on_camera():
		modulate = Color.WHITE
	else:
		modulate = Color.RED

func _is_on_camera() -> bool:
	return notifier.is_on_screen()

# --- Movimiento con teclado (suave) ---
func _process_keyboard_move(delta):
	var input_x = Input.get_action_strength("ui_right") - Input.get_action_strength("ui_left")

	var target_velocity = input_x * speed
	velocity_x = lerp(velocity_x, target_velocity, acceleration * delta)

	# respetar límites manuales:
	var new_pos_x = global_position.x + velocity_x * delta
	if new_pos_x < limit_left or new_pos_x > limit_right:
		velocity_x = 0.0

	# ---- ESTA LINEA ES LO QUE FALTABA ----
	global_position.x += velocity_x * delta   # <-- aplicas el movimiento
