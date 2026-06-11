extends HBoxContainer

@onready var name_label: Label = $NameLabel
@onready var kill_label: Label = $KillLabel
@onready var death_label: Label = $DeathLabel
@onready var score_label: Label = $ScoreLabel


func update_stats(player_name: String):
	name_label.text = player_name
	kill_label.text = str(HighLevelNetworkHandler.points[player_name][0])
	death_label.text = str(HighLevelNetworkHandler.points[player_name][1])
	score_label.text = str(HighLevelNetworkHandler.points[player_name][2])
