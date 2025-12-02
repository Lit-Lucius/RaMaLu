extends CharacterBody2D

@export var speed := 700.0
@export var acceleration := 8.0

@export var limit_left := 0.0
@export var limit_right := 3000.0

var velocity_x := 0.0

@onready var notifier := $VisibleOnScreenNotifier2D

func _ready():
	$Sprite2D.modulate = Color(1,1,1,0.3)


func _physics_process(delta):
	if not notifier.is_on_screen():
		return

	# Llamada correcta a la función
	_process_keyboard_move(delta)

	# Movimiento manual horizontal
	var motion := Vector2(velocity_x * delta, 0)

	var collision := move_and_collide(motion)
	if collision:
		global_position += collision.get_remainder()
		velocity_x = 0


func _process_keyboard_move(delta):
	var input_x = Input.get_action_strength("ui_right") - Input.get_action_strength("ui_left")

	var target_velocity = input_x * speed

	velocity_x = lerp(velocity_x, target_velocity, acceleration * delta)

	# límites
	var new_pos_x = global_position.x + velocity_x * delta
	if new_pos_x < limit_left or new_pos_x > limit_right:
		velocity_x = 0
