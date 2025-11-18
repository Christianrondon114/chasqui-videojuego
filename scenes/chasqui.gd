extends CharacterBody2D

# Configuración del movimiento y la gravedad
const GRAVITY : int = 4200
const JUMP_SPEED : int = -1500
const MAX_JUMPS : int = 2  # Salto inicial (1) + Doble Salto (1) = 2 saltos en total

var can_double_jump : bool = false
var jumps_made : int = 0

# --- NUEVO ---
var voice_jump := false
var voice_slide := false
# ---------------

func _ready():
	if not GameConfig.get_mode():
		print("🎮 Modo TECLADO activado")
	else:
		print("🎙️ Modo VOZ activado")

	# Solo conecta control por voz si el modo voz está activado
	if GameConfig.get_mode():
		var input_voice = get_node_or_null("/root/Main/InputVoice")
		if input_voice:
			input_voice.connect("voice_command", Callable(self, "_on_voice_command"))
			print("Control por voz conectado al jugador.")
		else:
			print("No se encontró el nodo InputVoice.")
	else:
		print("Control por voz deshabilitado (modo teclado).")

func _on_voice_command(cmd: String):
	match cmd:
		"jump":
			velocity.y = JUMP_SPEED
			jumps_made += 1
			$JumpSound.play()
		"slide":
			$AnimatedSprite2D.play("duck")
			$RunCol.disabled = true

func _physics_process(delta):
	velocity.y += GRAVITY * delta
	
	if is_on_floor():
		jumps_made = 0 
		
		if not get_parent().game_running:
			$AnimatedSprite2D.play("idle")
		else:
			$RunCol.disabled = false
			
			# --- MODIFICADO ---
			# Permitir salto tanto por teclado como por voz
			if Input.is_action_just_pressed("ui_accept") or voice_jump:
				velocity.y = JUMP_SPEED
				jumps_made += 1
				$JumpSound.play()
				voice_jump = false  # se resetea el comando

			# Permitir agacharse tanto por teclado como por voz
			elif Input.is_action_pressed("ui_down") or voice_slide:
				$AnimatedSprite2D.play("duck")
				$RunCol.disabled = true
				voice_slide = false  # se resetea el comando

			else:
				$AnimatedSprite2D.play("run")
				
	else:
		$AnimatedSprite2D.play("jump")
		
		if (Input.is_action_just_pressed("ui_accept") or voice_jump) and jumps_made < MAX_JUMPS:
			if jumps_made == 1 and not can_double_jump:
				return 
			velocity.y = JUMP_SPEED 
			jumps_made += 1
			can_double_jump = false
			voice_jump = false
			
	move_and_slide()

func enable_double_jump():
	can_double_jump = true
	jumps_made = 0
