extends Node

signal player_joined(players)
signal server_diconnected

const PORT: int = 42068
const MAX_PLAYERS: int = 10

var peer: ENetMultiplayerPeer
var connected_players = {}
var available_spawn_points = []

var My_local_name = "Player"
var points: Dictionary = {}
var match_time: int = 5
var active_player_limit: int = 4
var match_started: bool = false
var previous_lobby = {}
var new_joined = {}
var server_disconnect: bool = false
var my_spawn: Vector2 = Vector2.ZERO

const MATCH_LOADING_SCREEN_SCENE = preload("res://match_loading_screen.tscn")
var match_loading_screen_instance = null
var target_scene_path = ""
var peers_ready: Dictionary = {}

func start_server(host_name) -> bool:
	My_local_name = host_name
	
	peer = ENetMultiplayerPeer.new()
	
	peer.set_bind_ip("*")
	
	var error = peer.create_server(PORT, MAX_PLAYERS)
	
	if error != OK:
		print("Failed to start server: ", error)
		return false
	
	call_deferred("_change_to_lobby")
	multiplayer.multiplayer_peer = peer
	connected_players[1] = My_local_name	
	multiplayer.peer_connected.connect(_on_peer_connected)
	multiplayer.peer_disconnected.connect(_on_peer_disconnected)
	multiplayer.server_disconnected.connect(_on_server_disconnected)
	
	return true


func start_client(found_ip: String, client_name: String) -> void:
	My_local_name = client_name
	peer = ENetMultiplayerPeer.new()
	peer.create_client(found_ip, PORT)
	multiplayer.multiplayer_peer = peer
	
	call_deferred("_change_to_lobby")


func _on_peer_connected(id: int):
	if connected_players.size() >= active_player_limit:
		print("Lobby is full! Kicking player: ", id)
		
		multiplayer.disconnect_peer(id)
		return
	
	print("Peer ", id, "connected!")


func _on_peer_disconnected(id: int):
	if multiplayer.is_server():
		connected_players.erase(id)
		rpc("update_player_lobby", connected_players)
		print("disconnected peer ", id)
		if get_tree().current_scene != null:
			var current_scene = get_tree().current_scene.get_node("Players")
			if current_scene:
				var character_to_delete = current_scene.find_child(str(id), true, false)
				
				if character_to_delete:
					character_to_delete.queue_free()


func _ready() -> void:
	multiplayer.connected_to_server.connect(_on_connected_to_server)
	set_process(false)
	


func _on_connected_to_server():
	rpc_id(1, "registered_player", My_local_name)


@rpc("any_peer", "call_local", "reliable")
func registered_player(new_name):
	if multiplayer.is_server():
		var sender_id = multiplayer.get_remote_sender_id()
		connected_players[sender_id] = new_name
		new_joined[sender_id] = new_name
		rpc("update_player_lobby", connected_players)


func server_start_match_load(scene_path: String):
	if not multiplayer.is_server(): return
	
	for id in HighLevelNetworkHandler.connected_players:
		peers_ready[id] = false
	start_loading_sequence.rpc(scene_path)


@rpc("any_peer","call_local","reliable")
func start_loading_sequence(scene_path: String):
	target_scene_path = scene_path
	
	if not match_loading_screen_instance:
		match_loading_screen_instance = MATCH_LOADING_SCREEN_SCENE.instantiate()
		get_tree().root.add_child(match_loading_screen_instance)
	
	ResourceLoader.load_threaded_request(target_scene_path)
	set_process(true)

func _process(delta: float) -> void:
	var progress = []
	var status = ResourceLoader.load_threaded_get_status(target_scene_path, progress)
	
	if match_loading_screen_instance and progress.size() > 0:
		var progress_bar = match_loading_screen_instance.get_node_or_null("ProgressBar")
		if progress_bar:
			progress_bar.value = progress[0] * 100
	
	if status == ResourceLoader.THREAD_LOAD_LOADED:
		set_process(false)
		server_report_ready.rpc_id(1)

@rpc("any_peer","call_local","reliable")
func server_report_ready():
	if not multiplayer.is_server(): return
	
	var sender_id = multiplayer.get_remote_sender_id()
	peers_ready[sender_id] = true
	
	var all_ready = true
	for peer_id in peers_ready:
		if not peers_ready[peer_id]:
			all_ready = false
			break
	
	if all_ready:
		change_to_loaded_scene.rpc()

@rpc("any_peer","call_local","reliable")
func change_to_loaded_scene():
	var packed_scene = ResourceLoader.load_threaded_get(target_scene_path)
	
	for id in connected_players.keys():
		points[connected_players[id]] = [0,0,0]
	
	if match_loading_screen_instance:
		match_loading_screen_instance.queue_free()
		match_loading_screen_instance = null
		
	get_tree().change_scene_to_packed(packed_scene)


@rpc("any_peer", "call_local", "reliable")
func load_game_world(official_roaster: Dictionary):
	connected_players = official_roaster
	for id in connected_players.keys():
		points[connected_players[id]] = [0,0,0]
	
	get_tree().change_scene_to_file("res://main.tscn")

@rpc("any_peer", "call_local", "reliable")
func match_status() -> bool:
	return false

@rpc("authority", "call_local", "reliable")
func update_player_lobby(players):
	connected_players = players
	emit_signal("player_joined", players)

func _on_server_disconnected():
	multiplayer.multiplayer_peer = null
	connected_players.clear()

@rpc("authority","call_remote","reliable")
func force_client_disconnect():
		if multiplayer.multiplayer_peer != null:
			multiplayer.multiplayer_peer.close()
			multiplayer.multiplayer_peer = null
		
		previous_lobby = {}
		connected_players.clear()
		call_deferred("_change_to_main_menu")
		server_disconnect = true
		server_diconnected.emit()


func _change_to_main_menu():
	get_tree().change_scene_to_file("res://main_menu.tscn")

func _change_to_lobby():
	get_tree().change_scene_to_file("res://lobby.tscn")

@rpc("authority", "call_remote", "reliable")
func sync_scoreboard(server_dict):
	points = server_dict

@rpc("any_peer","call_local","reliable")
func set_spawn(position):
	my_spawn = position
