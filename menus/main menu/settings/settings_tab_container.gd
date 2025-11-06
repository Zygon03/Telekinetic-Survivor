class_name SettingsTabContainer
extends Control


@onready var button_switch_to_keyboard: Button = %ButtonSwitchToKeyboard
@onready var button_switch_to_controller: Button = %ButtonSwitchToController
@onready var margin_container_keyboard: MarginContainer = %MarginContainerKeyboard
@onready var margin_container_controller: MarginContainer = %MarginContainerController

func _ready() -> void:
	button_switch_to_keyboard.button_down.connect(on_switch_to_keyboard_pressed)
	button_switch_to_controller.button_down.connect(on_switch_to_controller_pressed)
	margin_container_controller.set_process(false)


func on_switch_to_controller_pressed() -> void:
	margin_container_controller.set_process(true)
	margin_container_controller.visible = true
	
	margin_container_keyboard.set_process(false)
	margin_container_keyboard.visible = false

func on_switch_to_keyboard_pressed() -> void:
	margin_container_controller.set_process(false)
	margin_container_controller.visible = false
	
	margin_container_keyboard.set_process(true)
	margin_container_keyboard.visible = true
