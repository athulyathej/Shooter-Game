extends CharacterBody2D
class_name Player


signal player_health_changed(new_health)
signal died(time)


@export var speed = 200

@onready var team: Node2D = $Team
@onready var health_stat: Node2D = $Health
@onready var weapon_manager: Node2D = $WeaponManager
@onready var camera_transform: RemoteTransform2D = $CameraTransform
@onready var sprite_2d: Sprite2D = $Sprite2D


func _enter_tree() -> void:
	set_multiplayer_authority(name.to_int())


func _ready() -> void:
	weapon_manager.initialize(team.team)
	
	if is_multiplayer_authority():
		
		
		var main_camera = get_tree().current_scene.get_node("Camera2D")
		
		if main_camera != null:
			camera_transform.remote_path = main_camera.get_path()
		
		var gui = get_tree().current_scene.get_node("GUI")
	
		if gui != null:
			gui.set_player(self)
		
		var roaster = HighLevelNetworkHandler.connected_players.duplicate()
		
		roaster.sort()
		
		var my_index = roaster.find(multiplayer.get_unique_id())
		
		if my_index != -1:
			var spawn_points = get_tree().current_scene.get_node("Spawn_points").get_children()
			
			global_position = spawn_points[my_index % spawn_points.size()].global_position
			
	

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
	sprite_2d.hide()
	
	$CollisionShape2D.set_deferred("disabled", true)
	
	weapon_manager.queue_free()
	set_process(false)
	set_physics_process(false)
	
	await get_tree().create_timer(3.0).timeout
	
	if multiplayer.is_server():
		queue_free()
