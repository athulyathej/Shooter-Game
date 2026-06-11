extends Node

signal player_joined(players)
#signal game_started


const PORT: int = 42068
const MAX_PLAYERS: int = 4

var peer: ENetMultiplayerPeer
var connected_players = {}

var My_local_name = "Player"
var points: Dictionary = {}


func start_server(host_name) -> bool:
	My_local_name = host_name
	
	peer = ENetMultiplayerPeer.new()
	
	peer.set_bind_ip("*")
	
	var error = peer.create_server(PORT, MAX_PLAYERS)
	
	if error != OK:
		print("Failed to start server: ", error)
		return false
	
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


func _on_peer_connected(id: int):
	print("Peer ", id, "connected!")


func _on_peer_disconnected(id: int):
	if multiplayer.is_server():
		connected_players.erase(id)
		rpc("update_player_lobby", connected_players)
		print("disconnected peer ", id)
		
		var current_scene = get_tree().current_scene.get_node("Players")
		if current_scene:
			var character_to_delete = current_scene.find_child(str(id), true, false)
			
			if character_to_delete:
				character_to_delete.queue_free()


func _ready() -> void:
	multiplayer.connected_to_server.connect(_on_connected_to_server)


func _on_connected_to_server():
	rpc_id(1, "registered_player", My_local_name)


@rpc("any_peer", "call_local", "reliable")
func registered_player(new_name):
	if multiplayer.is_server():
		var sender_id = multiplayer.get_remote_sender_id()
		connected_players[sender_id] = new_name
		rpc("update_player_lobby", connected_players)


@rpc("any_peer", "call_local", "reliable")
func load_game_world(official_roaster: Dictionary):
	connected_players = official_roaster
	for id in connected_players.keys():
		points[connected_players[id]] = [0,0,0]
	print("load")
	get_tree().change_scene_to_file("res://main.tscn")
	#game_started.emit()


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
	
	connected_players.clear()
	
	call_deferred("_change_to_main_menu")


func _change_to_main_menu():
	get_tree().change_scene_to_file("res://main_menu.tscn")

@rpc("authority", "call_remote", "reliable")
func sync_scoreboard(server_dict):
	points = server_dict
