extends Area2D

func _ready():
	# conectar localmente al método del power-up
	if has_signal("body_entered"):
		self.body_entered.connect(_on_body_entered)

func _on_body_entered(body):
	if body.name == "Chasqui":
		if body.has_method("enable_double_jump"):
			body.enable_double_jump()
		queue_free()
