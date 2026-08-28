extends CharacterBody2D
class_name Player

signal player_health_changed(new_health)

@export var speed = 200
@export var joystick_right : VirtualJoystick
@export var sync_position: Vector2 = Vector2.ZERO

@onready var team: Node2D = $Team
@onready var health_stat: Node2D = $Health
@onready var camera_transform: RemoteTransform2D = $CameraTransform
@onready var sprite_2d: Sprite2D = $Sprite2D
@onready var footsteps_sfx: AudioStreamPlayer2D = $FootstepsSFX
@onready var name_label: Label = $NameLabel
@onready var weapon_manager: Node2D = $Sprite2D/WeaponManager
@onready var enemy_health_bar: ProgressBar = $EnemyHealthBar

const TIME_BETWEEN_STEPS = 0.4
var step_cooldown = 0.0
var myspawn_position: Vector2


func _enter_tree() -> void:
	set_multiplayer_authority(name.to_int())


func _ready() -> void:
	weapon_manager.initialize(team.team)
	sync_position = global_position
	
	var flashlight = get_node_or_null("PointLight2D")
	var canvas_mat = sprite_2d.material as CanvasItemMaterial
	
	var owner_id = get_multiplayer_authority()
	
	if HighLevelNetworkHandler.connected_players.has(owner_id):
		
		
		var correct_name = HighLevelNetworkHandler.connected_players[owner_id]
		name_label.text = correct_name
		set_new_health_value(health_stat.health)
	else:
		name_label.text = "Player"
	
	connect("player_health_changed", self.set_new_health_value.rpc)
	
	if is_multiplayer_authority():
		var main_camera = get_tree().current_scene.get_node("Camera2D")
		
		if main_camera != null:
			camera_transform.remote_path = main_camera.get_path()
		
		var gui = get_tree().current_scene.get_node("GUI")
	
		if gui != null:
			gui.set_player(self)
			
		global_position = myspawn_position
		#var roaster = HighLevelNetworkHandler.connected_players.keys()
		
		#roaster.sort()
		
		#var my_index = roaster.find(multiplayer.get_unique_id())
		
		#if my_index != -1:
			#var spawn_points = get_tree().current_scene.get_node("Spawn_points").get_children()
			#var random_spawn = spawn_points.pick_random()
			#global_position = spawn_points[my_index % spawn_points.size()].global_position
			
			#var available_spawns = []
			#
			#for area in spawn_points:
				#if area.has_overlapping_bodies() == false:
					#available_spawns.append(area)
			#
			#print(available_spawns)
			#if available_spawns.size() > 0:
				#global_position = available_spawns.pick_random().global_position
				#print("true")
			#else:
				#global_position = random_spawn.global_position
				#print("false")
			#print(global_position)
			
		if flashlight != null:
			flashlight.show()
		
		if canvas_mat != null:
			canvas_mat.light_mode = CanvasItemMaterial.LIGHT_MODE_NORMAL
		
	else:
		if flashlight != null:
			flashlight.queue_free()
		if canvas_mat != null:
			canvas_mat.light_mode = CanvasItemMaterial.LIGHT_MODE_NORMAL


func get_input():
	var input_dir = Input.get_vector("ui_left","ui_right","ui_up","ui_down")
	velocity = input_dir * speed
	
	if not is_multiplayer_authority(): return
	
	if joystick_right and joystick_right.is_pressed:
		sprite_2d.global_rotation = joystick_right.output.angle()


func _physics_process(delta: float) -> void:
	if is_multiplayer_authority():
		get_input()
		move_and_slide()
		sync_position = global_position
	else:
		if global_position.distance_to(sync_position) > 100:
			global_position = sync_position
		else:
			var old_position = global_position
			global_position = global_position.lerp(sync_position, 20 * delta)
			velocity = (global_position - old_position) / delta
			if global_position == sync_position:
				show()
	
	if velocity.length() > 10:
		step_cooldown -= delta
		
		if step_cooldown <= 0.0:
			footsteps_sfx.pitch_scale = randf_range(0.8, 1.2)
			
			footsteps_sfx.play()
			
			step_cooldown = TIME_BETWEEN_STEPS

func set_camera_transform(camera_path: NodePath):
	if camera_transform != null:
		camera_transform.remote_path = camera_path


func  get_team() -> int:
	return team.team
	
	
func handle_hit(killer: String):
	health_stat.health -= 20
	emit_signal("player_health_changed", health_stat.health)
	if health_stat.health <= 0:
		die(killer)
		
func die(killer):
	GlobalSignals.emit_signal("player_died", name.to_int(), killer)

@rpc("any_peer", "call_local", "reliable")
func set_new_health_value(new_health: int):
	var tween =  create_tween()
	var style = enemy_health_bar.get_theme_stylebox("fill")
	
	tween.tween_property(enemy_health_bar, "value", new_health, 0.5)
	tween.tween_property(style, "
	", Color(0.84, 0.16, 0.0, 1.0), 0.2)
	tween.tween_property(style, "bg_color", Color(0.572, 0.111, 0.0, 1.0), 0.2)
