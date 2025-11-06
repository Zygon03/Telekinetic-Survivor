class_name SettingsMenu
extends Control

@onready var settings_exit_button: Button = $MarginContainer/VBoxContainer/Settings_Exit_Button

signal exit_settings_menu

func _ready() -> void:
	settings_exit_button.button_down.connect(on_exit_pressed)
	set_process(false)

func _process(_delta: float) -> void:
	if Input.is_action_just_released("ui_cancel"):
		on_exit_pressed()

func on_exit_pressed():
	exit_settings_menu.emit()
	SettingsSignalBus.emit_save_settings_dictionary(SettingsDataContainer.create_storage_dictionary())
	set_process(false)
