extends Area2D

func _ready() -> void:
	# Asegura que la señal esté conectada correctamente (por si lo haces por código)
	if not is_connected("body_entered", Callable(self, "_on_body_entered")):
		connect("body_entered", Callable(self, "_on_body_entered"))

func _on_body_entered(body: Node) -> void:
	# Si el cuerpo que entra es el jugador, lo mata
	if body is CharacterBody2D and body.has_method("tomar_dano"):
		body.tomar_dano()
