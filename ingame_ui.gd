extends Control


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
