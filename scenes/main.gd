extends Node
enum Mode { TECLADO, VOZ }
var current_mode = Mode.TECLADO

#preload obstacles
var stump_scene = preload("res://scenes/animales/stump.tscn")
var rock_scene = preload("res://scenes/animales/rock.tscn")
var barrel_scene = preload("res://scenes/animales/barrel.tscn")
var bird_scene = preload("res://scenes/animales/bird.tscn")
var snake_scene = preload("res://scenes/animales/snake.tscn")
var capibara_scene = preload("res://scenes/animales/capibara.tscn")
var stump2_scene = preload("res://scenes/animales/stump2lvl2.tscn")
var rock2_scene = preload("res://scenes/animales/rocklvl3.tscn")

var last_bird_score := 0
const BIRD_COOLDOWN := 600 # distancia mínima entre aves

var powerup_scene = preload("res://scenes/items/power-up.tscn")
var obstacle_types := []
var obstacles : Array = []
var bird_heights := [200, 390]
var current_level:= 1
var voice_mode_enabled = false

var last_powerup_score := 0
const POWERUP_COOLDOWN := 1500
#game variables
const CHASQUI_START_POS := Vector2i(150, 485)
const CAM_START_POS := Vector2i(576, 324)
var difficulty
const MAX_DIFFICULTY : int = 2

var score : int
const SCORE_MODIFIER : int = 10
var high_score : int
var speed : float
const START_SPEED : float = 10.0
const MAX_SPEED : int = 25
const SPEED_MODIFIER : int = 10000

var screen_size : Vector2i
var ground_height : int
var game_running : bool
var last_obs

# Called when the node enters the scene tree for the first time.
func _ready():
	screen_size = get_window().size
	ground_height = $Ground.get_node("Sprite2D").texture.get_height()
	$GameOver.get_node("Button").pressed.connect(new_game)
	$GameOver.get_node("Button2").pressed.connect(exit_game)

	new_game()

func new_game():
	#reset variables
	score = 0
	current_level = 1
	apply_level_settings() 
	
	show_score()
	game_running = false
	get_tree().paused = false
	difficulty = 0
	
	#delete all obstacles
	for obs in obstacles.duplicate():
		if is_instance_valid(obs):
			obs.queue_free()
	obstacles.clear()
	
	#reset the nodes
	$Chasqui.position = CHASQUI_START_POS
	$Chasqui.velocity = Vector2i(0, 0)
	$Camera2D.position = CAM_START_POS
	$Ground.position = Vector2i(0, 0)
	
	#reset hud and game over screen
	$HUD.get_node("StartLabel").show()
	$GameOver.hide()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	if game_running:
		#speed up and adjust difficulty
		speed = START_SPEED + score / SPEED_MODIFIER
		if speed > MAX_SPEED:
			speed = MAX_SPEED
	
		adjust_difficulty()
		update_level()
		generate_obs()
		
		$Chasqui.position.x += speed
		$Camera2D.position.x += speed
		
		score += speed
		show_score()
		
		if $Camera2D.position.x - $Ground.position.x > screen_size.x * 1.5:
			$Ground.position.x += screen_size.x
			
		for obs in obstacles.duplicate():
			if not is_instance_valid(obs):
				obstacles.erase(obs)
				continue
				
			if obs.position.x < ($Camera2D.position.x - screen_size.x):
				remove_obs(obs)

	else:
		if Input.is_action_pressed("ui_accept"):
			game_running = true
			$HUD.get_node("StartLabel").hide()
			

func update_level():
	var real_score := score / SCORE_MODIFIER

	if real_score >= 2200 and current_level != 3:
		current_level = 3
		apply_level_settings()

	elif real_score >= 1200 and real_score < 2200 and current_level != 2:
		current_level = 2
		apply_level_settings()


func apply_level_settings():
	update_backgrounds(current_level)
	match current_level:
		1:
			print("➡ Nivel 1: Selva")
			obstacle_types = [
				stump_scene,
				snake_scene, # serpiente
				capibara_scene
			]
			# Cambiar fondo aquí si quieres
			# $Background.texture = preload("...selva.png")

		2:
			print("➡ Nivel 2: Bosque Andino")
			obstacle_types = [
				stump2_scene,
				rock_scene,
				bird_scene
			]
			# $Background.texture = preload("...bosque.png")

		3:
			print("➡ Nivel 3: Puna / Alpino")
			obstacle_types = [
				rock2_scene,
				bird_scene,
				barrel_scene
			]
			# $Background.texture = preload("...nieve.png")

