
extends CharacterBody2D

@export var velocidad: float = 35.0
var direccion: int = 1  # 1 = derecha, -1 = izquierda
var puede_girar: bool = true  # Para evitar giros infinitos
var tiempo_retraso_giro: float = 0.2  # segundos

@onready var raycast_piso: RayCast2D = $RayCast_Piso
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var hurt_box: Area2D = $HurtBox

func _ready() -> void:
	if not hurt_box.is_connected("body_entered", Callable(self, "_on_HurtBox_body_entered")):
		hurt_box.connect("body_entered", Callable(self, "_on_HurtBox_body_entered"))

func _physics_process(delta: float) -> void:
	velocity.x = direccion * velocidad
	move_and_slide()

	# --- Detectar borde o pared ---
	if puede_girar and (not raycast_piso.is_colliding() or is_on_wall()):
		_girar()

	# --- Animación ---
	if not sprite.is_playing():
		sprite.play("walk")

# --- Gira de dirección y espera un poco antes de permitir otro giro ---
func _girar() -> void:
	puede_girar = false
	direccion *= -1
	sprite.flip_h = not sprite.flip_h
	await get_tree().create_timer(tiempo_retraso_giro).timeout
	puede_girar = true

# --- Daño al jugador ---
func _on_HurtBox_body_entered(body: Node) -> void:
	print("El HurtBox detectó:", body.name)
	if body is CharacterBody2D and body.has_method("tomar_daño"):  
		body.tomar_daño()
