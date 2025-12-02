extends CharacterBody2D

@export var velocidad: float = 35.0
@export var direccion: int = 1

@export var gravedad: float = 500.0
@export var vel_caida_max: float = 1200.0

@export var invertido: bool = false  # true = camina pegado al techo

@onready var raycast_piso = $RayCast_Piso
@onready var raycast_pared = $RayCast_Pared
@onready var sprite = $AnimatedSprite2D
@onready var hurt_box = $HurtBox

func _ready() -> void:
	# Invertir raycast y sprite si está en modo invertido
	if invertido:
		var p = raycast_piso.target_position
		p.y = -abs(p.y)
		raycast_piso.target_position = p
		sprite.flip_v = true

	# asegurar que el hurt_box esté en modo de monitoreo
	if hurt_box:
		hurt_box.monitoring = true
		hurt_box.monitorable = true
		if not hurt_box.is_connected("body_entered", Callable(self, "_on_HurtBox_body_entered")):
			hurt_box.connect("body_entered", Callable(self, "_on_HurtBox_body_entered"))
		print("[Enemy] HurtBox listo. monitoring:", hurt_box.monitoring, "monitorable:", hurt_box.monitorable)
	else:
		printerr("[Enemy] NO se encontró HurtBox!")

func _physics_process(delta: float) -> void:
	# Gravedad
	if invertido:
		velocity.y -= gravedad * delta
	else:
		velocity.y += gravedad * delta
	velocity.y = clamp(velocity.y, -vel_caida_max, vel_caida_max)

	# Movimiento horizontal
	velocity.x = direccion * velocidad

	move_and_slide()

	# --- GIRO POR PARED ---
	if raycast_pared and raycast_pared.is_colliding():
		_girar()

	# --- GIRO POR FALTA DE PISO / TECHO ---
	if raycast_piso and not raycast_piso.is_colliding():
		_girar()

	# Animación
	if not sprite.is_playing():
		sprite.play("walk")

	# --- FALLBACK: revisar bodies superpuestos en hurt_box ---
	if hurt_box:
		for b in hurt_box.get_overlapping_bodies():
			_try_apply_damage_to_node(b)

func _girar() -> void:
	direccion *= -1
	sprite.flip_h = not sprite.flip_h

	# Cambiar lado de raycasts si existen
	if raycast_pared:
		var p = raycast_pared.position
		p.x *= -1
		raycast_pared.position = p
	if raycast_piso:
		var p = raycast_piso.position
		p.x *= -1
		raycast_piso.position = p

# ----------------------------
#   DETECCIÓN DE DAÑO (SEÑAL)
# ----------------------------
func _on_HurtBox_body_entered(body: Node) -> void:
	_try_apply_damage_to_node(body)

func _try_apply_damage_to_node(node: Node) -> void:
	var objetivo := node
	while objetivo != null and not objetivo.has_method("tomar_daño"):
		objetivo = objetivo.get_parent()
	if objetivo == null:
		return
	objetivo.tomar_daño()
