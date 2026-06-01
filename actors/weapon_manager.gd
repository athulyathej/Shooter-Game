extends Node2D


signal weapon_changed(new_weapon)


@onready var current_weapon: Weapon = $Pistol
@export var weapon_index :int = 0

var weapons: Array = []


func _ready() -> void:
	weapons = get_children()
	
	for weapon in weapons:
		weapon.hide()
	
	current_weapon.show()


func _process(delta: float) -> void:
	if not is_multiplayer_authority():
		return
	
	
	if Input.is_action_pressed("shoot"):
		current_weapon.rpc("shoot")
	
	if current_weapon.current_ammo == 0 and !current_weapon.reloading:
		await current_weapon.animation_player.animation_finished
		reload()
		current_weapon.reloading = true


func initialize(team: int) -> void:
	for weapon in weapons:
		weapon.initialize(team)


func get_current_weapon() -> Weapon:
	return current_weapon

func reload():
	current_weapon.start_reload()


@rpc("any_peer", "call_local")
func switch_weapon():
	#if weapons[weapon_index] == current_weapon:
		#return
	
	current_weapon.hide()
	weapon_index += 1
	weapons[weapon_index % weapons.size()].show()
	current_weapon = weapons[weapon_index % weapons.size()]
	emit_signal("weapon_changed", current_weapon)


func _unhandled_input(event: InputEvent) -> void:
	if not is_multiplayer_authority():
		return
	
	#if current_weapon.semi_auto and event.is_action_released("shoot"):
		#current_weapon.rpc("shoot")
	if event.is_action_released("reload"):
		current_weapon.rpc("start_reload")
	elif event.is_action_released("weapon_1"):
		rpc("switch_weapon")
	#elif event.is_action_released("weapon_2"):
		#rpc("switch_weapon")
