extends Node2D


@export var player_scene: PackedScene

@onready var bullet_manager: Node2D = $BulletManager
@onready var respawn_timer: Timer = $RespawnTimer
@onready var respawn_timer_label: Label = $"GUI/Ingame UI/RespawnTimer_label"
@onready var match_timer: Timer = $MatchTimer
@onready var notification_container: VBoxContainer = $"GUI/Ingame UI/NotificationContainer"
@onready var weapon_drop_sites: Node2D = $DropSites
@onready var drop_entities: Node2D = $DropEntities
@onready var match_time_label: Label = $"GUI/Ingame UI/Timer panel/MatchTimeLabel"
@onready var health_drop_sites: Node2D = $HealthDropSites

const weapon_drop_scene = preload("res://weapons/weapon_drop.tscn")
var health_drop_scene = preload("res://actors/health_kit.tscn")
var blood_scene = preload("res://actors/blood_splash.tscn")

var drop_array: Array
var drop_id = 0
var dropped: bool = false

var kills: int = 0
var points:Dictionary = {}
var kill_label_scene = preload("res://UI/kill_label.tscn")
var respawn_time: float = 3.0

func _ready() -> void:
	randomize()
	GlobalSignals.connect("bullet_fired", bullet_manager.handle_bullet_spawned)
	GlobalSignals.connect("grenade_launched", bullet_manager.handle_grenade_spawned)
	GlobalSignals.connect("player_died", self.trigger_spawn)
	GlobalSignals.connect("weapon_picked", self.request_update)
	GlobalSignals.connect("health_picked", self.request_update_health)
	GlobalSignals.connect("drop_all", self.request_drop_all)
	
	respawn_timer_label.hide()
	HighLevelNetworkHandler.match_started = true
	

	if multiplayer.is_server():
		await get_tree().process_frame
		HighLevelNetworkHandler.available_spawn_points = get_tree().current_scene.get_node("Spawn_points").get_children()
		for player_id in HighLevelNetworkHandler.connected_players.keys():
			var player = player_scene.instantiate()
			var spawn_index =  randi() % HighLevelNetworkHandler.available_spawn_points.size()
			var spawn_position =  HighLevelNetworkHandler.available_spawn_points.pop_at(spawn_index).global_position
			HighLevelNetworkHandler.rpc_id(player_id, "set_spawn", spawn_position)
			player.name = str(player_id)
			$Players.add_child(player)
			
			points[HighLevelNetworkHandler.connected_players[player_id]] = [0, 0, 0]
			HighLevelNetworkHandler.points = points
			
			
		dropEntities()
		HighLevelNetworkHandler.available_spawn_points.clear()
		HighLevelNetworkHandler.available_spawn_points = get_tree().current_scene.get_node("Spawn_points").get_children()
	match_time_label.text = str(HighLevelNetworkHandler.match_time)+":00"
	match_timer.start(HighLevelNetworkHandler.match_time * 60)
	#match_timer.start(3)


func trigger_spawn(player_id: int, killer: String):
	if not multiplayer.is_server(): return
	points[killer][0] += 1
	points[HighLevelNetworkHandler.connected_players[player_id]][1] += 1
	for player in points.keys():
		points[player][2] = points[player][0] - points[player][1]	
	HighLevelNetworkHandler.points = points
	HighLevelNetworkHandler.sync_scoreboard.rpc(points)
	var dead_player = $Players.find_child(str(player_id), true, false)
	if dead_player:
		dead_player.queue_free()
	var spawn_index =  randi() % HighLevelNetworkHandler.available_spawn_points.size()
	var spawn_position =  HighLevelNetworkHandler.available_spawn_points[spawn_index].global_position
	HighLevelNetworkHandler.rpc_id(player_id, "set_spawn", spawn_position)
	rpc("elimination_notice", player_id, killer)
	rpc_id(player_id, "start_respawn", respawn_time)
	await get_tree().create_timer(respawn_time).timeout	
	if not HighLevelNetworkHandler.connected_players.has(player_id):
		return
	var new_player = player_scene.instantiate()
	new_player.name = str(player_id)
	$Players.add_child(new_player)


@rpc("authority","call_local","reliable")
func start_respawn(seconds: float):
	respawn_timer_label.show()
	respawn_timer.wait_time = seconds
	respawn_timer.start()

func _process(_delta: float) -> void:
	var match_time_left = int(match_timer.time_left)
	@warning_ignore("integer_division")
	var minutes = match_time_left/60
	var seconds = match_time_left%60
	
	if seconds >= 10:
		match_time_label.text = str(minutes) + ":" + str(seconds)
	else:
		match_time_label.text = str(minutes) + ":0" + str(seconds)
	
	if seconds == 5 and minutes < HighLevelNetworkHandler.match_time:
		destroypWeapons()
	
	if seconds == 0 and minutes < HighLevelNetworkHandler.match_time:
		if !dropped:
			dropEntities()
			dropped = true
	else:
		if dropped:
			dropped = false
	
	if respawn_timer.is_stopped():
		respawn_timer_label.text = "0"
		return
	
	var time_left = respawn_timer.time_left
	time_left = int(time_left)
	respawn_timer_label.text = str(time_left)


func _on_respawn_timer_timeout() -> void:
	respawn_timer_label.hide()

