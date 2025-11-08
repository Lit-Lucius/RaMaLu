extends CharacterBody2D

var velocidad = 40
var aceleracion = 50
var gravedad = 150
var gravedad_invertida = false

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

func _ready() -> void:
	sprite.play("walk")

func _physics_process(delta: float) -> void:
	if gravedad_invertida:
		velocity.y -= gravedad * delta
	else:
		velocity.y += gravedad * delta

	if Input.is_action_just_pressed("Cambiar gravedad") and (is_on_floor() or is_on_ceiling()):
		gravedad_invertida = !gravedad_invertida
		velocity.y = 0
		sprite.scale.y = -1 if gravedad_invertida else 1

	velocity.x = move_toward(velocity.x, velocidad, aceleracion * delta)
	move_and_slide()

	if not sprite.is_playing():
		sprite.play("walk")

func tomar_daño():
	print("Cambiando a Game Over")
	die()

func die():
	get_tree().change_scene_to_file("res://game_over_menu.tscn")
