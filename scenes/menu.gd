extends Control

func _on_salir_pressed() -> void:
	get_tree().quit()

func _on_play_voz_pressed() -> void:
	GameConfig.set_mode(true)
	get_tree().change_scene_to_file("res://scenes/historia.tscn")

func _on_play_teclado_pressed() -> void:
	GameConfig.set_mode(false)
	get_tree().change_scene_to_file("res://scenes/historia.tscn")
