extends TouchScreenButton

var swap_index
var unique_id
var swap_ammo
var swap_position

func _on_pressed() -> void:
	GlobalSignals.weapon_switched.emit(swap_index, unique_id, swap_ammo, swap_position)
