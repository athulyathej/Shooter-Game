extends Node

@warning_ignore("unused_signal")
signal bullet_fired(bullet: Bullet,player_name: String, position: Vector2, direction: Vector2)

@warning_ignore("unused_signal")
signal grenade_launched(grenade: String,player_name: String, position: Vector2, direction: Vector2)

@warning_ignore("unused_signal")
signal player_died(killer: String)

@warning_ignore("unused_signal")
signal game_started

@warning_ignore("unused_signal")
signal weapon_picked(swap_id,position: Vector2,weapon_id, weapon_index: int, current_ammo: int)

@warning_ignore("unused_signal")
signal health_picked(kit_id)

@warning_ignore("unused_signal")
signal drop_all(position: Vector2, current_id: int, off_id: int, current_index, off_index, current_ammo: int, off_ammo: int)

@warning_ignore("unused_signal")
signal add_weapon_display(display_index: int, weapon_id: int, ammo, position)

@warning_ignore("unused_signal")
signal weapon_switched(display_index: int, weapon_id: int, ammo, position)

@warning_ignore("unused_signal")
signal heal_initiated(amount: int, time: float)
