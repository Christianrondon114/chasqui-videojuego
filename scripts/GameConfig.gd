extends Node

var voice_mode := false

func set_mode(value: bool):
	voice_mode = value

func get_mode() -> bool:
	return voice_mode
