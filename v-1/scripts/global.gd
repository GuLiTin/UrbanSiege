extends Node

var current_skin_path: String = "res://sprites/pers/skin1/skin1_frames.tres"

func set_skin(path: String):
	current_skin_path = path
	save_skin()

func save_skin():
	var config = ConfigFile.new()
	config.set_value("player", "skin_path", current_skin_path)
	config.save("user://save.cfg")

func load_skin():
	var config = ConfigFile.new()
	if config.load("user://save.cfg") == OK:
		current_skin_path = config.get_value("player", "skin_path", current_skin_path)
