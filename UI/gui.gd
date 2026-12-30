extends CanvasLayer


@onready var health_bar: ProgressBar = $MarginContainer/Rows/TopRow/HealthSection/HealthBar
@onready var area_2d: Area2D = $"../Spawn_points/Area2D"
@onready var marker_2d: Marker2D = $"../Marker2D"
@onready var virtual_joystick_2: VirtualJoystick = $"Mobile UI/Virtual Joystick2"
@onready var v_box_container: VBoxContainer = $MarginContainer/Rows/MiddleRow/MarginContainer/ScrollContainer/VBoxContainer

@onready var main_texture_rect: TextureRect = $Control/WeaponMain/mainTextureRect
@onready var off_texture_rect: TouchScreenButton = $Control/WeaponOff/offTextureRect
@onready var main_ammo_section: HBoxContainer = $Control/WeaponMain/mainTextureRect/AmmoSection
@onready var off_ammo_section: HBoxContainer = $Control/WeaponOff/offTextureRect/AmmoSection
@onready var main_current_ammo: Label = $Control/WeaponMain/mainTextureRect/AmmoSection/currentAmmo
@onready var off_current_ammo: Label = $Control/WeaponOff/offTextureRect/AmmoSection/currentAmmo
@onready var main_max_ammo: Label = $Control/WeaponMain/mainTextureRect/AmmoSection/MaxAmmo
@onready var off_max_ammo: Label = $Control/WeaponOff/offTextureRect/AmmoSection/MaxAmmo
@onready var status: Label = $Control/WeaponMain/Status
@onready var heal: Panel = $"Mobile UI/Heal"
@onready var heal_timer: Timer = $HealTimer
@onready var heal_progress: ProgressBar = $Control/HealProgress


const display_scene = preload("res://weapons/weapon_display.tscn")

var player: Player

func _ready() -> void:
	GlobalSignals.connect("add_weapon_display",add_display)
	heal.hide()
	heal_progress.hide()

@warning_ignore("shadowed_variable")
func set_player(player: Player):
	if self.player == player:
		return
		
	self.player = player
	player.joystick_right = virtual_joystick_2
	
	if not player.is_node_ready():
		await player.ready
	
	set_new_health_value(player.health_stat.health)
	player.connect("player_health_changed", self.set_new_health_value)
	
	set_weapon(player.weapon_manager.get_current_weapon(), player.weapon_manager.get_off_weapon())
	player.weapon_manager.connect("weapon_changed", self.set_weapon)


func set_weapon(main_weapon: Weapon, off_weapon: Weapon):
	set_current_weapon(main_weapon)
	set_off_weapon(off_weapon)
	
	main_weapon.connect("sent_status",self.set_status)
	
	if not main_weapon.is_connected("weapon_fired", self.update_current_ammo):
		main_weapon.connect("weapon_fired", self.update_current_ammo)

func set_status(message: String):
	status.text = message

func set_new_health_value(new_health: int):
	var tween =  create_tween()
	var style = health_bar.get_theme_stylebox("fill")
	
	tween.tween_property(health_bar, "value", new_health, 0.5)
	tween.tween_property(style, "bg_color", Color(0.84, 0.16, 0.0, 1.0), 0.2)
	tween.tween_property(style, "bg_color", Color(0.572, 0.111, 0.0, 1.0), 0.2)

func on_player_died():
	if health_bar.value > 0:
		set_new_health_value(0)

func set_current_weapon(weapon):
	main_current_ammo.text = str(weapon.current_ammo)
	main_max_ammo.text = str(weapon.magazine)
	main_texture_rect.texture = load(WeaponLibrary.weapon_texture[weapon.weapon_index])
	if weapon.current_ammo == 0 and weapon.magazine == 0:
		main_ammo_section.modulate = Color(1.0, 0.0, 0.0, 1.0)
		set_status("NO AMMO")
	else:
		main_ammo_section.modulate = Color(1.0, 1.0, 1.0, 1.0)
		set_status("")


func set_off_weapon(weapon):
	off_current_ammo.text = str(weapon.current_ammo)
	off_max_ammo.text = str(weapon.magazine)
	off_texture_rect.texture_normal = load(WeaponLibrary.weapon_texture[weapon.weapon_index])
	if weapon.current_ammo == 0 and weapon.magazine == 0:
		off_ammo_section.modulate = Color(1.0, 0.0, 0.0, 1.0)
	else:
		off_ammo_section.modulate = Color(1.0, 1.0, 1.0, 1.0)

func update_current_ammo(main_new_ammo: int, new_magazine: int):
	main_current_ammo.text = str(main_new_ammo)
	main_max_ammo.text = str(new_magazine)
	if main_new_ammo == 0 and new_magazine == 0:
		main_ammo_section.modulate = Color(1.0, 0.0, 0.0, 1.0)
		set_status("NO AMMO")
	else:
		main_ammo_section.modulate = Color(1.0, 1.0, 1.0, 1.0)
		set_status("")


func add_display(weapon_index: int, weapon_id, ammo, magazine, position):
	if weapon_index != -1:
		var display_instance = display_scene.instantiate()
		display_instance.swap_index = weapon_index
		v_box_container.add_child(display_instance)
		display_instance.unique_id = weapon_id
		display_instance.swap_ammo = ammo
		display_instance.swap_magazine = magazine
		display_instance.swap_position = position
	elif weapon_index == -1:
		for display in v_box_container.get_children():
			if display.unique_id == weapon_id:
				display.queue_free()

func _process(delta: float) -> void:
	if heal_timer.time_left > 0:
		heal_progress.value = heal_timer.wait_time - heal_timer.time_left
		heal_progress.value = 2.5

func healGui(heal_time):
	heal_progress.show()
	heal_progress.min_value = 0
	heal_progress.max_value = heal_time
	print(heal_time)
	heal_progress.value = 0.0
	heal_timer.start(heal_time)

func _on_heal_timer_timeout() -> void:
	heal_progress.hide()
