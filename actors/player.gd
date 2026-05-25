extends CharacterBody2D
class_name Player


signal player_health_changed(new_health)
signal died(time)


@export var speed = 200

@onready var team: Node2D = $Team
@onready var health_stat: Node2D = $Health
@onready var weapon_manager: Node2D = $WeaponManager
@onready var camera_transform: RemoteTransform2D = $CameraTransform


func _ready() -> void:
	weapon_manager.initialize(team.team)


func get_input():
	var input_dir = Input.get_vector("left","right","up","down")
	velocity = input_dir * speed
	
func _physics_process(_delta: float) -> void:
	get_input()
	move_and_slide()

	look_at(get_global_mouse_position())


func set_camera_transform(camera_path: NodePath):
	camera_transform.remote_path = camera_path



		
func  get_team() -> int:
	return team.team
	
	
func handle_hit():
	health_stat.health -= 20
	emit_signal("player_health_changed", health_stat.health)
	if health_stat.health <= 0:
		die()


func die():
	emit_signal("died", 3)
	queue_free()
