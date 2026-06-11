extends Node2D


@onready var network_ui: Control = $"Menu/Network UI"
@onready var hosting_ui: Control = $"Menu/Network UI/Hosting UI"


func _ready() -> void:
	hosting_ui.show()

	HighLevelNetworkHandler.connect("player_joined", self.update_lobby)


func update_lobby(players):
	var lobby: Array
	for id in players.keys():
		lobby.append(players[id])
	
	network_ui.label.text = str(lobby)
