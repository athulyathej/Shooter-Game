extends MultiplayerSpawner


@export var network_player: PackedScene


func _ready() -> void:
	multiplayer.peer_connected.connect(spawn_player)
	
	HighLevelNetworkHandler.server_created.connect(add_host_player)
	
func spawn_player(id: int) -> void:
	if !multiplayer.is_server(): return
	
	var player: Node = network_player.instantiate()
	player.name = str(id)
	
	var spawn_node = get_node(spawn_path)
	
	spawn_node.call_deferred("add_child", player)
	#player.connect("died", self.spawn_player,id)


func add_host_player():
	spawn_player(1)
