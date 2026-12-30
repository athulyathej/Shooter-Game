extends Area2D
class_name WeaponDrop

var max_ammo
var magazine
var weapon_index: int

@onready var drop_texture: TextureRect = $DropTexture

var current_ammo: int
var unique_id

func drop(drop_index, drop_id, drop_location, drop_ammo, drop_magazine, rotaion: float):
	unique_id = drop_id
	weapon_index = drop_index
	global_position = drop_location
	max_ammo = WeaponLibrary.max_ammo[weapon_index]
	current_ammo = drop_ammo
	magazine = drop_magazine
	global_rotation = rotaion
	
func _ready() -> void:
	drop_texture.texture = load(WeaponLibrary.weapon_texture[weapon_index])

func _on_body_entered(body: Node2D) -> void:
	if body is Player:
		body.weapon_swapable(unique_id, weapon_index, global_position, current_ammo, magazine)

func _on_body_exited(body: Node2D) -> void:
	if body is Player:
		body.weapon_swapable(unique_id, -1, Vector2.ZERO, -1, -1)

func destroy():
	modulate.a = 1.0
	var tween = create_tween()
	tween.tween_interval(2.0)
	tween.tween_property(self, "modulate:a", 0.0, 1.5)
	tween.finished.connect(queue_free)
