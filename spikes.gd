extends Node2D

@onready var notifier := $VisibleOnScreenNotifier2D
@onready var sprite := $Pincho1

var fading := false

func _process(delta):
	if not _is_on_camera():
		return

	if fading:
		sprite.modulate.a = lerp(sprite.modulate.a, 0.0, delta * 5.0)
		if sprite.modulate.a <= 0.01:
			queue_free()
		return

	if Input.is_action_just_pressed("ui_down"): # si "s" es ui_down
		fading = true


func _is_on_camera() -> bool:
	return notifier.is_on_screen()
