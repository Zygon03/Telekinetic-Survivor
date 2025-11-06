class_name CharacterInventory
extends Control

@onready var character_inventory_equipment: CharacterInventoryEquipment = %CharacterInventoryEquipment
@onready var character_inventory_item_details: CharacterInventoryDetails = %CharacterInventoryItemDetails
@onready var is_picking_up_item: bool = false
@onready var focused_equipped_item_index: int = -1

var default_hovered_text: String

func _ready() -> void:
	handle_connecting_signals()
	default_hovered_text = character_inventory_item_details.hovered_label.text


func on_character_hovered():
	if !is_picking_up_item:
		character_inventory_item_details.hovered_item = Global.player.equipped_items[0]


func on_weapon1_hovered():
	if !is_picking_up_item:
		character_inventory_item_details.hovered_item = Global.player.equipped_items[1]


func on_weapon2_hovered():
	if !is_picking_up_item:
		character_inventory_item_details.hovered_item = Global.player.equipped_items[2]


func on_weapon3_hovered():
	if !is_picking_up_item:
		character_inventory_item_details.hovered_item = Global.player.equipped_items[3]


func on_weapon4_hovered():
	if !is_picking_up_item:
		character_inventory_item_details.hovered_item = Global.player.equipped_items[4]


func on_weapon5_hovered():
	if !is_picking_up_item:
		character_inventory_item_details.hovered_item = Global.player.equipped_items[5]


func on_weapon6_hovered():
	if !is_picking_up_item:
		character_inventory_item_details.hovered_item = Global.player.equipped_items[6]


func on_character_clicked():
	character_inventory_item_details.focused_item = Global.player.equipped_items[0]
	if is_picking_up_item:
		character_inventory_item_details.replace_button.disabled = true
		character_inventory_item_details.replace_button.tooltip.text = "Cannot replace character power"


func on_weapon1_clicked():
	character_inventory_item_details.focused_item = Global.player.equipped_items[1]
	if is_picking_up_item:
		character_inventory_item_details.replace_button.disabled = false
		character_inventory_item_details.replace_button.tooltip.text = ""


func on_weapon2_clicked():
	character_inventory_item_details.focused_item = Global.player.equipped_items[2]
	if is_picking_up_item:
		character_inventory_item_details.replace_button.disabled = false
		character_inventory_item_details.replace_button.tooltip.text = ""


func on_weapon3_clicked():
	character_inventory_item_details.focused_item = Global.player.equipped_items[3]
	if is_picking_up_item:
		character_inventory_item_details.replace_button.disabled = false
		character_inventory_item_details.replace_button.tooltip.text = ""


func on_weapon4_clicked():
	character_inventory_item_details.focused_item = Global.player.equipped_items[4]
	if is_picking_up_item:
		character_inventory_item_details.replace_button.disabled = false
		character_inventory_item_details.replace_button.tooltip.text = ""


func on_weapon5_clicked():
	character_inventory_item_details.focused_item = Global.player.equipped_items[5]
	if is_picking_up_item:
		character_inventory_item_details.replace_button.disabled = false
		character_inventory_item_details.replace_button.tooltip.text = ""


func on_weapon6_clicked():
	character_inventory_item_details.focused_item = Global.player.equipped_items[6]
	if is_picking_up_item:
		character_inventory_item_details.replace_button.disabled = false
		character_inventory_item_details.replace_button.tooltip.text = ""
	
	
func on_weapon_picked_up():
	is_picking_up_item = true
	character_inventory_item_details.hovered_label.text = 'Picked Up Item'
	character_inventory_item_details.hovered_item = Global.player.touching_items[0].item
	character_inventory_item_details.discard_button.visible = true
	character_inventory_item_details.replace_button.visible = true
	#TODO: disable 'hovered' item details changing until user makes a choice on whether to discard/replace
	#also replace the 'hovered' label with something like 'Found Item' until choice is made


func on_discard_pressed():
	character_inventory_item_details.discard_button.visible = false
	character_inventory_item_details.replace_button.visible = false
	character_inventory_item_details.hovered_label.text = default_hovered_text
	Global.player.touching_items.remove_at(0)
	is_picking_up_item = false


func on_replace_pressed():
	character_inventory_item_details.discard_button.visible = false
	character_inventory_item_details.replace_button.visible = false
	character_inventory_item_details.hovered_label.text = default_hovered_text
	#TODO: equip this item into the slot of 'focused' item, and queue free/remove it
	Global.player.touching_items.remove_at(0)
	is_picking_up_item = false


func on_character_menu_visibility_changed():
	focused_equipped_item_index = -1


func handle_connecting_signals():
	character_inventory_equipment.character_hovered.connect(on_character_hovered)
	character_inventory_equipment.weapon1_hovered.connect(on_weapon1_hovered)
	character_inventory_equipment.weapon2_hovered.connect(on_weapon2_hovered)
	character_inventory_equipment.weapon3_hovered.connect(on_weapon3_hovered)
	character_inventory_equipment.weapon4_hovered.connect(on_weapon4_hovered)
	character_inventory_equipment.weapon5_hovered.connect(on_weapon5_hovered)
	character_inventory_equipment.weapon6_hovered.connect(on_weapon6_hovered)
	character_inventory_equipment.character_clicked.connect(on_character_clicked)
	character_inventory_equipment.weapon1_clicked.connect(on_weapon1_clicked)
	character_inventory_equipment.weapon2_clicked.connect(on_weapon2_clicked)
	character_inventory_equipment.weapon3_clicked.connect(on_weapon3_clicked)
	character_inventory_equipment.weapon4_clicked.connect(on_weapon4_clicked)
	character_inventory_equipment.weapon5_clicked.connect(on_weapon5_clicked)
	character_inventory_equipment.weapon6_clicked.connect(on_weapon6_clicked)
	Global.player.touched_item.connect(on_weapon_picked_up)
	character_inventory_item_details.discard_button.pressed.connect(on_discard_pressed)
	character_inventory_item_details.replace_button.pressed.connect(on_replace_pressed)
	SignalBus.character_menu_visibility_changed.connect(on_character_menu_visibility_changed)
