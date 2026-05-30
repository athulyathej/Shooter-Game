extends Node2D


const Player = preload("res://actors/player.tscn")


#@onready var capturable_base_manager: Node2D = $CapturableBaseManager
@onready var bullet_manager: Node2D = $BulletManager
#@onready var ally_map_ai: Node2D = $AllyMapAI
#@onready var enemy_map_ai: Node2D = $EnemyMapAI
#@onready var camera_2d: Camera2D = $Camera2D
#@onready var gui: CanvasLayer = $GUI
#@onready var tile_map: TileMap = $TileMap
#@onready var pathfinding: Node2D = $Pathfinding


func _ready() -> void:
	randomize()
	GlobalSignals.connect("bullet_fired", bullet_manager.handle_bullet_spawned)
	
	#var ally_respawns = $AllyRespawnPoints
	#var enemy_respawns = $EnemyRespawnPoints
	
	#pathfinding.create_navigation_map(tile_map)
	
	#var bases = capturable_base_manager.get_capturable_bases()
	#ally_map_ai.initialize(bases, ally_respawns.get_children(), pathfinding)
	#enemy_map_ai.initialize(bases, enemy_respawns.get_children(),pathfinding)
	
	#spawn_player(0)


#func spawn_player(time):
	#await get_tree().create_timer(time).timeout
	#var player = Player.instantiate()
	#add_child(player)
	#player.connect("died", self.spawn_player,3)
	


func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.is_multiplayer_authority():
		print()
