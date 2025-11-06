class_name OptionsMenu
extends Node

@onready var back_to_game_button: Button = %BackToGameButton
@onready var exit_to_main_menu_button: Button = %ExitToMainMenuButton
@onready var exit_game_button: Button = %ExitGameButton
@onready var settings_button: Button = %SettingsButton
@onready var settings_menu: SettingsMenu = %Settings_Menu
@onready var options_menu_container: MarginContainer = %OptionsMenuContainer


signal options_menu_back_to_game_pressed

func _ready() -> void:
	exit_to_main_menu_button.button_down.connect(on_exit_to_main_menu_pressed)
	exit_game_button.button_down.connect(on_exit_game_pressed)
	back_to_game_button.button_down.connect(on_back_to_game_pressed)
	settings_button.button_down.connect(settings_button_pressed)
	settings_menu.exit_settings_menu.connect(on_settings_menu_closed)
	set_process(false)

func _process(_delta: float) -> void:
	if Input.is_action_just_released("ui_cancel") or Input.is_action_just_released("options_menu"):
		on_back_to_game_pressed()

func settings_button_pressed():
	settings_menu.visible = true
	settings_menu.set_process(true)
	options_menu_container.visible = false
	set_process(false)

func on_settings_menu_closed():
	settings_menu.visible = false
	options_menu_container.visible = true
	set_process(true)

func on_back_to_game_pressed():
	set_process(false)
	self.visible = false
	options_menu_back_to_game_pressed.emit()

func on_exit_to_main_menu_pressed():
	#TODO: Save game data
	get_tree().change_scene_to_packed(preload(Global.MAIN_MENU_PATH))

func on_exit_game_pressed():
	#TODO: Save game data
	get_tree().quit()

func _exit_tree() -> void:
	get_tree().paused = false
