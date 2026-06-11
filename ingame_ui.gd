extends Control

@onready var panel: Panel = $Panel
@onready var pause_panel: Panel = $PausePanel
@onready var player_list: VBoxContainer = $PausePanel/ScrollContainer/PlayerList


var player_row_scene  = preload("res://PlayerRow.tscn")


func _ready() -> void:
	pause_panel.hide()
	panel.show()

func _on_exit_world_pressed() -> void:
	if multiplayer.is_server():
		HighLevelNetworkHandler.rpc("force_client_disconnect")
		
		await get_tree().create_timer(0.2).timeout
	
	
	if multiplayer.multiplayer_peer != null:
		multiplayer.multiplayer_peer.close()
		multiplayer.multiplayer_peer = null
	
	HighLevelNetworkHandler.connected_players.clear()
	#call_deferred("change_to_main_menu")
	change_to_main_menu()


func change_to_main_menu():
	get_tree().change_scene_to_file("res://main_menu.tscn")


func _process(delta: float) -> void:
	if Input.is_action_just_released("pause"):
		panel.hide()
		pause_panel.show()
		print("pause")
		update_scoreboard()


func update_scoreboard():
	print("enter")
	for child in player_list.get_children():
		child.queue_free()
	
	var sorted_keys = HighLevelNetworkHandler.points.keys()
	
	sorted_keys.sort_custom(func(a,b): return HighLevelNetworkHandler.points[a][2] > HighLevelNetworkHandler.points[b][2])
	print(sorted_keys)
	for player_name in sorted_keys:
		
		var row = player_row_scene.instantiate()
		player_list.add_child(row)
		print("add")
		row.update_stats(player_name)

func _input(event: InputEvent) -> void:
	if not pause_panel.visible:
		return
	
	if event is InputEventScreenTouch or event is InputEventMouseButton:
		if event.is_pressed():
			var panel_rect = pause_panel.get_global_rect()
			
			if not panel_rect.has_point(event.position):
				pause_panel.hide()
				panel.show()
