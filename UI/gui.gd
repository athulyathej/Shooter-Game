extends CanvasLayer


@onready var health_bar: ProgressBar = $MarginContainer/Rows/TopRow/HealthSection/HealthBar
@onready var current_ammo: Label = $MarginContainer/Rows/TopRow/AmmoSection/currentAmmo
@onready var max_ammo: Label = $MarginContainer/Rows/TopRow/AmmoSection/MaxAmmo
@onready var area_2d: Area2D = $"../Spawn_points/Area2D"
@onready var marker_2d: Marker2D = $"../Marker2D"
#@onready var virtual_joystick_2: VirtualJoystick = $"MarginContainer/Rows/BottomRow/MarginContainer/HBoxContainer/Virtual Joystick2"
@onready var virtual_joystick_2: VirtualJoystick = $"Virtual Joystick2"


var player: Player

func _process(_delta: float) -> void:
	if player != null and !player.is_connected("died", self.on_player_died):
		player.connect("died", self.on_player_died)


func set_player(player: Player):
	if self.player == player:
		return
		
	self.player = player
	
	player.joystick_right = virtual_joystick_2
	
	
	if not player.is_node_ready():
		await player.ready
	
	set_new_health_value(player.health_stat.health)
	player.connect("player_health_changed", self.set_new_health_value)
	
	
	set_weapon(player.weapon_manager.get_current_weapon())
	player.weapon_manager.connect("weapon_changed", self.set_weapon)
	



func set_weapon(weapon: Weapon):
	set_current_ammo(weapon.current_ammo)
	
	set_max_ammo(weapon.max_ammo)
	if not weapon.is_connected("weapon_fired", self.set_current_ammo):
		weapon.connect("weapon_fired", self.set_current_ammo)


func set_new_health_value(new_health: int):
	var tween =  create_tween()
	var style = health_bar.get_theme_stylebox("fill")
	
	tween.tween_property(health_bar, "value", new_health, 0.5)
	tween.tween_property(style, "bg_color", Color(0.84, 0.16, 0.0, 1.0), 0.2)
	tween.tween_property(style, "bg_color", Color(0.572, 0.111, 0.0, 1.0), 0.2)
	

func on_player_died(_time):
	if health_bar.value > 0:
		set_new_health_value(0)

func set_current_ammo(new_ammo: int):
	current_ammo.text = str(new_ammo)


func set_max_ammo(new_max_ammo: int):
	max_ammo.text = str(new_max_ammo)
