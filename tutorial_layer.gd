extends CanvasLayer

@export var fade_duration := 2  # segundos para desvanecer
var fading := false
var game_started := false

func _ready():
	# Pausar todo el juego al iniciar
	get_tree().paused = true

	# Permitir que este nodo siga procesando aunque el juego esté pausado
	process_mode = Node.PROCESS_MODE_ALWAYS

	$TutorialPanel.show()
	$TutorialPanel.modulate.a = 1.0

func _process(delta):
	if fading:
		# Efecto de desvanecimiento
		var mod = $TutorialPanel.modulate
		mod.a = max(mod.a - delta / fade_duration, 0)
		$TutorialPanel.modulate = mod

		if mod.a <= 0.0:
			$TutorialPanel.hide()
			fading = false
		return

	# Espera a que el jugador presione cualquier tecla
	if Input.is_anything_pressed() and not game_started:
		start_game()

func start_game():
	game_started = true
	fading = true
	get_tree().paused = false  # Reanuda el juego
