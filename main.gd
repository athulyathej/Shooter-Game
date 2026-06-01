extends Node2D


const Player = preload("res://actors/player.tscn")
@export var player_scene: PackedScene

#@onready var capturable_base_manager: Node2D = $CapturableBaseManager
@onready var bullet_manager: Node2D = $BulletManager
@onready var network_ui: Control = $"GUI/Network UI"



func _ready() -> void:
	randomize()
	GlobalSignals.connect("bullet_fired", bullet_manager.handle_bullet_spawned)
	
	HighLevelNetworkHandler.game_started.connect(_on_game_started)
	HighLevelNetworkHandler.connect("player_joined", self.update_lobby)


func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.is_multiplayer_authority():
		print()

func _on_game_started():
	network_ui.hide()
	
	if multiplayer.is_server():
		
		for player_id in HighLevelNetworkHandler.connected_players:
			var player = player_scene.instantiate()
			player.name = str(player_id)
			
			$Players.add_child(player)


func update_lobby(players):
	print("updated")
	network_ui.label.text = str(players)
