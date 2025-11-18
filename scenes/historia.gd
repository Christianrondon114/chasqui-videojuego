extends Control

@onready var btn_omitir: Area2D = $Omitir
@onready var escena1: Sprite2D = $Escena1
@onready var escena2: Sprite2D = $Escena2
@onready var escena3: Sprite2D = $Escena3
@onready var escena4: Sprite2D = $Escena4
@onready var escena5: Sprite2D = $Escena5
@onready var escena6: Sprite2D = $Escena6
@onready var label_continuar: Label = $LabelContinuar  # “Haz clic para continuar…”

@onready var sigpagina: AudioStreamPlayer = $sigpagina
var dialogos := [
	"res://dialogues/primer.dialogue",
	"res://dialogues/segundo.dialogue",
	"res://dialogues/tercero.dialogue",
	"res://dialogues/cuarto.dialogue",
	"res://dialogues/quinto.dialogue",
	"res://dialogues/sexto.dialogue",
	"res://dialogues/final.dialogue"
]

var estado := 0  # 0 → primer diálogo, 1 → segundo, 2 → tercero
var esperando_click_final := false

func _ready():
	
	# Preparar visibilidad inicial
	escena1.visible = true
	escena2.visible = false
	escena3.visible = false
	escena4.visible = false
	escena5.visible = false
	label_continuar.visible = false
	DialogueManager.dialogue_ended.connect(_on_dialogue_ended)
	DialogueManager.show_dialogue_balloon(load(dialogos[0]), "start")

func _on_dialogue_ended(resource: Resource) -> void:
	print("Diálogo terminado:", resource)

	if estado == 0:
		sigpagina.play()
		escena1.visible = false
		escena2.visible = true
		estado = 1
		DialogueManager.show_dialogue_balloon(load(dialogos[1]), "start")

	elif estado == 1:
		sigpagina.play()
		escena2.visible = false
		escena3.visible = true
		estado = 2
		DialogueManager.show_dialogue_balloon(load(dialogos[2]), "start")

	elif estado == 2:
		sigpagina.play()
		escena3.visible = false
		escena4.visible = true
		estado = 3
		DialogueManager.show_dialogue_balloon(load(dialogos[3]), "start")

	elif estado == 3:
		sigpagina.play()
		escena4.visible = false
		escena5.visible = true
		estado = 4
		DialogueManager.show_dialogue_balloon(load(dialogos[4]), "start")

	elif estado == 4:
		sigpagina.play()
		escena5.visible = false
		escena6.visible = true
		estado = 5
		DialogueManager.show_dialogue_balloon(load(dialogos[5]), "start")
		
	elif estado == 5:
		# 🔹 En vez de terminar aquí, iniciamos el diálogo final
		sigpagina.play()
		estado = 6
		DialogueManager.show_dialogue_balloon(load(dialogos[6]), "start")
		# Mostramos el label *mientras* el diálogo final está visible
		label_continuar.visible = true
		label_continuar.text = "Click para iniciar tu aventura..."
		esperando_click_final = true

	elif estado == 6:
		print("🎬 Todos los diálogos han terminado.")
		esperando_click_final = true
		DialogueManager.dialogue_ended.disconnect(_on_dialogue_ended)


func _input(event):
	if esperando_click_final and event.is_action_pressed("click"):
		print("🚀 Cargando juego...")
		get_tree().change_scene_to_file("res://scenes/main.tscn")
