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

var _puede_girar := true
var _giro_cooldown := 0.15

func _ready() -> void:
	# Invertir raycast y sprite si está en modo invertido
	if invertido and raycast_piso:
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

	# sanity check prints
	if raycast_pared == null:
		printerr("[Enemy] ATENCIÓN: RayCast_Pared no encontrado")
	if raycast_piso == null:
		printerr("[Enemy] ATENCIÓN: RayCast_Piso no encontrado")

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

	# --- GIRO POR RAYCAST (pared) ---
	if _puede_girar and raycast_pared and raycast_pared.is_colliding():
		var col = raycast_pared.get_collider()
		print("[Enemy] Raycast pared colisiona con:", typeof(col), col)
		if _is_wall(col):
			_try_girar("raycast_pared -> wall")

	# --- GIRO POR FALTA DE PISO / TECHO ---
	if _puede_girar and raycast_piso and not raycast_piso.is_colliding():
		print("[Enemy] Raycast piso no colisiona -> giro (borde)")
		_try_girar("raycast_piso -> edge")

	# --- GIRO POR SLIDE COLLISIONS (otros cuerpos, p.ej. otros enemigos o paredes físicas) ---
	var slide_count := get_slide_collision_count()
	if slide_count > 0:
		for i in range(slide_count):
			var sc = get_slide_collision(i)
			if sc == null:
				continue
			var collider = sc.get_collider()
			var normal = sc.get_normal()
			# consideramos solo colisiones mayormente horizontales (paredes)
			if abs(normal.x) > 0.6:
				# debug
				print("[Enemy] slide colisión con:", collider, "normal:", normal, "name:", collider.name if collider else "null")
				# si es pared (TileMap o grupo 'pared') -> girar
				if _is_wall(collider):
					_try_girar("slide -> wall")
					break
				# si es otro enemigo -> girar
				if collider and collider.is_in_group("enemigo"):
					_try_girar("slide -> enemigo")
					break

	# --- Animación ---
	if not sprite.is_playing():
		sprite.play("walk")

	# --- FALLBACK: revisar bodies superpuestos en hurt_box (daño) ---
	if hurt_box:
		for b in hurt_box.get_overlapping_bodies():
			_try_apply_damage_to_node(b)


# ----------------------------
#   GIRAR con cooldown
# ----------------------------
func _try_girar(reason: String) -> void:
	if not _puede_girar:
		return
	print("[Enemy] GIRAR por:", reason)
	_girar()
	_puede_girar = false
	await get_tree().create_timer(_giro_cooldown).timeout
	_puede_girar = true

func _girar() -> void:
	direccion *= -1
	sprite.flip_h = not sprite.flip_h

	# Cambiar lado de raycasts si existen (mantén target_position o position según cómo lo uses)
	if raycast_pared:
		var p = raycast_pared.position
		p.x *= -1
		raycast_pared.position = p
	if raycast_piso:
		var p2 = raycast_piso.position
		p2.x *= -1
		raycast_piso.position = p2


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


# ----------------------------
#   Helpers
# ----------------------------
func _is_wall(node):
	if node == null:
		return false
	# TileMap es pared
	if node is TileMap:
		return true
	# grupo 'pared'
	if node.is_in_group("pared"):
		return true
	# por nombre heurístico
	var n := str(node.name).to_lower()
	if n.find("tile") != -1 or n.find("wall") != -1 or n.find("plata") != -1:
		return true
	return false
