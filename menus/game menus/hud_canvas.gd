class_name HUDCanvas
extends CanvasLayer

@onready var xp_progress_bar: ProgressBar = %XP_ProgressBar
@onready var player_level: Label = %Player_Level
@onready var level_up_button: Button = %Level_Up_Button
@onready var item_info_margin_container: MarginContainer = %ItemInfo_MarginContainer
@onready var item_cycle_hint: Label = %ItemCycleHint
@onready var item_info_panel: ItemInfoPanel = %ItemInfoPanel

var focused_item_index : int = -1

signal level_up_button_pressed

func _ready() -> void:
	handle_connecting_signals()
	call_deferred("_update_all")

func _update_all():
	_update_xp_progress_bar()
	_update_level_label()
	_update_level_up_button()

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("cycle_items"):
		handle_cycle_items()

func _update_xp_progress_bar():
	xp_progress_bar.max_value = Global.player.next_level_xp
	xp_progress_bar.min_value = Global.player.current_level_start_xp
	xp_progress_bar.value = Global.player.current_xp

func _update_level_label():
	player_level.text = "Lvl " + str(Global.player.level)

func _update_level_up_button():
	level_up_button.text = "+" + str(Global.player.passive_points)
	if Global.player.passive_points <= 0:
		level_up_button.disabled = true
		level_up_button.visible = false
	else:
		level_up_button.disabled = false
		level_up_button.visible = true

func on_player_xp_gained():
	_update_xp_progress_bar()

func on_player_level_up():
	_update_xp_progress_bar()
	_update_level_label()
	_update_level_up_button()

func on_level_up_button_pressed():
	level_up_button_pressed.emit()

func on_player_touching_item():
	if focused_item_index < 0:
		focused_item_index = 0
	item_info_margin_container.visible = true
	item_info_panel.item = Global.player.touching_items[focused_item_index].item
	if Global.player.touching_items.size() > 1:
		item_cycle_hint.visible = true
	elif Global.player.touching_items.size() == 1:
		item_cycle_hint.visible = false
	else: #should always be false
		item_cycle_hint.visible = false
		item_info_margin_container.visible = false

func on_player_touching_less_items():
	if Global.player.touching_items.size() <= 0:
		item_info_margin_container.visible = false
		item_cycle_hint.visible = false
		focused_item_index = -1
	elif Global.player.touching_items.size() == 1:
		item_cycle_hint.visible = false
		focused_item_index = 0
	elif Global.player.touching_items.size() > 1:
		if focused_item_index >= Global.player.touching_items.size():
			focused_item_index = Global.player.touching_items.size() - 1
		item_cycle_hint.visible = true

func handle_cycle_items():
	if item_info_margin_container.visible and Global.player.touching_items.size() > 1:
		focused_item_index += 1
		if focused_item_index >= Global.player.touching_items.size():
			focused_item_index = 0
		
		item_info_panel.item = Global.player.touching_items[focused_item_index].item

func handle_connecting_signals():
	SignalBus.player_leveled_up.connect(on_player_level_up)
	SignalBus.player_xp_gained.connect(on_player_xp_gained)
	Global.player.touched_item.connect(on_player_touching_item)
	Global.player.touching_less_items.connect(on_player_touching_less_items)
	level_up_button.pressed.connect(on_level_up_button_pressed)
