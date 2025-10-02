extends CharacterBody2D

var velocidad = 50
var aceleracion = 50
var gravedad = 150
var gravedad_invertida = false

@onready var animation_tree: AnimationTree = $AnimationTree
@onready var playback: AnimationNodeStateMachinePlayback = animation_tree["parameters/playback"]

func _physics_process(delta: float) -> void:
	if gravedad_invertida:
		velocity.y -= gravedad * delta
	else:
		velocity.y += gravedad * delta

	if Input.is_action_just_pressed("Cambiar gravedad") and (is_on_ceiling() or is_on_floor()):
		gravedad_invertida = !gravedad_invertida
		velocity.y = 0

	velocity.x = move_toward(velocity.x, velocidad, aceleracion * delta)

	if gravedad_invertida:
		move_and_slide()
	else:
		move_and_slide()

	