@rpc("authority","call_local","reliable")
func elimination_notice(player_id: int, killer: String):
	var message: String
	var color: Color
	if multiplayer.get_unique_id() == player_id:
		message = "You were killed by " + killer
		color = Color(1.0, 0.0, 0.0, 1.0)
	elif HighLevelNetworkHandler.connected_players[multiplayer.get_unique_id()] == killer:
		message = "You killed " + HighLevelNetworkHandler.connected_players[player_id]
		color = Color(0.0, 1.0, 0.0, 1.0)
	else:
		message = killer + " has killed " + HighLevelNetworkHandler.connected_players[player_id]
		color = Color(1.0, 1.0, 1.0, 1.0)
	
	var new_notification = kill_label_scene.instantiate()
	new_notification.text = message
	new_notification.add_theme_color_override("font_color", color)
	notification_container.add_child(new_notification)

func destroypWeapons():
	for entity in drop_entities.get_children():
		entity.destroy()
	
func dropEntities():
	if not multiplayer.is_server(): return
	
	for marker in weapon_drop_sites.get_children():
		var drop_index = randi() % WeaponLibrary.weapon_texture.size()
		var random_rotation = randi() % 360 + 1
		drop_id += 1
		spawnWeapons.rpc(drop_id, drop_index, marker.global_position, random_rotation)
	
	for i in range(2):
		var random_spawn = health_drop_sites.get_children().pick_random()
		var random_rotation = randi() % 360 + 1
		drop_id += 1
		spawnHealths.rpc(drop_id, random_spawn.global_position, random_rotation)

@rpc("any_peer","call_local","reliable")
func spawnHealths(drop_id, drop_position, r_rotation):
	var drop_instance = health_drop_scene.instantiate()
	drop_instance.drop(drop_id, drop_position, r_rotation)
	drop_instance.unique_id = drop_id
	drop_entities.add_child(drop_instance)

@rpc("any_peer","call_local","reliable")
func spawnWeapons(drop_id, drop_index, drop_position, r_rotation):
	var drop_instance : WeaponDrop = weapon_drop_scene.instantiate()
	drop_instance.drop(drop_index, drop_id, drop_position, WeaponLibrary.max_ammo[drop_index], WeaponLibrary.max_magazine[drop_index], r_rotation)
	drop_instance.unique_id = drop_id
	drop_entities.add_child(drop_instance)

func request_update(swap_id, position, dropId, drop_index, current_ammo, current_magazine):
	var random_direction = Vector2.RIGHT.rotated(randf_range(0, 2 * PI))
	var random_distance = randf_range(0, 10)
	var random_rotation = randi() % 360 + 1
	updateWeaponDrop.rpc(swap_id, position + (random_direction * random_distance), random_rotation, dropId, drop_index, current_ammo, current_magazine)

func request_update_health(kit_id):
	updateHealthDrop.rpc(kit_id)


@rpc("any_peer","call_local","reliable")
func updateHealthDrop(kit_id):
	for entity in drop_entities.get_children():
		if entity.unique_id == kit_id:
			entity.queue_free()
			break


@rpc("any_peer","call_local","reliable")
func updateWeaponDrop(swap_id, position, rotation, dropId, drop_index, current_ammo, current_magazine):
	for entity in drop_entities.get_children():
		if entity.unique_id == swap_id:
			entity.queue_free()
			break
	
	drop_instances(dropId, position, rotation, drop_index, current_ammo, current_magazine)

func drop_instances(id, drop_position, rotation, drop_index, current_ammo, magazine):
	var drop_instance : WeaponDrop = weapon_drop_scene.instantiate()
	drop_instance.drop(drop_index, id, drop_position, current_ammo, magazine, rotation )
	drop_instance.unique_id = id
	drop_entities.add_child(drop_instance)

func request_drop_all(new_position,current_id, off_id, current_index, off_index, current_weapon_ammo, current_magazine, off_weapon_ammo, off_magazine):
	var random_direction = Vector2.RIGHT.rotated(randf_range(0, 2 * PI))
	var random_distance = randf_range(0, 10)
	var random_rotation = randi() % 360 + 1
	var current_position = new_position + (random_direction * random_distance)
	var current_rotation = random_rotation 
	
	random_direction = Vector2.RIGHT.rotated(randf_range(0, 2 * PI))
	random_distance = randf_range(0, 10)
	random_rotation = randi() % 360 + 1
	var off_position = new_position + (random_direction * random_distance)
	var off_rotation = random_rotation 
	 
	drop_all.rpc(current_position, off_position, current_rotation, off_rotation, current_id, off_id, current_index, off_index, current_weapon_ammo, current_magazine, off_weapon_ammo, off_magazine)


@rpc("any_peer","call_local","reliable")
func drop_all(current_position, off_position, current_rotation, off_rotation, current_id, off_id, current_index, off_index, current_weapon_ammo, current_magazine, off_weapon_ammo, off_magazine):
	drop_instances(current_id, current_position, current_rotation, current_index, current_weapon_ammo, current_magazine)
	drop_instances(off_id, off_position,off_rotation, off_index, off_weapon_ammo, off_magazine)
	
	var blood = blood_scene.instantiate()
	blood.global_position = current_position
	add_child(blood)
	
