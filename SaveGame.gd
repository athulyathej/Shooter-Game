extends Node

const save_location = "user://SaveFile.json"

var contents_to_save: Dictionary = {
	"player_name": "",
}

func _ready() -> void:
	_load()

func _save():
	var file = FileAccess.open_encrypted_with_pass(save_location, FileAccess.WRITE, "6453271hf")
	file.store_var(contents_to_save.duplicate())
	file.close()

func _load():
	if FileAccess.file_exists(save_location):
		var file = FileAccess.open_encrypted_with_pass(save_location, FileAccess.READ, "6453271hf")
		var data = file.get_var()
		file.close()
		
		var save_data = data.duplicate()
		contents_to_save.player_name = save_data.player_name
