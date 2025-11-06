extends Control



@onready var option_button: OptionButton = $HBoxContainer/OptionButton

const RESOLUTION_DICTIONARY : Dictionary = {
	"1152 x 648" : Vector2i(1152,648),
	"1280 x 720" : Vector2i(1280,720),
	"1920 x 1080" : Vector2i(1920,1080),
}

func _ready():
	add_resolution_items()
	option_button.item_selected.connect(on_resolution_selected)
	SettingsSignalBus.on_window_mode_selected.connect(on_window_mode_selected)
	load_resolution_setting()

func load_resolution_setting():
	var index = SettingsDataContainer.window_res_index
	#Handle if the loaded index doesn't exist
	if (index >= RESOLUTION_DICTIONARY.size() or index < 0):
		index = 0
	option_button.select(index)
	on_resolution_selected(index)
	
	#Disable resolution (window size) selection if a fullscreen mode is selected
	if DisplayServer.window_get_mode() != 0:
		option_button.disabled = true
	else:
		option_button.disabled = false

func add_resolution_items():
	for size_text in RESOLUTION_DICTIONARY:
		option_button.add_item(size_text)
		if RESOLUTION_DICTIONARY.get(size_text) == DisplayServer.screen_get_size():
			option_button.set_item_disabled(option_button.item_count - 1,true)
		else:
			option_button.set_item_disabled(option_button.item_count - 1,false)

func on_window_mode_selected(_index : int):
	load_resolution_setting()

func on_resolution_selected(index : int) -> void:
	#DisplayServer.window_set_size(RESOLUTION_DICTIONARY.values()[index])
	SettingsSignalBus.emit_on_resolution_selected(index)
