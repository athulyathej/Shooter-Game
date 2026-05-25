extends CanvasLayer


@onready var health_bar: ProgressBar = $MarginContainer/Rows/BottomRow/HealthSection/HealthBar
@onready var current_ammo: Label = $MarginContainer/Rows/BottomRow/AmmoSection/currentAmmo
@onready var max_ammo: Label = $MarginContainer/Rows/BottomRow/AmmoSection/MaxAmmo


var player: Player


func set_player(player: Player):
	self.player = player
	
	set_new_health_value(player.health_stat.health)
	player.connect("player_health_changed", self.set_new_health_value)
	print("test")
	
	set_weapon(player.weapon_manager.get_current_weapon())
	player.weapon_manager.connect("weapon_changed", self.set_weapon)


func set_weapon(weapon: Weapon):
	set_current_ammo(weapon.current_ammo)
	print(weapon.current_ammo)
	set_max_ammo(weapon.max_ammo)
	if not weapon.is_connected("weapon_fired", self.set_current_ammo):
		weapon.connect("weapon_fired", self.set_current_ammo)
		print("hello")

func set_new_health_value(new_health: int):
	var tween =  create_tween()
	var style
	
	tween.tween_property(health_bar, "value", new_health, 0.5)
	tween.tween_property(style, "bg_color", Color(0.84, 0.16, 0.0, 1.0), 0.2)
	tween.tween_property(style, "bg_color", Color(0.572, 0.111, 0.0, 1.0), 0.2)


func set_current_ammo(new_ammo: int):
	current_ammo.text = str(new_ammo)


func set_max_ammo(new_max_ammo: int):
	max_ammo.text = str(new_max_ammo)
