extends Node2D

@onready var players_label: Label = $CanvasLayer/LobbyUI/Panel/PlayersLabel
@onready var start_button: Button = $CanvasLayer/LobbyUI/Panel/StartButton
@onready var match_time_spin: SpinBox = $CanvasLayer/LobbyUI/VBoxContainer/GameTimeLabel/MatchTimeSpin
@onready var max_player_spin: SpinBox = $CanvasLayer/LobbyUI/VBoxContainer/MaxPlayersLabel/MaxPlayerSpin
@onready var lobby_container: VBoxContainer = $CanvasLayer/LobbyUI/Panel/ScrollContainer/LobbyContainer

var broadcaster: PacketPeerUDP
var broadcaster_timer: Timer

const CLICK_LIGHT_SCENE = preload("res://click_light.tscn")
const LOBBY_DETAIL_SCENE = preload("res://UI/lobby_detail.tscn")

func _ready() -> void:
	get_tree().root.go_back_requested.connect(_on_server_back_pressed)
	HighLevelNetworkHandler.connect("player_joined", self.update_lobby)
	start_button.hide()
		
	if multiplayer.is_server():
		HighLevelNetworkHandler.connected_players[1] = HighLevelNetworkHandler.My_local_name
		start_button.show()
		update_lobby(HighLevelNetworkHandler.connected_players)
		start_broadcasting()
		match_time_spin.editable = true
		max_player_spin.editable = true
	else:
		HighLevelNetworkHandler.rpc_id(1, "registered_player", HighLevelNetworkHandler.My_local_name)
		match_time_spin.editable = false
		max_player_spin.editable = false


func update_lobby(players):
	#var lobby: Array
	for child in lobby_container.get_children():
		child.queue_free()
	for id in players.keys():
		var lobby_instance = LOBBY_DETAIL_SCENE.instantiate()
		lobby_instance.player_name = players[id]
		lobby_container.add_child(lobby_instance)
		#lobby.append(players[id])
		#lobby_container.add
	
	#players_label.text = str(lobby)

func _on_start_button_pressed() -> void:
	if multiplayer.is_server():
		broadcaster_timer.stop()
		
		for id in HighLevelNetworkHandler.previous_lobby:
			if not id in HighLevelNetworkHandler.connected_players:
				HighLevelNetworkHandler.rpc_id(id, "force_client_disconnect")
		
		HighLevelNetworkHandler.server_start_match_load("res://main.tscn")
		
		#if HighLevelNetworkHandler.previous_lobby != {}:
			#for id in HighLevelNetworkHandler.previous_lobby:
				#if id in HighLevelNetworkHandler.connected_players.keys():
					#HighLevelNetworkHandler.rpc_id(id,"load_game_world", HighLevelNetworkHandler.connected_players)
				#else:
					#HighLevelNetworkHandler.rpc_id(id, "force_client_disconnect")
				#
			#for id in HighLevelNetworkHandler.new_joined:
				#if id in HighLevelNetworkHandler.connected_players.keys():
					#HighLevelNetworkHandler.rpc_id(id,"load_game_world", HighLevelNetworkHandler.connected_players)
				#else:
					#HighLevelNetworkHandler.rpc_id(id, "force_client_disconnect")
		#else:
			#for id in HighLevelNetworkHandler.connected_players.keys():
				#HighLevelNetworkHandler.rpc_id(id,"load_game_world", HighLevelNetworkHandler.connected_players)

func start_broadcasting():
	broadcaster = PacketPeerUDP.new()
	
	broadcaster_timer = Timer.new()
	broadcaster_timer.wait_time = 3.0
	broadcaster_timer.autostart = true
	broadcaster_timer.timeout.connect(sweep_subnet_for_host)
	add_child(broadcaster_timer)


func sweep_subnet_for_host():
	var my_ip = ""
	
	for addr in IP.get_local_addresses():
		if addr.begins_with("192.168.") or addr.begins_with("10.") or addr.begins_with("172."):
			my_ip = addr
			break
	
	if my_ip == "": return
	
	var parts = my_ip.split(".")
	var base_subnet = "%s.%s.%s." % [parts[0], parts[1], parts[2]]
	var game_name = "MyShooterGame"
	
	var current_players = HighLevelNetworkHandler.connected_players.size()
	var open_slots = HighLevelNetworkHandler.active_player_limit - current_players
	
	var message = game_name + "|" + str(open_slots) + "|" + str(HighLevelNetworkHandler.active_player_limit)
	
	
	for i in range(1,255):
		var target_ip = base_subnet + str(i)
		broadcaster.set_dest_address(target_ip, 8910)
		broadcaster.put_packet(message.to_ascii_buffer())


func _on_server_back_pressed() -> void:
	if multiplayer.is_server():
		HighLevelNetworkHandler.rpc("force_client_disconnect")
		
		await get_tree().create_timer(0.2).timeout
	
	if multiplayer.multiplayer_peer != null:
		multiplayer.multiplayer_peer.close()
		multiplayer.multiplayer_peer = null

	HighLevelNetworkHandler.connected_players.clear()
	change_to_main_menu()


func change_to_main_menu():
	get_tree().change_scene_to_file("res://main_menu.tscn")


func _on_match_time_spin_value_changed(value: float) -> void:
	rpc("update_match_time", value)


func _on_max_player_spin_value_changed(value: float) -> void:
	rpc("update_max_players", value)

@rpc("authority","call_local","reliable")
func update_match_time(value):
	HighLevelNetworkHandler.match_time = int(value)
	match_time_spin.value = value

@rpc("authority","call_local","reliable")
func update_max_players(value):
	HighLevelNetworkHandler.active_player_limit = int(value)
	max_player_spin.value = value

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var light = CLICK_LIGHT_SCENE.instantiate()
		light.global_position = get_global_mouse_position()
		get_tree().current_scene.add_child(light)
