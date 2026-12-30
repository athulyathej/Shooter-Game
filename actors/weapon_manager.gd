extends Node2D

signal weapon_changed(new_weapon, off_weapon)

@onready var current_weapon: Weapon
@onready var off_weapon: Weapon

@export var weapon_index :int = 0

var weapons: Array = []
var current_weapon_index: int = 0


func _ready() -> void:
	if is_multiplayer_authority():
		GlobalSignals.connect("weapon_switched",self.pick_weapon)
	
	
	initialize_weapon(0)
	initialize_weapon(1)
	
	current_weapon = weapons[current_weapon_index]
	off_weapon = weapons[(current_weapon_index + 1)%weapons.size()]
	
	off_weapon.hide()
	
	current_weapon.show()


@rpc("any_peer","call_local","reliable")
func initialize_weapon(weapon_Index):
	var weapon_instance = WeaponLibrary.weapon_scene[weapon_Index].instantiate()
	weapon_instance.weapon_id = weapon_instance.get_instance_id()
	add_child(weapon_instance)
	weapons.append(weapon_instance)


@rpc("any_peer","call_local","reliable")
func add_weapon(weapon_Index, swap_id, weapon_pos, ammo, magazine):
	var weapon_instance = WeaponLibrary.weapon_scene[weapon_Index].instantiate()
	add_child(weapon_instance)
	current_weapon.queue_free()
	weapons[current_weapon_index] = weapon_instance
	current_weapon = weapons[current_weapon_index]
	current_weapon.weapon_id = swap_id
	current_weapon.current_ammo = ammo
	current_weapon.magazine = magazine
	current_weapon.switch_weapon_sfx.play()


func _process(delta: float) -> void:
	if not is_multiplayer_authority():
		return
	
	if Input.is_action_pressed("shoot"):
		current_weapon.rpc("shoot", HighLevelNetworkHandler.My_local_name)
	
	if current_weapon.current_ammo == 0 and !current_weapon.reloading:
		await current_weapon.animation_player.animation_finished
		reload()


func pick_weapon(switch_index, swap_id, swap_ammo, swap_magazine, swap_position):
	if switch_index != -1:
		request_pickup(swap_id, swap_position)
		rpc("add_weapon", switch_index, swap_id, current_weapon_index, swap_ammo, swap_magazine)
		emit_signal("weapon_changed", current_weapon, off_weapon)
		switch_index = -1


func request_pickup(swap_id, swap_position):
	GlobalSignals.weapon_picked.emit(swap_id, swap_position, current_weapon.weapon_id, current_weapon.weapon_index, current_weapon.current_ammo, current_weapon.magazine)


@rpc("any_peer","call_local","reliable")
func drop_all():
	GlobalSignals.drop_all.emit(global_position,current_weapon.weapon_id, off_weapon.weapon_id, current_weapon.weapon_index, off_weapon.weapon_index, current_weapon.current_ammo, current_weapon.magazine, off_weapon.current_ammo, off_weapon.magazine)


func initialize(team: int) -> void:
	for weapon in weapons:
		weapon.initialize(team)


func get_current_weapon() -> Weapon:
	return current_weapon


func get_off_weapon() -> Weapon:
	return off_weapon


func reload():
	current_weapon.rpc("start_reload")


@rpc("any_peer", "call_local")
func switch_weapon():
	current_weapon.reloading = false
	current_weapon.switch_weapon_sfx.play()
	current_weapon.hide()
	weapon_index += 1
	current_weapon_index = weapon_index % weapons.size()
	current_weapon = weapons[current_weapon_index]
	off_weapon = weapons[(current_weapon_index + 1)%weapons.size()]
	current_weapon.show()
	emit_signal("weapon_changed", current_weapon, off_weapon)
	if current_weapon.current_ammo == 0 and !current_weapon.reloading:
		#await current_weapon.animation_player.animation_finished
		reload()


func _unhandled_input(event: InputEvent) -> void:
	if not is_multiplayer_authority():
		return
	
	if event.is_action_released("reload"):
		current_weapon.rpc("start_reload")
	elif event.is_action_released("weapon_1"):
		rpc("switch_weapon")
