extends Node2D

@export var plataforma: Node2D = null   # Plataforma opcional
@export var es_destruible: bool = true  # Spike destruible o indestructible

@onready var player := get_tree().get_first_node_in_group("player")
@onready var sprite := $Pincho1
@onready var area := $ProximityArea
@onready var damage_area := $DamageArea

var player_is_near := false
var fading := false
var offset := Vector2.ZERO   # Distancia spike → plataforma


func _ready():
	area.body_entered.connect(_on_proximity_area_body_entered)
	area.body_exited.connect(_on_proximity_area_body_exited)
	damage_area.body_entered.connect(_on_damage_body_entered)

	# Guardamos la distancia inicial para seguir a la plataforma
	if plataforma:
		offset = global_position - plataforma.global_position


func _process(delta):

	# --- Seguir plataforma si existe ---
	if plataforma:
		global_position = plataforma.global_position + offset

	# --- Desvanecerse ---
	if fading:
		sprite.modulate.a = lerp(sprite.modulate.a, 0.0, delta * 2.5)
		if sprite.modulate.a <= 0.01:
			queue_free()
		return

	# --- Intentar desaparecer ---
	if es_destruible and Input.is_action_just_pressed("ui_down") and player_is_near:
		fading = true
		area.monitoring = false
		damage_area.monitoring = false


func _on_damage_body_entered(body):
	if body == player:
		player.tomar_daño()


func _on_proximity_area_body_entered(body: Node2D) -> void:
	if body == player:
		player_is_near = true


func _on_proximity_area_body_exited(body: Node2D) -> void:
	if body == player:
		player_is_near = false
