extends Node

signal bullet_fired(bullet: Bullet,player_name: String, position: Vector2, direction: Vector2)
signal grenade_launched(grenade: String,player_name: String, position: Vector2, direction: Vector2)
signal player_died(killer: String)
signal game_started
