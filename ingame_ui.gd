extends Control

@onready var panel: Panel = $Panel
@onready var pause_panel: Panel = $PausePanel
@onready var player_list: VBoxContainer = $PausePanel/ScrollContainer/PlayerList
@onready var return_lobby_button: Button = $PausePanel/HBoxContainer/ReturnLobbyButton
@onready var exit_world: Button = $"PausePanel/HBoxContainer/Exit world"
@onready var score_label: Label = $PausePanel/ScoreLabel

var player_row_scene  = preload("res://PlayerRow.tscn")
var game_over: bool = false


func _ready() -> void:
	score_label.text = "SCORE"
	pause_panel.hide()
	panel.show()
	return_lobby_button.hide()

func _on_exit_world_pressed() -> void:
	get_tree().paused = false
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

func change_to_lobby():
	get_tree().change_scene_to_file("res://lobby.tscn")

func _process(delta: float) -> void:
	if Input.is_action_just_released("pause"):
		#get_tree().paused = true
		panel.hide()
		pause_panel.show()
		update_scoreboard()


func update_scoreboard():
	for child in player_list.get_children():
		child.queue_free()
	
	var sorted_keys = HighLevelNetworkHandler.points.keys()
	
	sorted_keys.sort_custom(func(a,b): return HighLevelNetworkHandler.points[a][2] > HighLevelNetworkHandler.points[b][2])
	for player_name in sorted_keys:
		
		var row = player_row_scene.instantiate()
		player_list.add_child(row)
		if player_name == HighLevelNetworkHandler.My_local_name:
			row.update_stats(player_name, Color(0.553, 1.0, 0.0, 1.0))
		else:
			row.update_stats(player_name, Color(0.469, 0.457, 0.437, 1.0))

func _input(event: InputEvent) -> void:
	if game_over or not pause_panel.visible:
		return
	
	if event is InputEventScreenTouch or event is InputEventMouseButton:
		if event.is_pressed():
			var panel_rect = pause_panel.get_global_rect()
			
			if not panel_rect.has_point(event.position):
				pause_panel.hide()
				panel.show()
				get_tree().paused = false


func _on_match_timer_timeout() -> void:
	game_over = true
	score_label.text = "GAME OVER"
	panel.hide()
	return_lobby_button.show()
	pause_panel.show()
	update_scoreboard()
	get_tree().paused = true
	HighLevelNetworkHandler.previous_lobby = HighLevelNetworkHandler.connected_players.duplicate()
	HighLevelNetworkHandler.new_joined.clear()
	HighLevelNetworkHandler.connected_players.clear()
	HighLevelNetworkHandler.match_started = false


func _on_return_lobby_button_pressed() -> void:
	get_tree().paused = false
	call_deferred("change_to_lobby")