func generate_obs():
	# Generar obstáculos del suelo
	if obstacles.is_empty() or (last_obs and last_obs.position.x < score + randi_range(300, 500)):

		var obs_type = obstacle_types[randi() % obstacle_types.size()]
		var obs = obs_type.instantiate()
		var max_obs = difficulty + 1

		for i in range(randi() % max_obs + 1):

			# Buscar sprite real dentro del obstáculo
			var sprite = null

			for child in obs.get_children():
				if child is Sprite2D or child is AnimatedSprite2D:
					sprite = child
					break

			if sprite == null:
				print("⚠️ ERROR: Obstáculo sin sprite válido:", obs)
				continue

			# Obtener tamaño del sprite
			var obs_height = 64
			var obs_scale = Vector2.ONE

			if sprite is Sprite2D:
				obs_height = sprite.texture.get_height()
				obs_scale = sprite.scale
			else:
				var frame_tex = sprite.sprite_frames.get_frame_texture(sprite.animation, 0)
				if frame_tex:
					obs_height = frame_tex.get_height()

			var obs_x = screen_size.x + score + 100 + (i * 120)
			var obs_y = screen_size.y - ground_height - int(obs_height * obs_scale.y / 2) + 5

			add_obs(obs, obs_x, obs_y)
			last_obs = obs

	# --- Aves solo desde nivel 2 ---
	var real_score := score / SCORE_MODIFIER
	if current_level > 1 \
	and difficulty == MAX_DIFFICULTY \
	and real_score - last_bird_score > BIRD_COOLDOWN: 
		var bird = bird_scene.instantiate() 
		var bird_x = screen_size.x + score + 100
		var bird_y = bird_heights[randi() % bird_heights.size()]
		add_obs(bird, bird_x, bird_y)
		last_bird_score = real_score

		
	# --- Chance de PowerUp con cooldown --- var real_score := score / SCORE_MODIFIER
	if real_score - last_powerup_score > POWERUP_COOLDOWN and (randi() % 10) == 0:
		var powerup = powerup_scene.instantiate()
		powerup.add_to_group("powerups")
		
		var p_x : int = screen_size.x + score + randi_range(400, 700)
		var p_y : int = screen_size.y - ground_height - 30
		
		add_obs(powerup, p_x, p_y)
		
		last_powerup_score = real_score  # IMPORTANTE

func add_obs(obs, x, y):
	obs.position = Vector2i(x, y)

	# Si NO es un powerup, conectamos su body_entered a hit_obs (o sea: es peligroso)
	if not obs.is_in_group("powerups"):
		if obs.has_signal("body_entered"):
			obs.body_entered.connect(hit_obs)
	
	add_child(obs)
	obstacles.append(obs)


func remove_obs(obs):
	# Si el obs está en la lista, lo borramos de la lista primero
	if obs in obstacles:
		obstacles.erase(obs)

	# Si la instancia todavía es válida, la liberamos
	if is_instance_valid(obs):
		obs.queue_free()

	
func hit_obs(body):
	if body.name == "Chasqui":
		game_over()

func show_score():
	$HUD.get_node("ScoreLabel").text = "PUNTAJE: " + str(score / SCORE_MODIFIER)

func check_high_score():
	if score > high_score:
		high_score = score
		$HUD.get_node("HighScoreLabel").text = "RECORD: " + str(high_score / SCORE_MODIFIER)

func adjust_difficulty():
	difficulty = score / SPEED_MODIFIER
	if difficulty > MAX_DIFFICULTY:
		difficulty = MAX_DIFFICULTY

func game_over():
	check_high_score()
	get_tree().paused = true
	game_running = false
	$GameOver.show()

func exit_game():
	print("Saliendo del juego...")

	var voice_input = get_node_or_null("/root/Main/InputVoice")
	if voice_input and voice_input.has_method("stop_voice_client"):
		voice_input.stop_voice_client()

	get_tree().quit()

func update_backgrounds(level):
	# --- Ocultar todos los fondos del BG ---
	for child in $Bg.get_children():
		child.hide()

	# --- Ocultar todos los pisos del Ground ---
	for child in $Ground.get_children():
		if child is Sprite2D:
			child.hide()

	# -----------------------------
	# Mostrar BG y pisos según nivel
	# -----------------------------
	if level == 1:
		$Bg.get_node("nivel1-background").show()
		$Bg.get_node("nivel1-silueta1").show()
		$Bg.get_node("nivel1-silueta2").show()

		$Ground.get_node("nivel1").show()
		$Ground.get_node("nivel1dos").show()

	elif level == 2:
		$Bg.get_node("nivel2-background").show()
		$Bg.get_node("nivel2-silueta1").show()
		$Bg.get_node("nivel2-silueta2").show()
		$Bg.get_node("nivel2-silueta3").show()

		$Ground.get_node("nivel2").show()
		$Ground.get_node("nivel2dos").show()

	elif level == 3:
		$Bg.get_node("nivel3-background").show()
		$Bg.get_node("nivel3-silueta1").show()
		$Bg.get_node("nivel3-silueta2").show()
		$Bg.get_node("nivel3-silueta3").show()

		$Ground.get_node("nivel3").show()
		$Ground.get_node("nivel3dos").show()
		$Ground.get_node("nivel3tres").show()
		$Ground.get_node("nivel3cuatro").show()
