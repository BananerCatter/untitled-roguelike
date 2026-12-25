extends Node

const  SAVE_DIR: String = "user://saves/"
const SAVE_FILE_NAME: String = "save.tres"
const OPTIONS_FILE_NAME: String = "options.tres"
var save_file = SaveFile.new()
var settings_file = SettingsFile.new()

func _ready() -> void:
	verify_save_dir(SAVE_DIR)

	
func save_json_data(path:String) ->void:
# Thought daughter or JSON?
	var file = FileAccess.open_compressed(path,FileAccess.WRITE)
	if file == null:
		print(FileAccess.get_open_error())
		return
	var data:Dictionary = {
		"options":{
			"spawn_in_dungeon" : settings_file.spawn_in_dungeon
		}
	}
	var json_string:String = JSON.stringify(data, "\t")
	file.store_string(json_string)
	file.close()

func save_resource_data(path:String) -> void:
	ResourceSaver.save(save_file, path)
	
func load_json_data(path:String)->void:
	if FileAccess.file_exists(path):
		var file = FileAccess.open_compressed(path, FileAccess.READ)
		if file == null:
			print(FileAccess.get_open_error())
			return
		var contents = file.get_as_text()
		var data = JSON.parse_string(contents)
		if data == null:
			printerr("Cannot parse %s as a json_string: (%s). Have you tried using the medicine drug?" %[path,contents])
			return
	else:
		print("Cannot open non existent file at %s! What did you do?!" %[path])

func load_resource_data(path:String) ->void:
	ResourceLoader.load(save_file,path)

func verify_save_dir(save_dir:String) ->void:
	DirAccess.make_dir_absolute(save_dir)
