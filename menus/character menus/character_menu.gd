class_name CharacterMenu
extends Node

@onready var close: Button = %Close
@onready var tab_container: TabContainer = %TabContainer
@onready var level_value: Label = %LevelValue
@onready var xp_value: Label = %XPValue

signal character_menu_back_to_game_pressed

func _ready() -> void:
	set_process(false)
	handle_connecting_signals()


func _process(_delta: float) -> void:
	if Input.is_action_just_released("ui_cancel") or Input.is_action_just_released("inventory_menu"):
		on_back_to_game_pressed()


func on_back_to_game_pressed():
	set_process(false)
	self.visible = false
	character_menu_back_to_game_pressed.emit()


func on_character_menu_visibility_changed():
	level_value.text = str(Global.player.level)
	xp_value.text = str(Global.player.current_xp) + " / " + str(Global.player.next_level_xp)
	SignalBus.emit_character_menu_visibility_changed()


func handle_connecting_signals():
	close.button_down.connect(on_back_to_game_pressed)
	self.visibility_changed.connect(on_character_menu_visibility_changed)
