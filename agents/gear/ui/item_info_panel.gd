class_name ItemInfoPanel
extends Control

var stat_label_scene = preload("res://menus/game menus/stat_label.tscn")

@onready var item_image: Sprite2D = %ItemImage
@onready var item_name_label: Label = %ItemNameLabel
@onready var item_tier_label: Label = %ItemTierLabel
@onready var item_tags_label: Label = %ItemTagsLabel
@onready var stats_v_box: VBoxContainer = %StatsVBox

@export var item : BaseWeapon:
	set(object):
		item = object
		if object != null:
			call_deferred("populate")

func populate():
	if stats_v_box != null:
		for child in stats_v_box.get_children():
			#remove any existing stat labels from previous item
			child.queue_free()
	item_image = item.weapon_sprite
	item_name_label.text = item.weapon_name
	item_tier_label.text = "Weapon Tier: " + str(item.weapon_tier)
	item_tags_label.text = "Tags: " + str(item.tags)
	for stat in item.stats:
		var stat_label : StatLabel = stat_label_scene.instantiate()
		stat_label.weapon_stat = stat
		#stat_label.set("size_flags_horizontal",1) #fill
		#stat_label.set("size_flags_vertical",3) #fill and expand
		stats_v_box.add_child(stat_label)
