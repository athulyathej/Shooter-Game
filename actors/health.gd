extends Node2D

@export var max_health : float
var health : set = set_health

func set_health(new_health: float):
	health = clamp(new_health, 0, max_health)
