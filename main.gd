extends Node2D


@export var player_scene: PackedScene

@onready var bullet_manager: Node2D = $BulletManager
@onready var respawn_timer: Timer = $RespawnTimer
@onready var respawn_timer_label: Label = $"GUI/Ingame UI/RespawnTimer_label"


func _ready() -> void:
	randomize()
	GlobalSignals.connect("bullet_fired", bullet_manager.handle_bullet_spawned)
	GlobalSignals.connect("player_died", self.trigger_spawn)
	
	respawn_timer_label.hide()
	if multiplayer.is_server():
		
		for player_id in HighLevelNetworkHandler.connected_players:
			var player = player_scene.instantiate()
			player.name = str(player_id)
			
			$Players.add_child(player)


func trigger_spawn(player_id: int):
	if not multiplayer.is_server(): return
	
	var dead_player = $Players.find_child(str(player_id), true, false)
	if dead_player:
		dead_player.queue_free()
	
	rpc_id(player_id, "start_respawn", 3.0)
	await get_tree().create_timer(3.0).timeout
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
	if respawn_timer.is_stopped():
		respawn_timer_label.text = "0"
		return
	
	var time_left = respawn_timer.time_left
	
	time_left = int(time_left)
	
	respawn_timer_label.text = str(time_left)
	
	


func _on_respawn_timer_timeout() -> void:
	respawn_timer_label.hide()
	
