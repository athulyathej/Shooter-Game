extends CharacterBody2D
class_name Player

signal player_health_changed(new_health)

@export var speed = 200
@export var joystick_right : VirtualJoystick
@export var sync_position: Vector2 = Vector2.ZERO


@onready var sprite_2d: AnimatedSprite2D = $Sprite2D
@onready var team: Node2D = $Team
@onready var health_stat: Node2D = $Health
@onready var camera_transform: RemoteTransform2D = $CameraTransform
@onready var footsteps_sfx: AudioStreamPlayer2D = $FootstepsSFX
@onready var name_label: Label = $NameLabel
@onready var weapon_manager: Node2D = $Sprite2D/WeaponManager
@onready var enemy_health_bar: ProgressBar = $EnemyHealthBar
@onready var heal_timer: Timer = $HealTimer

const TIME_BETWEEN_STEPS = 0.4
var step_cooldown = 0.0
var myspawn_position: Vector2
var alive: bool = true
var gui
var hea_initiated: bool = false
var current_kit_id: int
var heal_amount: int
var heal_time: float

# Maximum number of footprints allowed.
@export var max_footprints := 10
# Spacing between consecutive footprints.
@export var footprint_spacing := 0.5
# Lifetime of each footprint before fading out.
@export var footprint_lifetime := 5.0  # Time until disappearance
# Scene for footprint instantiation.
var footprint_scene = preload("res://actors/foot_print.tscn")

# Container node for footprints.
var footprint_container: Node
# Time accumulator for spacing footprints.
var time := 0.0


func _enter_tree() -> void:
	set_multiplayer_authority(name.to_int())

func _ready() -> void:
	# Create a container to organize footprints.
	footprint_container = Node2D.new()
	footprint_container.name = "FootprintContainer"
	get_tree().current_scene.add_child.call_deferred(footprint_container)
	weapon_manager.initialize(team.team)
	sync_position = global_position
	health_stat.health = health_stat.max_health
	enemy_health_bar.max_value = health_stat.max_health
	
	var flashlight = get_node_or_null("PointLight2D")
	var canvas_mat = sprite_2d.material as CanvasItemMaterial
	
	var owner_id = get_multiplayer_authority()
	
	if HighLevelNetworkHandler.connected_players.has(owner_id):
		var my_name = HighLevelNetworkHandler.connected_players[owner_id]
		name_label.text = my_name
		set_new_health_value(health_stat.health)
	else:
		name_label.text = "Player"
	
	connect("player_health_changed", self.set_new_health_value.rpc)
	
	
	
	if is_multiplayer_authority():
		var main_camera = get_tree().current_scene.get_node("Camera2D")
		
		if main_camera != null:
			camera_transform.remote_path = main_camera.get_path()
		
		
		gui = get_tree().current_scene.get_node("GUI")
		
		if gui != null:
			gui.set_player(self)
			
		
		global_position = HighLevelNetworkHandler.my_spawn
		print(sync_position)
		await get_tree().process_frame
		show()
		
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
	syn(delta)
	if velocity.length() > 10:
		step_cooldown -= delta
		if step_cooldown <= 0.0:
			footsteps_sfx.pitch_scale = randf_range(0.8, 1.2)
			footsteps_sfx.play()
			step_cooldown = TIME_BETWEEN_STEPS
	
	#if velocity.length() > 0:
		#sprite_2d.play("walk")
	#else:
		#sprite_2d.play("Idle")

func syn(delta):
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

func set_camera_transform(camera_path: NodePath):
	if camera_transform != null:
		camera_transform.remote_path = camera_path


func  get_team() -> int:
	return team.team
	
	
func handle_hit(killer: String, damage: float):
	if alive:
		health_stat.health -= damage
		emit_signal("player_health_changed", health_stat.health)
		if health_stat.health <= 0:
			die(killer)
			alive = false
		
func die(killer):
	weapon_manager.drop_all.rpc_id(1)
	GlobalSignals.emit_signal("player_died", name.to_int(), killer)

@rpc("any_peer", "call_local", "reliable")
func set_new_health_value(new_health: int):
	var tween =  create_tween()
	var style = enemy_health_bar.get_theme_stylebox("fill")
	tween.tween_property(enemy_health_bar, "value", new_health, 0.5)
	tween.tween_property(style, "bg_color", Color(0.84, 0.16, 0.0, 1.0), 0.2)
	tween.tween_property(style, "bg_color", Color(0.572, 0.111, 0.0, 1.0), 0.2)

func weapon_swapable(weapon_id, weapon_index: int, drop_position: Vector2, ammo: int, magazine):
	if not is_multiplayer_authority(): return
	GlobalSignals.emit_signal("add_weapon_display", weapon_index, weapon_id, ammo, magazine, drop_position)

func _process(delta: float) -> void:
	if Input.is_action_just_pressed("Heal"):
		print("pressed")
		rpc("heal", 100)
		if gui == null:
			gui = get_tree().current_scene.get_node("GUI")
		gui.healGui(heal_time)
	
	# Only create footprints when moving.
	if velocity.length() == 0:
		return

	time += delta

	# Create new footprint if enough time has passed.
	if time >= footprint_spacing:
		time = 0.0
		create_footprint()
		clean_old_footprints()
	
	

func create_footprint():
	# Instantiate a footprint scene.
	var footprint = footprint_scene.instantiate()
	footprint_container.add_child(footprint)

	# Calculate movement direction.
	var move_direction = velocity.normalized()

	# Add slight offset to avoid overlapping with player.
	var _move_direction = move_direction # Adjust this based on your sprite
	var offset = Vector2(randf_range(-1, 1), randf_range(-1, 1))

	# Position footprint slightly offset from player.
	footprint.global_position = global_position + offset
	footprint.global_position.y = footprint.global_position.y + 7  # Specific adjustments for my sprite (you can omit or change this)

	# Rotate footprint based on movement direction.
	if velocity.length() > 0:
		footprint.global_rotation = velocity.angle() + deg_to_rad(90)
	else:
		footprint.global_rotation = global_rotation  # Use current rotation if stationary

	# Configure fading effect.
	var tween = create_tween()
	tween.tween_property(footprint, "modulate:a", 0.0, footprint_lifetime)
	tween.tween_callback(footprint.queue_free)

func clean_old_footprints():
	# Limit the number of footprints.
	if footprint_container.get_child_count() > max_footprints:
		var oldest = footprint_container.get_children()[0]
		oldest.queue_free()

func health_kit_entered():
	gui.heal.show()

@rpc("any_peer","call_local","reliable")
func heal(amount: int):
	if health_stat.health < health_stat.max_health:
		heal_amount = amount
		heal_timer.start(heal_time)
		print(331)

func on_healable(is_on_healable, kit_id, h_time):
	if not is_multiplayer_authority(): return
	current_kit_id  = kit_id
	heal_time = h_time
	if gui != null:
		if is_on_healable:
			gui.heal.show()
		else:
			gui.heal.hide()


func _on_heal_timer_timeout() -> void:
	if health_stat.health + heal_amount >= health_stat.max_health:
		health_stat.health = health_stat.max_health
	else:
		health_stat.health += heal_amount
	emit_signal("player_health_changed", health_stat.health)
	GlobalSignals.emit_signal("health_picked", current_kit_id)
