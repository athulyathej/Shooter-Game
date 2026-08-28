extends Node2D


@export var player_scene: PackedScene

@onready var bullet_manager: Node2D = $BulletManager
@onready var respawn_timer: Timer = $RespawnTimer
@onready var respawn_timer_label: Label = $"GUI/Ingame UI/RespawnTimer_label"
@onready var gui: CanvasLayer = $GUI
@onready var ingame_ui: Control = $"GUI/Ingame UI"
@onready var match_time_label: Label = $"GUI/Ingame UI/MatchTimeLabel"
@onready var match_timer: Timer = $MatchTimer
@onready var notification_container: VBoxContainer = $"GUI/Ingame UI/NotificationContainer"


var kills: int = 0
var points:Dictionary = {}
var kill_label_scene = preload("res://UI/kill_label.tscn")
var respawn_time: float = 3.0


func _ready() -> void:
	randomize()
	GlobalSignals.connect("bullet_fired", bullet_manager.handle_bullet_spawned)
	GlobalSignals.connect("grenade_launched", bullet_manager.handle_grenade_spawned)
	GlobalSignals.connect("player_died", self.trigger_spawn)
	
	respawn_timer_label.hide()
	HighLevelNetworkHandler.match_started = true

	if multiplayer.is_server():
		
		HighLevelNetworkHandler.available_spawn_points = get_tree().current_scene.get_node("Spawn_points").get_children()
		
		for player_id in HighLevelNetworkHandler.connected_players.keys():
			var player = player_scene.instantiate()
			player.name = str(player_id)
			var spawn_index =  randi() % HighLevelNetworkHandler.available_spawn_points.size()
			player.myspawn_position = HighLevelNetworkHandler.available_spawn_points.pop_at(spawn_index).global_position
			
			$Players.add_child(player)
			
			points[HighLevelNetworkHandler.connected_players[player_id]] = [0, 0, 0]
			HighLevelNetworkHandler.points = points
	
	match_time_label.text = str(HighLevelNetworkHandler.match_time)+":00"
	match_timer.start(HighLevelNetworkHandler.match_time * 60)

func trigger_spawn(player_id: int, killer: String):
	if not multiplayer.is_server(): return
	
	points[killer][0] += 1
	points[HighLevelNetworkHandler.connected_players[player_id]][1] += 1
	for player in points.keys():
		points[player][2] = points[player][0] - points[player][1]
	
	HighLevelNetworkHandler.points = points
	HighLevelNetworkHandler.sync_scoreboard.rpc(points)
	print(points)
	var dead_player = $Players.find_child(str(player_id), true, false)
	if dead_player:
		dead_player.queue_free()
	
	rpc("elimination_notice", player_id, killer)
	
	
	rpc_id(player_id, "start_respawn", respawn_time)
	await get_tree().create_timer(respawn_time).timeout
	#respawn_timer_label.hide()
	
	if not HighLevelNetworkHandler.connected_players.has(player_id):
		return
	
	var new_player = player_scene.instantiate()
	
	new_player.name = str(player_id)
	
	$Players.add_child(new_player)

func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.is_multiplayer_authority():
		print()


@rpc("authority","call_local","reliable")
func start_respawn(seconds: float):
	respawn_timer_label.show()
	respawn_timer.wait_time = seconds
	respawn_timer.start()

func _process(delta: float) -> void:
	var match_time_left = int(match_timer.time_left)
	var minutes = match_time_left/60
	var seconds = match_time_left%60
	
	match_time_label.text = str(minutes) + ":" + str(seconds)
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
