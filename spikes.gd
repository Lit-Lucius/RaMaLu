extends Node2D

@onready var player := get_tree().get_first_node_in_group("player")
@onready var sprite := $Pincho1
@onready var area := $ProximityArea

var player_is_near := false
var fading := false

func _ready():
	area.body_entered.connect(_on_area_body_entered)
	area.body_exited.connect(_on_area_body_exited)

func _process(delta):

	if fading:
		sprite.modulate.a = lerp(sprite.modulate.a, 0.0, delta * 2.5)
		if sprite.modulate.a <= 0.01:
			queue_free()
		return

	if Input.is_action_just_pressed("ui_down") and player_is_near:
		fading = true


func _on_area_body_entered(body):
	if body == player:
		player_is_near = true

func _on_area_body_exited(body):
	if body == player:
		player_is_near = false
