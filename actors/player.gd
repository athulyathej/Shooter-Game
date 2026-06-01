extends CharacterBody2D
class_name Player


signal player_health_changed(new_health)
signal died(time)


@export var speed = 200
@export var joystick_right : VirtualJoystick
@export var sync_position: Vector2 = Vector2.ZERO


@onready var team: Node2D = $Team
@onready var health_stat: Node2D = $Health
@onready var weapon_manager: Node2D = $WeaponManager
@onready var camera_transform: RemoteTransform2D = $CameraTransform
@onready var sprite_2d: Sprite2D = $Sprite2D



func _enter_tree() -> void:
	set_multiplayer_authority(name.to_int())


func _ready() -> void:
	weapon_manager.initialize(team.team)
	
	sync_position = global_position
	
	var flashlight = get_node_or_null("PointLight2D")
	
	
	var canvas_mat = sprite_2d.material as CanvasItemMaterial
	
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
		
		if flashlight != null:
			flashlight.show()
		
		if canvas_mat != null:
			canvas_mat.light_mode = CanvasItemMaterial.LIGHT_MODE_NORMAL
		
	else:
		if flashlight != null:
			flashlight.queue_free()
		print(canvas_mat)
		if canvas_mat != null:
			canvas_mat.light_mode = CanvasItemMaterial.LIGHT_MODE_NORMAL
			print("hello")
	

func spawn(point):
	global_position = point

func get_input():
	var input_dir = Input.get_vector("ui_left","ui_right","ui_up","ui_down")
	velocity = input_dir * speed
	
	if not is_multiplayer_authority(): return
	
	
	if joystick_right and joystick_right.is_pressed:
		rotation = joystick_right.output.angle()
	
func _physics_process(delta: float) -> void:
	if is_multiplayer_authority():
	
		get_input()
		move_and_slide()
		
		sync_position = global_position
	
	else:
		global_position = global_position.lerp(sync_position, 20 * delta)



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
