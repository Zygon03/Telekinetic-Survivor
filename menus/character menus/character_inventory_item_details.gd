class_name CharacterInventoryDetails
extends Control

@onready var hovered_label: Label = %HoveredLabel
@onready var focused_label: Label = %FocusedLabel
@onready var hovered_item_info_panel: ItemInfoPanel = %HoveredItemInfoPanel
@onready var focused_item_info_panel: ItemInfoPanel = %FocusedItemInfoPanel
@onready var discard_button: Button = %DiscardButton
@onready var replace_button: Button = %ReplaceButton

@onready var hovered_item: BaseWeapon:
	set(value):
		hovered_item = value
		if value != null:
			hovered_item_info_panel.item = value
			#set_deferred("hovered_item_info_panel.item", value)
			hovered_item_info_panel.visible = true
		else:
			hovered_item_info_panel.item = null
			hovered_item_info_panel.visible = false
@onready var focused_item: BaseWeapon:
	set(value):
		focused_item = value
		if value != null:
			focused_item_info_panel.item = value
			#set_deferred("focused_item_info_panel.item",value)
			focused_item_info_panel.visible = true
		else:
			focused_item_info_panel.item = null
			focused_item_info_panel.visible = false
