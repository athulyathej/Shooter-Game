extends Control


@onready var server: Button = $"Hosting UI/VBoxContainer/Server"
@onready var client: Button = $"Hosting UI/VBoxContainer/Client"

@onready var option: Control = $Option
@onready var hosting_ui: Control = $"Hosting UI"
@onready var game_start_ui: Control = $"Game Start UI"
@onready var player_joined: Control = $Player_joined

@onready var player_name_label: Label = $"Game Start UI/Panel/Player_name_rect/PlayerNameLabel"
@onready var name_label: Label = $Option/Panel/OptionsPanel/NameLabel
@onready var change_name_edit: TextEdit = $Option/Panel/OptionsPanel/ChangeNameEdit
@onready var confirm_name: Button = $Option/Panel/OptionsPanel/ConfirmName
@onready var change_name_button: Button = $Option/Panel/OptionsPanel/ChangeNameButton
@onready var line_edit: LineEdit = $Player_joined/LineEdit


@onready var back_button: Button = $Back

var listener: PacketPeerUDP
var player_name: String = ""

enum State{
	EnterGame,
	Home,
	Hosting,
	Settings
}

var current_state = -1: set = set_state
var prev_state = -1

func _on_server_pressed() -> void:
	var success = HighLevelNetworkHandler.start_server(player_name)
	print("Server Start")
	
	if success:
		var my_ip = get_true_ip()
		server.text = "Host IP: " + my_ip
		
		HighLevelNetworkHandler.emit_signal("player_joined", HighLevelNetworkHandler.connected_players)
	else:
		server.text = "SERVER ALREADY HOSTED"

func _on_client_pressed() -> void:
	if client.button_pressed:
		start_listening()
	else:
		set_process(false)
		client.text = "JOIN"

func start_listening():
	listener = PacketPeerUDP.new()
	listener.bind(8910)
	
	set_process(true)
	client.text = "Listening for host..."



func _ready() -> void:
	get_tree().root.go_back_requested.connect(go_back)
	SaveGame._load()
	player_name = SaveGame.contents_to_save.player_name
	
	if player_name == "":
		set_state(State.EnterGame)
	else:
		set_state(State.Home)
		player_name_label.text = player_name
	
	hosting_ui.hide()
	multiplayer.connected_to_server.connect(_on_enet_connected)


func _process(_delta: float) -> void:
	if !line_edit.text.is_empty() and line_edit.text != player_name:
		player_name = line_edit.text
		player_name_label.text = player_name
	
	if !change_name_edit.text.is_empty() and change_name_edit.text != player_name:
		player_name = change_name_edit.text
		player_name_label.text = player_name
	
	if listener != null and listener.get_available_packet_count() > 0:
		var message = listener.get_packet().get_string_from_ascii()
		var ip_address = listener.get_packet_ip()
		
		var data_parts = message.split("|")
		
		if data_parts.size() == 3:
			var room_name = data_parts[0]
			var open_slots = int(data_parts[1])
			var max_slots =  int(data_parts[2])
			if room_name == "MyShooterGame":
				if open_slots > 0:
					print("Foung a host at: ", ip_address)
					
					set_process(false)
					listener.close()
					
					HighLevelNetworkHandler.start_client(ip_address, player_name)
					client.text = "IP found: " + ip_address
				else:
					print("Server found, but full")


func _on_enet_connected():
	client.text = "Connected! Waiting for Host..."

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


func set_state(new_state):
	if new_state == current_state:
		return
	
	prev_state = current_state
	
	for ui in get_children():
		if !ui is Button:
			ui.hide()
	
	if new_state == State.Home:
		game_start_ui.show()
		back_button.hide()
	elif new_state == State.Settings:
		option.show()
		back_button.show()
	elif new_state == State.EnterGame:
		player_joined.show()
		back_button.hide()
	elif new_state == State.Hosting:
		hosting_ui.show()
		back_button.show()
	
	current_state = new_state


func _on_exit_world_pressed() -> void:
	if multiplayer.is_server():
		multiplayer.multiplayer_peer.close()
		multiplayer.multiplayer_peer = null
	
	if multiplayer.multiplayer_peer != null:
		multiplayer.multiplayer_peer.close()
		multiplayer.multiplayer_peer = null


func _on_play_pressed() -> void:
	set_state(State.Hosting)
	server.text = "HOST"


func _on_enter_game_pressed() -> void:
	if !line_edit.text.is_empty():
		set_state(State.Home)
		SaveGame.contents_to_save.player_name = player_name
		SaveGame._save()


func _on_settings_pressed() -> void:
	set_state(State.Settings)
	name_label.text = player_name

func go_back():
	if back_button.visible:
		_on_back_pressed()
	else:
		_on_exit_game_pressed()

func _on_back_pressed() -> void:
	set_state(prev_state)
	set_process(false)
	if client.button_pressed:
		client.button_pressed = false
		client.text = "JOIN"


func _on_change_name_button_pressed() -> void:
	name_label.hide()
	change_name_button.hide()
	change_name_edit.show()
	confirm_name.show()
	back_button.hide()
	change_name_edit.text = player_name


func _on_confirm_name_pressed() -> void:
	if !change_name_edit.text.is_empty():
		name_label.show()
		change_name_button.show()
		change_name_edit.hide()
		confirm_name.hide()
		back_button.show()
		name_label.text = player_name
		SaveGame.contents_to_save.player_name = player_name
		SaveGame._save()


func _on_exit_game_pressed() -> void:
	get_tree().quit()
