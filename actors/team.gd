extends Node2D
class_name Team


enum TeamName {
	PLAYER,
	ENEMY,
	NEUTRAL
}


@export var team: TeamName = TeamName.NEUTRAL
