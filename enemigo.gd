extends CharacterBody2D

@export var velocidad: float = 35.0
var direccion: int = 1

@export var gravedad: float = 500.0
@export var vel_caida_max: float = 1200.0

@onready var raycast_piso = $RayCast_Piso
@onready var raycast_pared = $RayCast_Pared
@onready var sprite = $AnimatedSprite2D
@onready var hurt_box = $HurtBox

func _ready() -> void:
	# asegurar que el hurt_box esté en modo de monitoreo
	if hurt_box:
		hurt_box.monitoring = true
		hurt_box.monitorable = true
		# reconectar señal (evita que Godot desconecte al editar)
		if not hurt_box.is_connected("body_entered", Callable(self, "_on_HurtBox_body_entered")):
			hurt_box.connect("body_entered", Callable(self, "_on_HurtBox_body_entered"))
		print("[Enemy] HurtBox listo. monitoring:", hurt_box.monitoring, "monitorable:", hurt_box.monitorable)
	else:
		printerr("[Enemy] NO se encontró HurtBox!")

func _physics_process(delta: float) -> void:
	# Gravedad
	velocity.y += gravedad * delta
	velocity.y = clamp(velocity.y, -vel_caida_max, vel_caida_max)

	# Movimiento horizontal
	velocity.x = direccion * velocidad

	move_and_slide()

	# --- GIRO POR PARED ---
	if raycast_pared and raycast_pared.is_colliding():
		_girar()

	# --- GIRO POR FALTA DE PISO ---
	if raycast_piso and not raycast_piso.is_colliding():
		_girar()

	# Animación
	if not sprite.is_playing():
		sprite.play("walk")

	# --- FALLBACK: revisar bodies superpuestos en hurt_box (por si la señal no llega) ---
	if hurt_box:
		var overlapped :Array = hurt_box.get_overlapping_bodies()
		if overlapped.size() > 0:
			# debug: listar lo que está tocando el hurtbox
			for b in overlapped:
				# imprime tipo y nombre; ayuda a saber si es CollisionShape2D, Area2D, Player, etc.
				print("[Enemy][HurtBox] overlapping:", typeof(b), b, " name:", b.name)
				# intenta aplicar daño subiendo la jerarquía
				_try_apply_damage_to_node(b)


func _girar() -> void:
	direccion *= -1
	sprite.flip_h = not sprite.flip_h

	# Cambiar lado de raycasts si existen
	if raycast_pared:
		raycast_pared.position.x *= -1
	if raycast_piso:
		raycast_piso.position.x *= -1


# ----------------------------
#   DETECCIÓN DE DAÑO (SEÑAL)
# ----------------------------
func _on_HurtBox_body_entered(body: Node) -> void:
	print("[Enemy] Señal: HurtBox body_entered ->", body, " name:", body.name)
	_try_apply_damage_to_node(body)


# Utilidad robusta: sube por la jerarquía hasta encontrar tomar_daño()
func _try_apply_damage_to_node(node: Node) -> void:
	var objetivo := node
	# Subir hasta encontrar un nodo con tomar_daño(), o null
	while objetivo != null and not objetivo.has_method("tomar_daño"):
		objetivo = objetivo.get_parent()
	# Debug
	if objetivo == null:
		print("[Enemy] _try_apply_damage: no se encontró nodo con 'tomar_daño' subiendo jerarquía.")
		return
	print("[Enemy] _try_apply_damage: aplicando daño a:", objetivo.name)
	# Llamar al método
	objetivo.tomar_daño()
