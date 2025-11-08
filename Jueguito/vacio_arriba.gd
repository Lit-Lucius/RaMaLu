extends Area2D


func _on_body_entered(body):
	if body is CharacterBody2D and body.has_method("tomar_daño"):
		body.tomar_daño()
