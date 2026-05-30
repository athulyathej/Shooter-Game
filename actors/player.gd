extends CharacterBody2D
class_name Player


signal player_health_changed(new_health)
signal died(time)


@export var speed = 200

@onready var team: Node2D = $Team
@onready var health_stat: Node2D = $Health
@onready var weapon_manager: Node2D = $WeaponManager
@onready var camera_transform: RemoteTransform2D = $CameraTransform



func _enter_tree() -> void:
	set_multiplayer_authority(name.to_int())


func _ready() -> void:
	weapon_manager.initialize(team.team)
	
	if is_multiplayer_authority():
		#await get_tree().physics_frame
		
		var main_camera = get_tree().current_scene.get_node("Camera2D")
		
		if main_camera != null:
			camera_transform.remote_path = main_camera.get_path()
		
		
		var spawn_points_container = get_tree().current_scene.get_node("Spawn_points")
		var all_spawn_points = spawn_points_container.get_children()
		
		
		var available_spawns = []
		
		for area in all_spawn_points:
			if !area.has_overlapping_bodies():
				print(area.has_overlapping_bodies())
				available_spawns.append(area)
		
		print(available_spawns)
		if available_spawns.size() > 0:
			global_position = available_spawns.pick_random().global_position
		else:
			global_position = all_spawn_points.pick_random().global_position

func spawn(point):
	global_position = point

func get_input():
	var input_dir = Input.get_vector("ui_left","ui_right","ui_up","ui_down")
	velocity = input_dir * speed
	
func _physics_process(_delta: float) -> void:
	if !is_multiplayer_authority(): return
	
	get_input()
	move_and_slide()

	look_at(get_global_mouse_position())
	
	
	var gui = get_tree().current_scene.get_node("GUI")
	
	if gui != null:
		gui.set_player(self)
	



func set_camera_transform(camera_path: NodePath):
	if camera_transform != null:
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
	#await get_tree().physics_frame
	queue_free()
