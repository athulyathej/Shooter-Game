extends Control


var broadcaster: PacketPeerUDP
var broadcaster_timer: Timer
var listener: PacketPeerUDP


func _on_server_pressed() -> void:
	HighLevelNetworkHandler.start_server()
	print("Server Start")
	
	start_broadcasting()


func start_broadcasting():
	broadcaster = PacketPeerUDP.new()
	broadcaster.set_broadcast_enabled(true)
	broadcaster.set_dest_address("255.255.255.255", 8910)
	
	broadcaster_timer = Timer.new()
	broadcaster_timer.wait_time = 1.0
	broadcaster_timer.autostart = true
	broadcaster_timer.timeout.connect(broadcast_message)
	add_child(broadcaster_timer)


func broadcast_message():
	broadcaster.put_packet("MyShooterGame".to_ascii_buffer())


func _on_client_pressed() -> void:
	
	start_listening()


func start_listening():
	listener = PacketPeerUDP.new()
	listener.bind(8910)
	
	set_process(true)
	print("Listening for host...")

func _ready() -> void:
	set_process(false)


func _process(_delta: float) -> void:
	if listener != null and listener.get_available_packet_count() > 0:
		var ip_address = listener.get_packet_ip()
		var message = listener.get_packet().get_string_from_ascii()
		
		if message == "MyShooterGame":
			print("Foung a host at: ", ip_address)
			
			set_process(false)
			listener.close()
			
			HighLevelNetworkHandler.start_client(ip_address)
			print("connected")


func _on_button_pressed() -> void:
	if multiplayer.is_server():
		rpc("load_game_world", HighLevelNetworkHandler.connected_players)


@rpc("any_peer", "call_local", "reliable")
func load_game_world(official_roaster: Array):
	set_process(false)
	
	HighLevelNetworkHandler.connected_players = official_roaster
	
	get_tree().change_scene_to_file("res://main.tscn")
