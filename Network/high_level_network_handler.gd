extends Node

signal player_joined(players)
signal game_started

const PORT: int = 42068
const MAX_PLAYERS: int = 4

var peer: ENetMultiplayerPeer
var connected_players: Array = []


func start_server() -> bool:
	peer = ENetMultiplayerPeer.new()
	
	peer.set_bind_ip("*")
	
	var error = peer.create_server(PORT, MAX_PLAYERS)
	
	if error != OK:
		print("Failed to start server: ", error)
		return false
	
	multiplayer.multiplayer_peer = peer
	
	connected_players.append(1)
	#server_created.emit()
	multiplayer.peer_connected.connect(_on_peer_connected)
	multiplayer.peer_disconnected.connect(_on_player_disconnected)
	return true


func start_client(found_ip: String) -> void:
	peer = ENetMultiplayerPeer.new()
	peer.create_client(found_ip, PORT)
	multiplayer.multiplayer_peer = peer

	multiplayer.connected_to_server.connect(func(): print("Connected to host ENet Server"))

	

func _on_peer_connected(id: int):
	connected_players.append(id)
	print("Player joined lobby! Roster: ", connected_players)
	
	rpc("update_player_lobby", connected_players)


func _on_player_disconnected(id: int):
	connected_players.erase(id)

@rpc("any_peer", "call_local", "reliable")
func load_game_world(official_roaster: Array):
	
	connected_players = official_roaster
	
	game_started.emit()

@rpc("authority", "call_local", "reliable")
func update_player_lobby(players):
	emit_signal("player_joined", players)
	print("rpc")
