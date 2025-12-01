class_name Player
extends CharacterBody2D

var velocidad := 40
var aceleracion := 50
var gravedad := 150
var gravedad_invertida := false

var direccion := 1        # 1 = derecha, -1 = izquierda
var puede_girar := true
var cooldown_giro := 0.15

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var left_area: Area2D = $Left
@onready var right_area: Area2D = $Right

func _ready() -> void:
	# Aseguramos que los Area2D estén en modo de monitoreo (por si no lo pusiste en el editor)
	if left_area:
		left_area.monitoring = true
	if right_area:
		right_area.monitoring = true

	# intenta conectar señales si no están conectadas (opcional)
	if left_area and not left_area.is_connected("body_entered", Callable(self, "_on_Left_body_entered")):
		left_area.connect("body_entered", Callable(self, "_on_Left_body_entered"))
	if right_area and not right_area.is_connected("body_entered", Callable(self, "_on_Right_body_entered")):
		right_area.connect("body_entered", Callable(self, "_on_Right_body_entered"))

	if sprite:
		sprite.play("walk")

func _physics_process(delta: float) -> void:
	# gravedad
	if gravedad_invertida:
		velocity.y -= gravedad * delta
	else:
		velocity.y += gravedad * delta

	# cambiar gravedad
	if Input.is_action_just_pressed("Cambiar gravedad") and (is_on_floor() or is_on_ceiling()):
		gravedad_invertida = !gravedad_invertida
		velocity.y = 0
		sprite.scale.y = -1 if gravedad_invertida else 1

	# movimiento
	velocity.x = move_toward(velocity.x, direccion * velocidad, aceleracion * delta)
	move_and_slide()

	# comprobación por polling (funciona aunque las señales no estén conectadas)
	_check_wall_areas()

	if not sprite.is_playing():
		sprite.play("walk")


# POLLING: revisa los overlapped bodies de las areas
func _check_wall_areas() -> void:
	# si no podemos girar, salir
	if not puede_girar:
		return

	# Si vamos hacia la izquierda, solo interesa LEFT
	if direccion == -1 and left_area:
		var list := left_area.get_overlapping_bodies()
		for b in list:
			if _is_real_wall(b):
				_girar_derecha()
				return

	# Si vamos hacia la derecha, solo interesa RIGHT
	if direccion == 1 and right_area:
		var list := right_area.get_overlapping_bodies()
		for b in list:
			if _is_real_wall(b):
				_girar_izquierda()
				return


# Señales (por si quedaron conectadas)
func _on_Left_body_entered(body: Node) -> void:
	if puede_girar and direccion == -1 and _is_real_wall(body):
		_girar_derecha()

func _on_Right_body_entered(body: Node) -> void:
	if puede_girar and direccion == 1 and _is_real_wall(body):
		_girar_izquierda()


# heurística para aceptar algo como "pared"
func _is_real_wall(body: Node) -> bool:
	if body == null:
		return false
	# prioridad: TileMap
	if body is TileMap:
		return true
	# luego grupo named 'pared'
	if body.is_in_group("pared"):
		return true
	# fallback por nombre (por compatibilidad): tiles, wall, plataforma, etc.
	var n := str(body.name).to_lower()
	if n.find("tile") != -1 or n.find("wall") != -1 or n.find("plata") != -1:
		return true
	return false


# GIROS con cooldown
func _girar_derecha() -> void:
	puede_girar = false
	direccion = 1
	sprite.flip_h = false
	print("[Player] Giro -> derecha")
	await get_tree().create_timer(cooldown_giro).timeout
	puede_girar = true

func _girar_izquierda() -> void:
	puede_girar = false
	direccion = -1
	sprite.flip_h = true
	print("[Player] Giro -> izquierda")
	await get_tree().create_timer(cooldown_giro).timeout
	puede_girar = true


# Daño / muerte (tu lógica)
func tomar_daño():
	print("Cambiando a Game Over")
	die()

func die():
	get_tree().change_scene_to_file("res://game_over_menu.tscn")
