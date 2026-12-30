extends TextureRect

@onready var lobby_label: Label = $LobbyLabel

var player_name = ""

func _ready() -> void:
	lobby_label.text = player_name
