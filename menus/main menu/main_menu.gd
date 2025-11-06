class_name MainMenu
extends Control

@onready var play_game_button: Button = $MarginContainer/HBoxContainer/VBoxContainer/Play_Game_Button
@onready var load_game_button: Button = $MarginContainer/HBoxContainer/VBoxContainer/Load_Game_Button
@onready var settings_button: Button = $MarginContainer/HBoxContainer/VBoxContainer/Settings_Button
@onready var exit_game_button: Button = $MarginContainer/HBoxContainer/VBoxContainer/Exit_Game_Button
@onready var margin_container: MarginContainer = $MarginContainer


@onready var settings_menu = $Settings_Menu as SettingsMenu

@onready var start_level: PackedScene = preload("res://Main Game/main_game.tscn")
const INTRO_CUTSCENE = preload("res://main game/cutscenes/intro_cutscene.tscn")

func _ready() -> void:
	handle_connecting_signals()

# Button logic
func on_play_game_pressed():
	get_tree().change_scene_to_packed(INTRO_CUTSCENE)

func on_load_game_pressed():
	pass

func on_settings_pressed():
	margin_container.visible = false
	settings_menu.set_process(true)
	settings_menu.visible = true

func on_exit_pressed():
	get_tree().quit()


#Other menu button logic
func on_exit_settings_menu():
	margin_container.visible = true
	settings_menu.set_process(false)
	settings_menu.visible = false
	

func handle_connecting_signals():
	play_game_button.button_down.connect(on_play_game_pressed)
	load_game_button.button_down.connect(on_load_game_pressed)
	settings_button.button_down.connect(on_settings_pressed)
	exit_game_button.button_down.connect(on_exit_pressed)
	settings_menu.exit_settings_menu.connect(on_exit_settings_menu)
