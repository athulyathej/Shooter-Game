extends Area2D
class_name Bullet


@export var speed = 10
@onready var kill_timer: Timer = $KillTimer

var dir := Vector2.ZERO
var team: int = -1
var my_player: String = ""

func _ready() -> void:
	kill_timer.start()

func _physics_process(delta: float) -> void:
	if dir != Vector2.ZERO:
		var velocity = dir * speed
		
		global_position += velocity
		
func set_direction(direction: Vector2):
	self.dir = direction
	rotation += direction.angle()


func _on_kill_timer_timeout() -> void:
	queue_free()


func _on_body_entered(body: Node2D) -> void:
	if body.has_method("handle_hit"):
		#if body.has_method("get_team") and body.get_team() != team:
		if is_multiplayer_authority():
			body.handle_hit(my_player)
		$BloodParticle.emitting = true
		$PlayerHitSFX.play()
	else:
		$DustParticles.emitting = true
		$ObstacleHitSFX.play()
	
	print(my_player)
	$Sprite2D.hide()
	$CollisionShape2D.set_deferred("disabled", true)
	speed = 0
	await get_tree().create_timer(0.5).timeout
	queue_free()
