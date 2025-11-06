extends Control

@onready var audio_name_label: Label = $HBoxContainer/Audio_Name_Label
@onready var h_slider: HSlider = $HBoxContainer/HSlider
@onready var audio_value_label: Label = $HBoxContainer/Audio_Value_Label

@export_enum("Master","Music","SFX") var bus_name : String

var bus_index : int = 0

func _ready():
	set_label_text()
	get_bus_index_by_name()
	
	#load from saved settings onto bus
	apply_saved_setting()
	
	#Set slider and value text to existing settings
	var volume_db = AudioServer.get_bus_volume_db(bus_index)
	h_slider.value = db_to_linear(volume_db)
	set_audio_value_text()

func apply_saved_setting():
	var value : float = 1.0
	
	match bus_index:
		0:
			value = SettingsDataContainer.master_volume_value
		1:
			value = SettingsDataContainer.music_volume_value
		2:
			value = SettingsDataContainer.sfx_volume_value
	
	#Handle extraneous values
	if value > 1.0:
		value = 1
	elif value < 0.0:
		value = 0
	
	AudioServer.set_bus_volume_db(bus_index, linear_to_db(value))


func set_label_text():
	audio_name_label.text = str(bus_name) + " Volume"

func set_audio_value_text():
	audio_value_label.text = str(h_slider.value * 100) + "%"

func get_bus_index_by_name():
	bus_index = AudioServer.get_bus_index(bus_name)

func _on_h_slider_value_changed(value: float) -> void:
	AudioServer.set_bus_volume_db(bus_index, linear_to_db(value))
	set_audio_value_text()
	
	match bus_index:
		0: SettingsSignalBus.on_master_volume_set.emit(value)
			
		1: SettingsSignalBus.on_music_volume_set.emit(value)
			
		2: SettingsSignalBus.on_sfx_volume_set.emit(value)
			
