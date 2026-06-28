extends Node2D

@export var grenade_index: int = 0
@export var grenades: Array
@export var Grenade: PackedScene

@onready var launch_direction: Marker2D = $LaunchDirection
@onready var launcher_position: Marker2D = $Launcher_position

var current_grenade: PackedScene


func _ready() -> void:
	grenades = [Grenade, Grenade, Grenade]
	
	if grenades.size() >  0:
		current_grenade = grenades[0]


func _process(delta: float) -> void:
	if not is_multiplayer_authority():
		return
	
	
	if Input.is_action_just_released("Grenade"):
		rpc("launch", HighLevelNetworkHandler.My_local_name)

@rpc("any_peer", "call_local", "reliable")
func launch(name):
	if grenades.size() > 0:
		var grenade_instance = current_grenade.instantiate()
		var target_position = launch_direction.global_position
		var direction = (target_position - global_position).normalized()
		$LaunchSFX.play()
		GlobalSignals.emit_signal("grenade_launched", grenade_instance, name, launcher_position.global_position, direction)
		grenades.remove_at(0)
