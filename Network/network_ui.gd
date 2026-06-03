extends Control


@onready var server: Button = $"Hosting UI/VBoxContainer/Server"
@onready var client: Button = $"Hosting UI/VBoxContainer/Client"
@onready var label: Label = $"Hosting UI/VBoxContainer/Label"
@onready var start_button: Button = $"Hosting UI/VBoxContainer/Start"
@onready var hosting_ui: Control = $"Hosting UI"
@onready var ingame_ui: Control = $"Ingame UI"


var broadcaster: PacketPeerUDP
var broadcaster_timer: Timer
var listener: PacketPeerUDP


func _on_server_pressed() -> void:
	var success = HighLevelNetworkHandler.start_server()
	print("Server Start")
	
	if success:
		var my_ip = get_true_ip()
		server.text = "Host IP: " + my_ip
		
		label.text = str(HighLevelNetworkHandler.connected_players)
		start_broadcasting()
		
		start_button.show()
		server.hide()
		client.hide()

func start_broadcasting():
	broadcaster = PacketPeerUDP.new()
	
	broadcaster_timer = Timer.new()
	broadcaster_timer.wait_time = 3.0
	broadcaster_timer.autostart = true
	broadcaster_timer.timeout.connect(sweep_subnet_for_host)
	add_child(broadcaster_timer)


#func broadcast_message():
	#var message = "MyShooterGame".to_ascii_buffer()
	#
	#var exact_target = get_subnet_broadcast()
	#broadcaster.set_dest_address(exact_target, 8910)
	#broadcaster.put_packet(message)
	#
	#broadcaster.set_dest_address("192.168.43.255", 8910)
	#broadcaster.put_packet(message)
	#
	#broadcaster.set_dest_address("255.255.255.255", 8910)
	#broadcaster.put_packet(message)


func _on_client_pressed() -> void:
	start_listening()


func start_listening():
	listener = PacketPeerUDP.new()
	listener.bind(8910)
	
	set_process(true)
	client.text = "Listening for host..."


func _ready() -> void:
	start_button.hide()
	multiplayer.connected_to_server.connect(_on_enet_connected)


func _process(_delta: float) -> void:
	if listener != null and listener.get_available_packet_count() > 0:
		var message = listener.get_packet().get_string_from_ascii()
		var ip_address = listener.get_packet_ip()
		
		if message == "MyShooterGame":
			print("Foung a host at: ", ip_address)
			
			set_process(false)
			listener.close()
			
			HighLevelNetworkHandler.start_client(ip_address)
			client.text = "IP found: " + ip_address



func _on_button_pressed() -> void:
	if multiplayer.is_server():
		broadcaster_timer.stop()
		
		HighLevelNetworkHandler.rpc("load_game_world", HighLevelNetworkHandler.connected_players)


#func get_subnet_broadcast() -> String:
	#var addresses = IP.get_local_addresses()
	#var host_ip = ""
	#
	#for addr in addresses:
		#if addr.begins_with("192.168."):
			#host_ip = addr
		#
	#if host_ip != "":
		#var parts = host_ip.split(".")
		#parts[3] = "255"
		#
		#var true_broadcast = "%s.%s.%s.%s" % [parts[0], parts[1], parts[2], parts[3]]
		#print("Broadcasting specifically to Hotspot Subnet: ", true_broadcast)
		#return true_broadcast
	#
	#return "255.255.255.255"


func _on_enet_connected():
	client.text = "Connected! Waiting for Host..."


#func _on_hotspot_force_start_pressed() -> void:
	#var typed_ip = line_edit.text.strip_edges()
	#
	#if typed_ip != "":
		#Direct_join_button.text = "Connecting..."
	#
		#HighLevelNetworkHandler.start_client(typed_ip)
	#else:
		#Direct_join_button.text = "Error: Type an IP!"


func get_true_ip():
	var addresses = IP.get_local_addresses()
	var found_ip = "127.0.0.1"
	
	for addr in addresses:
		if addr.begins_with("192.168."):
			found_ip = addr
			break
	
	if found_ip == "127.0.0.1":
		return "192.168.43.1"
	
	return found_ip


func sweep_subnet_for_host():
	var my_ip = ""
	
	for addr in IP.get_local_addresses():
		if addr.begins_with("192.168.") or addr.begins_with("10.") or addr.begins_with("172."):
			my_ip = addr
			break
	
	if my_ip == "": return
	
	var parts = my_ip.split(".")
	var base_subnet = "%s.%s.%s." % [parts[0], parts[1], parts[2]]
	
	var message = "MyShooterGame".to_ascii_buffer()
	
	for i in range(1,255):
		var target_ip = base_subnet + str(i)
		broadcaster.set_dest_address(target_ip, 8910)
		broadcaster.put_packet(message)


func _on_exit_world_pressed() -> void:
	if multiplayer.is_server():
		multiplayer.multiplayer_peer.close()
		multiplayer.multiplayer_peer = null
	
	if multiplayer.multiplayer_peer != null:
		multiplayer.multiplayer_peer.close()
		multiplayer.multiplayer_peer = null
	
