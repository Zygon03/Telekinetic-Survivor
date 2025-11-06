extends Node

@onready var keybind_resource : PlayerKeybindResource = preload("res://menus/main menu/Settings/Controls/PlayerKeybindDefault.tres")

var window_mode_index : int = 0
var window_res_index : int = 0
var master_volume_value : float = 1.0
var music_volume_value : float = 1.0
var sfx_volume_value : float = 1.0

func _ready() -> void:
	handle_signals()
	init_keybind_resource()

func init_keybind_resource():
	keybind_resource.move_right_key = keybind_resource.DEFAULT_MOVE_RIGHT_KEY
	keybind_resource.move_left_key = keybind_resource.DEFAULT_MOVE_LEFT_KEY
	keybind_resource.move_up_key = keybind_resource.DEFAULT_MOVE_UP_KEY
	keybind_resource.move_down_key = keybind_resource.DEFAULT_MOVE_DOWN_KEY
	keybind_resource.dash_key = keybind_resource.DEFAULT_DASH_KEY
	keybind_resource.options_menu_key = keybind_resource.DEFAULT_OPTIONS_MENU_KEY
	keybind_resource.inventory_menu_key = keybind_resource.DEFAULT_INVENTORY_MENU_KEY

func create_storage_dictionary() -> Dictionary:
	var settings_container_dict : Dictionary = {
		"window_mode_index" : window_mode_index,
		"window_res_index" : window_res_index,
		"master_volume_value" : master_volume_value,
		"music_volume_value" : music_volume_value,
		"sfx_volume_value" : sfx_volume_value,
		"keybinds" : create_keybinds_dictionary()
	}
	
	return settings_container_dict

func create_keybinds_dictionary() -> Dictionary:
	var keybinds_container_dict = {
		keybind_resource.MOVE_RIGHT : keybind_resource.move_right_key,
		keybind_resource.MOVE_LEFT : keybind_resource.move_left_key,
		keybind_resource.MOVE_UP : keybind_resource.move_up_key,
		keybind_resource.MOVE_DOWN : keybind_resource.move_down_key,
		keybind_resource.DASH : keybind_resource.dash_key,
		keybind_resource.OPTIONS_MENU : keybind_resource.options_menu_key,
		keybind_resource.INVENTORY_MENU : keybind_resource.inventory_menu_key
	}
	return keybinds_container_dict


func on_settings_data_loaded(data : Dictionary):
	if not data == {}:
		#get each value from loaded data - use given default value if not found
		on_master_volume_set(data.get("master_volume_value", 1))
		on_music_volume_set(data.get("music_volume_value",1))
		on_sfx_volume_set(data.get("sfx_volume_value",1))
		on_window_mode_selected(data.get("window_mode_index",0))
		on_resolution_selected(data.get("window_res_index",0))
		on_keybinds_loaded(data.get("keybinds",{}))
	

func on_keybinds_loaded(data : Dictionary) -> void:
	#default to existing/default resource
	var loaded_move_right = keybind_resource.DEFAULT_MOVE_RIGHT_KEY
	var loaded_move_left = keybind_resource.DEFAULT_MOVE_LEFT_KEY
	var loaded_move_up = keybind_resource.DEFAULT_MOVE_UP_KEY
	var loaded_move_down = keybind_resource.DEFAULT_MOVE_DOWN_KEY
	var loaded_dash = keybind_resource.DEFAULT_DASH_KEY
	var loaded_options_menu = keybind_resource.DEFAULT_OPTIONS_MENU_KEY
	var loaded_inventory_menu = keybind_resource.DEFAULT_INVENTORY_MENU_KEY
	
	#try to get new loaded keycode from data dictionary. Use existing value if not found
	loaded_move_right.set_keycode(int(data.get("move_right",loaded_move_right.get_keycode())))
	loaded_move_left.set_keycode(int(data.get("move_left",loaded_move_left.get_keycode())))
	loaded_move_up.set_keycode(int(data.get("move_up",loaded_move_up.get_keycode())))
	loaded_move_down.set_keycode(int(data.get("move_down",loaded_move_down.get_keycode())))
	loaded_dash.set_keycode(int(data.get("dash",loaded_dash.get_keycode())))
	loaded_options_menu.set_keycode(int(data.get("options_menu",loaded_options_menu.get_keycode())))
	loaded_inventory_menu.set_keycode(int(data.get("inventory_menu",loaded_inventory_menu.get_keycode())))
	
	#Update our resource with loaded values
	keybind_resource.move_right_key = loaded_move_right
	keybind_resource.move_left_key = loaded_move_left
	keybind_resource.move_up_key = loaded_move_up
	keybind_resource.move_down_key = loaded_move_down
	keybind_resource.dash_key = loaded_dash
	keybind_resource.options_menu_key = loaded_options_menu
	keybind_resource.inventory_menu_key = loaded_inventory_menu

func get_keybind(action : String) -> InputEventKey:
	var myReturn = InputEventKey.new()
	match action:
		keybind_resource.MOVE_RIGHT : myReturn.keycode = keybind_resource.move_right_key.keycode
		keybind_resource.MOVE_LEFT : myReturn.keycode = keybind_resource.move_left_key.keycode
		keybind_resource.MOVE_UP : myReturn.keycode = keybind_resource.move_up_key.keycode
		keybind_resource.MOVE_DOWN : myReturn.keycode = keybind_resource.move_down_key.keycode
		keybind_resource.DASH : myReturn.keycode = keybind_resource.dash_key.keycode
		keybind_resource.OPTIONS_MENU : myReturn.keycode = keybind_resource.options_menu_key.keycode
		keybind_resource.INVENTORY_MENU : myReturn.keycode = keybind_resource.inventory_menu_key.keycode
	
	return myReturn

func on_keybind_set(action : String, event : InputEventKey) -> void:
	match action:
		keybind_resource.MOVE_RIGHT : keybind_resource.move_right_key = event
		keybind_resource.MOVE_LEFT : keybind_resource.move_left_key = event
		keybind_resource.MOVE_UP : keybind_resource.move_up_key = event
		keybind_resource.MOVE_DOWN : keybind_resource.move_down_key = event
		keybind_resource.DASH : keybind_resource.dash_key = event
		keybind_resource.OPTIONS_MENU : keybind_resource.options_menu_key = event
		keybind_resource.INVENTORY_MENU : keybind_resource.inventory_menu_key = event
		

func on_master_volume_set(value : float):
	master_volume_value = value

func on_music_volume_set(value : float):
	music_volume_value = value

func on_sfx_volume_set(value : float):
	sfx_volume_value = value

func on_window_mode_selected(index : int):
	window_mode_index = index

func on_resolution_selected(index : int):
	window_res_index = index

func handle_signals():
	SettingsSignalBus.on_master_volume_set.connect(on_master_volume_set)
	SettingsSignalBus.on_music_volume_set.connect(on_music_volume_set)
	SettingsSignalBus.on_sfx_volume_set.connect(on_sfx_volume_set)
	SettingsSignalBus.on_resolution_selected.connect(on_resolution_selected)
	SettingsSignalBus.on_window_mode_selected.connect(on_window_mode_selected)
	SettingsSignalBus.load_settings_data.connect(on_settings_data_loaded)
