extends CharacterBody2D

var velocidad = 40
var aceleracion = 50
var gravedad = 150
var gravedad_invertida = false

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D  # Asegúrate del nombre exacto del nodo

func _ready() -> void:
	sprite.play("walk")  # Empieza caminando

func _physics_process(delta: float) -> void:
	# --- Aplicar gravedad ---
	if gravedad_invertida:
		velocity.y -= gravedad * delta
	else:
		velocity.y += gravedad * delta

	# --- Cambiar gravedad ---
	if Input.is_action_just_pressed("Cambiar gravedad") and (is_on_floor() or is_on_ceiling()):
		gravedad_invertida = !gravedad_invertida
		velocity.y = 0
		sprite.scale.y = -1 if gravedad_invertida else 1  # Dar vuelta al personaje

	# --- Movimiento constante horizontal ---
	velocity.x = move_toward(velocity.x, velocidad, aceleracion * delta)

	# --- Aplicar movimiento ---
	move_and_slide()

	# --- Asegurar que siempre esté animado caminando ---
	if not sprite.is_playing():
		sprite.play("walk")
	
	if Input.is_action_just_pressed("ui_down"):
		SpikeManager.trigger = true

 
