extends Node

const  SAVE_DIR: String = "user://saves/"
const SAVE_FILE_NAME: String = "save.tres"
const OPTIONS_FILE_NAME: String = "options.json"
var save_file = SaveFile.new()
var settings_file = SettingsFile.new()
signal data_loaded

func _ready() -> void:
	verify_save_dir(SAVE_DIR)

	
func save_json_data(path:String) ->void:

	var file = FileAccess.open(path,FileAccess.WRITE)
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
	print ("Settings saved to %s !" %[path])
	#Ok so you DO work!

func save_resource_data(path: String) -> void:
	if save_file == null:
		print("Not an error, just nothing to save!")
		return

	var error := ResourceSaver.save(save_file, path)

	if error == OK:
		print("Game saved to %s !" % path)
	else:
		push_error("Failed to save game data. Error: " + str(error))

func load_json_data(path:String)->void:
	if FileAccess.file_exists(path):
		var file = FileAccess.open(path, FileAccess.READ)
		if file == null:
			print(FileAccess.get_open_error())
			return
		var contents = file.get_as_text()
		var data = JSON.parse_string(contents)
		if data == null:
			printerr("Cannot parse %s as a json_string: (%s). Have you tried using the medicine drug?" %[path,contents])
			return
		settings_file = SettingsFile.new()
		settings_file.spawn_in_dungeon = data.options.spawn_in_dungeon
		print (settings_file.spawn_in_dungeon)
	else:
		print("Cannot open non existent file at %s! What did you do?!" %[path])

func load_resource_data(path: String) -> void:
	if not ResourceLoader.exists(path):
		save_file = SaveFile.new()
		return

	var loaded_resource = ResourceLoader.load(path, "SaveFile")

	if loaded_resource == null:
		save_file = SaveFile.new()
		push_warning("Failed to load save file. Using default save data.")
		return

	save_file = loaded_resource

func verify_save_dir(save_dir: String) -> void:
	if not DirAccess.dir_exists_absolute(save_dir):
		DirAccess.make_dir_recursive_absolute(save_dir)

func save_data() ->void:
	save_json_data(SAVE_DIR+OPTIONS_FILE_NAME)
	save_resource_data(SAVE_DIR+SAVE_FILE_NAME)	

func load_data() -> void:
	load_json_data(SAVE_DIR+OPTIONS_FILE_NAME)
	load_resource_data(SAVE_DIR+SAVE_FILE_NAME)
	data_loaded.emit()

func reset_save() -> void:
	save_file= SaveFile.new()
	
