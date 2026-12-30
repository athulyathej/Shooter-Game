extends Control

@onready var main_texture_rect: TouchScreenButton = $WeaponDisplay/mainTextureRect


var swap_index
var unique_id
var swap_ammo
var swap_position
var swap_magazine


func _ready() -> void:
	main_texture_rect.texture_normal = load(WeaponLibrary.weapon_texture[swap_index])

func _on_main_texture_rect_pressed() -> void:
	GlobalSignals.weapon_switched.emit(swap_index, unique_id, swap_ammo, swap_magazine, swap_position)
