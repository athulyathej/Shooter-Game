extends Node2D


const Player = preload("res://actors/player.tscn")
@export var player_scene: PackedScene

#@onready var capturable_base_manager: Node2D = $CapturableBaseManager
@onready var bullet_manager: Node2D = $BulletManager



func _ready() -> void:
	randomize()
	GlobalSignals.connect("bullet_fired", bullet_manager.handle_bullet_spawned)
	
	if not multiplayer.is_server():
		return
	
	for player_id in HighLevelNetworkHandler.connected_players:
		
		var player = player_scene.instantiate()
		player.name = str(player_id)
		
		$Players.add_child(player)



func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.is_multiplayer_authority():
		print()
