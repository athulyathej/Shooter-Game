extends Sprite2D


func _ready() -> void:
	global_rotation = randi() % 360 +1
	await get_tree().create_timer(10).timeout
	var tween = create_tween()
	tween.tween_interval(2.0)
	tween.tween_property(self, "modulate:a", 0.0, 1.5)
	tween.finished.connect(queue_free)
