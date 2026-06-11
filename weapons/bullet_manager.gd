extends Node2D


func handle_bullet_spawned(bullet: Bullet, player_name: String, position: Vector2, direction: Vector2):
	add_child(bullet)
	bullet.my_player = player_name
	bullet.global_position = position
	bullet.set_direction(direction)


func handle_grenade_spawned(grenade: Grenade, player_name: String, position: Vector2, direction: Vector2):
	grenade.my_player = player_name
	grenade.set_direction(direction)
	grenade.global_position = position
	add_child(grenade)
