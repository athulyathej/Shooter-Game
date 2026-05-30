extends Node

signal server_created

const PORT: int = 42068
const MAX_PLAYERS: int = 4

var peer: ENetMultiplayerPeer
var connected_players: Array = []


func start_server() -> void:
	peer = ENetMultiplayerPeer.new()
	peer.create_server(PORT, MAX_PLAYERS)
	multiplayer.multiplayer_peer = peer
	
	connected_players.append(1)
	#server_created.emit()
	multiplayer.peer_connected.connect(_on_peer_connected)
	multiplayer.peer_disconnected.connect(_on_player_disconnected)


func start_client(found_ip: String) -> void:
	peer = ENetMultiplayerPeer.new()
	peer.create_client(found_ip, PORT)
	multiplayer.multiplayer_peer = peer


func _on_peer_connected(id: int):
	connected_players.append(id)
	print("Player joined lobby! Roster: ", connected_players)


func _on_player_disconnected(id: int):
	connected_players.erase(id)
