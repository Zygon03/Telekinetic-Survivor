class_name StatLabel
extends Control

@onready var stat_type_lbl: Label = %StatType
@onready var stat_value_lbl: Label = %StatValue
@onready var stat_tier_lbl: Label = %StatTier

@export var weapon_stat: WeaponStat:
	set(object):
		weapon_stat = object
		call_deferred("populate")
		

@export var stat_type: Global.ITEM_STAT_BASE:
	set(value):
		stat_type = value
@export var stat_value: float:
	set(value):
		stat_value = value
		if Global.is_whole_number(value):
			stat_value_lbl.text = str(int(value))
		elif Global.round_to_dec(value, 2) == Global.round_to_dec(value, 1):
			stat_value_lbl.text = str(Global.round_to_dec(value, 1))
		else:
			stat_value_lbl.text = str(Global.round_to_dec(value, 2))
@export var stat_tier: int:
	set(value):
		stat_tier = value
		stat_tier_lbl.text = "Tier " + str(value)

func populate():
	stat_type = weapon_stat.type
	stat_type_lbl.text = weapon_stat.type_str
	stat_value = weapon_stat.value
	stat_tier = weapon_stat.tier
