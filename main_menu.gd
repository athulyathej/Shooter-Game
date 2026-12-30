extends Node2D

@onready var errors: Control = $Menu/Errors

@onready var server_disconnect: Panel = $Menu/Errors/ServerDisconnect

const CLICK_LIGHT_SCENE = preload("res://click_light.tscn")


func _ready() -> void:
	errors.hide()
	server_disconnect.hide()
	if HighLevelNetworkHandler.server_disconnect:
		errors.show()
		server_disconnect.show()
		HighLevelNetworkHandler.server_disconnect = false
	get_tree().paused = false
	HighLevelNetworkHandler.match_started = false
	
func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var light = CLICK_LIGHT_SCENE.instantiate()
		light.global_position = get_global_mouse_position()
		get_tree().current_scene.add_child(light)
	if not server_disconnect.visible:
		return
	
	if event is InputEventScreenTouch or event is InputEventMouseButton:
		if event.is_pressed():
			var panel_rect = server_disconnect.get_global_rect()
			
			if not panel_rect.has_point(event.position):
				errors.hide()
				server_disconnect.hide()
