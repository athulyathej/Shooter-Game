extends Area2D


@export var health := 50
@export var heal_time := 5.0

var unique_id

func drop(drop_id, drop_location, rotaion: float):
	unique_id = drop_id
	global_position = drop_location
	global_rotation = rotaion

func destroy():
	modulate.a = 1.0
	var tween = create_tween()
	tween.tween_interval(2.0)
	tween.tween_property(self, "modulate:a", 0.0, 1.5)
	tween.finished.connect(queue_free)

func _on_body_entered(body: Node2D) -> void:
	if body is Player:
		print(body)
		body.on_healable(true, unique_id, heal_time)


func _on_body_exited(body: Node2D) -> void:
	if body is Player:
		body.on_healable(false, -1, -1)
