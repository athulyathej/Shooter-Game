extends Panel

@onready var name_label: Label = $MarginContainer/PlayerRow/NameLabel
@onready var kill_label: Label = $MarginContainer/PlayerRow/KillLabel
@onready var death_label: Label = $MarginContainer/PlayerRow/DeathLabel
@onready var score_label: Label = $MarginContainer/PlayerRow/ScoreLabel


func update_stats(player_name: String, color: Color):
	name_label.text = player_name
	kill_label.text = str(HighLevelNetworkHandler.points[player_name][0])
	death_label.text = str(HighLevelNetworkHandler.points[player_name][1])
	score_label.text = str(HighLevelNetworkHandler.points[player_name][2])
	death_label.self_modulate = Color(1.0, 0.0, 0.0, 1.0)
	self_modulate = color
