extends CharacterBody2D

# --- Variables de movimiento ---
var velocidad = 50
var aceleracion = 50
var gravedad = 150
var gravedad_invertida = false

# --- Referencias a animaciones ---
@onready var animation_tree: AnimationTree = $AnimationTree
@onready var playback: AnimationNodeStateMachinePlayback = animation_tree["parameters/playback"]

func _physics_process(delta: float) -> void:
	# --- Aplicar gravedad ---
	if gravedad_invertida:
		velocity.y -= gravedad * delta
	else:
		velocity.y += gravedad * delta

	# --- Cambiar gravedad ---
	if Input.is_action_just_pressed("Cambiar gravedad") and (is_on_ceiling() or is_on_floor()):
		gravedad_invertida = !gravedad_invertida
		velocity.y = 0

	# --- Movimiento horizontal constante ---
	velocity.x = move_toward(velocity.x, velocidad, aceleracion * delta)
	move_and_slide()

	# --- Detectar si se cayó del mundo ---
	if global_position.y > 800 or global_position.y < -800:
		tomar_dano()

# --- Lógica de daño / muerte ---
func tomar_dano():
	queue_free()
