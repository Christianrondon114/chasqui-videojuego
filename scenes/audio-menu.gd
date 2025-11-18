extends AudioStreamPlayer

const LOOP_START = 0.0   # segundos
const LOOP_END = 60.0     # segundos

func _ready():
	play(LOOP_START)

func _process(delta):
	if playing and get_playback_position() > LOOP_END:
		seek(LOOP_START)
