extends Node2D

@export var fade_speed := 1.2    # velocidad del fade (1.0 ~= 1s)
var alpha := 1.0
var player_in_zone := false

var sprite := null
var area := null
var notifier := null

func _ready():
	# buscar sprite de forma segura (soporta varios nombres)
	if has_node("Sprite2D"):
		sprite = $Sprite2D
	elif has_node("Pincho1"):
		sprite = $Pincho1
	elif has_node("Sprite"):
		sprite = $Sprite
	else:
		sprite = null
		push_warning("Spike: no se encontró un Sprite hijo llamado Sprite2D / Pincho1 / Sprite.")

	# inicializar visibilidad/alpha si existe sprite
	alpha = 1.0
	visible = true
	if sprite:
		sprite.modulate = Color(1, 1, 1, alpha)

	# buscar Area2D y conectar señales (sin usar is_connected con firma incorrecta)
	if has_node("Area2D"):
		area = $Area2D
		# conectar señales (connect acepta Callable en Godot 4)
		# si se conectan varias veces, no es crítico — solo duplicaría callbacks
		area.connect("body_entered", Callable(self, "_on_body_entered"))
		area.connect("body_exited", Callable(self, "_on_body_exited"))
	else:
		push_warning("Spike: no se encontró Area2D hijo. La interacción por cercanía no funcionará.")

	# notifier opcional (si lo tienes como hijo)
	if has_node("VisibleOnScreenNotifier2D"):
		notifier = $VisibleOnScreenNotifier2D

func _physics_process(delta):
	# si hay notifier y no está en pantalla, salimos
	if notifier and not notifier.is_on_screen():
		return

	# si el jugador está en zona y aprieta S (acción 'fade_spike'), reiniciamos el fade
	if player_in_zone and Input.is_action_just_pressed("fade_spike"):
		alpha = 1.0
		visible = true
		if sprite:
			sprite.modulate = Color(1,1,1,alpha)

	# aplicar fade cuando alpha > 0
	if alpha > 0.0:
		alpha -= delta * fade_speed
		alpha = max(alpha, 0.0)
		if sprite:
			sprite.modulate = Color(1, 1, 1, alpha)

		if alpha == 0.0:
			visible = false
			if area:
				area.monitoring = false
				area.set_deferred("monitoring", false)

# señales del Area2D
func _on_body_entered(body):
	if not body:
		return
	# detecta por grupo 'player', por clase RigidBody2D o por nombre exacto
	if body.is_in_group("player") or (body is RigidBody2D) or (body.name == "RigidBody2D"):
		player_in_zone = true

func _on_body_exited(body):
	if not body:
		return
	if body.is_in_group("player") or (body is RigidBody2D) or (body.name == "RigidBody2D"):
		player_in_zone = false
