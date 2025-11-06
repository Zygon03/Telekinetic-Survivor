class_name WeaponStat
extends Node

@onready var tier : int = -1
@onready var type : Global.ITEM_STAT_BASE:
	set(value):
		type = value
		type_str = _get_type_str()
@onready var value : float = -1
@onready var type_str: String

func _get_type_str() -> String:
	var return_str
	match type:
		Global.ITEM_STAT_BASE.MIN_DAMAGE :
			return_str = "Minimum Damage"
		Global.ITEM_STAT_BASE.MAX_DAMAGE :
			return_str = "Maximum Damage"
		Global.ITEM_STAT_BASE.ATTACK_SPEED :
			return_str = "Attack Speed"
		Global.ITEM_STAT_BASE.CRIT_CHANCE :
			return_str = "Critical Chance"
		Global.ITEM_STAT_BASE.CRIT_MULTI :
			return_str = "Critical Multiplier"
		Global.ITEM_STAT_BASE.TARGET_RANGE :
			return_str = "Targeting Range"
		Global.ITEM_STAT_BASE.PROJECTILE_RANGE :
			return_str = "Projectile Range"
		Global.ITEM_STAT_BASE.PROJECTILE_SPEED :
			return_str = "Projectile Speed"
		Global.ITEM_STAT_BASE.NUM_PROJECTILES :
			return_str = "Projectiles"
	
	return return_str
