extends PointLight2D

func _ready() -> void:
	var tween = create_tween()
	tween.tween_property(self, "energy", 0.0, 0.5)
	tween.tween_callback(queue_free)
