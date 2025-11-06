extends Node

const SETTINGS_SAVE_PATH : String = "user://SettingsData.save"
const GAME_SAVE_PATH : String = "user://GameData.save"
const SAVE_PASSWORD : String = "ProbablyShouldChangeThisShitLol69"

var settings_data_dict : Dictionary = {}
var game_data_dict : Dictionary = {}

func _ready() -> void:
	SettingsSignalBus.save_settings_dictionary.connect(on_settings_save)
	SignalBus.save_game_data.connect(save_game_data)
	
	load_settings_data()
	

func on_settings_save(data : Dictionary):
	var save_settings_data_file = FileAccess.open(SETTINGS_SAVE_PATH, FileAccess.WRITE)
	
	var json_data_string = JSON.stringify(data)
	
	save_settings_data_file.store_line(json_data_string)

func load_settings_data() -> void:
	if not FileAccess.file_exists(SETTINGS_SAVE_PATH):
		return
	var save_settings_data_file = FileAccess.open(SETTINGS_SAVE_PATH, FileAccess.READ)
	var loaded_data : Dictionary = {}
	while save_settings_data_file.get_position() < save_settings_data_file.get_length():
		var json_data_string = save_settings_data_file.get_line()
		var json = JSON.new()
		json.parse(json_data_string)
		
		loaded_data = json.get_data()
	
	SettingsSignalBus.emit_load_settings_data(loaded_data)

func save_game_data(data : Dictionary):
	var save_game_data_file = FileAccess.open_encrypted_with_pass(GAME_SAVE_PATH, FileAccess.WRITE, SAVE_PASSWORD)
	
	var json_data_string = JSON.stringify(data)
	
	save_game_data_file.store_line(json_data_string)

func load_game_data() -> void:
	if not FileAccess.file_exists(GAME_SAVE_PATH):
		return #TODO: Notify user saved game not found
	var save_game_data_file = FileAccess.open_encrypted_with_pass(GAME_SAVE_PATH, FileAccess.WRITE, SAVE_PASSWORD)
	
	var loaded_data : Dictionary = {}
	while save_game_data_file.get_position() < save_game_data_file.get_length():
		var json_data_string = save_game_data_file.get_line()
		var json = JSON.new()
		json.parse(json_data_string)
		
		loaded_data = json.get_data()
	
	SignalBus.emit_load_game_data(loaded_data)
	
