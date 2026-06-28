extends RigidBody2D
class_name Grenade

@export var speed: int = 700

@onready var blast_timer: Timer = $BlastTimer
@onready var blast_particles: CPUParticles2D = $BlastParticles
@onready var sprite_2d: Sprite2D = $Sprite2D
@onready var collision_shape_2d: CollisionShape2D = $CollisionShape2D
@onready var blast_light: PointLight2D = $BlastLight
@onready var explosion_area: Area2D = $ExplosionArea

var dir := Vector2.ZERO
var my_player: String = ""

func _ready() -> void:
	blast_light.hide()
	blast_timer.start()
	apply_central_impulse(dir * speed)


func set_direction(direction: Vector2):
	self.dir = direction
	rotation += direction.angle()


func _on_blast_timer_timeout() -> void:
	blast_particles.emitting = true
	$ExplosionSFX.play()
	for body in explosion_area.get_overlapping_bodies():
		if body.has_method("handle_hit"):
			body.handle_hit(my_player)
		
	blast_light.show()
	linear_velocity = Vector2.ZERO
	sprite_2d.hide()
	collision_shape_2d.set_deferred("disabled", true)
	await get_tree().create_timer(0.5).timeout
	blast_light.hide()
	await $ExplosionSFX.finished
	queue_free()
