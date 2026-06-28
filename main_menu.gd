extends Node2D

func _ready() -> void:
	get_tree().paused = false
	HighLevelNetworkHandler.match_started = false
	
