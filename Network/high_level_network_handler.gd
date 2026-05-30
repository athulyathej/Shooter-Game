extends Node

signal server_created

const PORT: int = 42068

var peer: ENetMultiplayerPeer


func start_server() -> void:
	peer = ENetMultiplayerPeer.new()
	peer.create_server(PORT)
	multiplayer.multiplayer_peer = peer
	
	server_created.emit()


func start_client(found_ip: String) -> void:
	peer = ENetMultiplayerPeer.new()
	peer.create_client(found_ip, PORT)
	multiplayer.multiplayer_peer = peer
