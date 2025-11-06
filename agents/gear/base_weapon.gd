class_name BaseWeapon
extends Node2D

@onready var attack_timer: Timer = %AttackTimer
@onready var animation_player: AnimationPlayer = %AnimationPlayer
@onready var weapon_sprite : Sprite2D = %WeaponSprite
@onready var center_marker: Marker2D = %CenterMarker
@onready var player: PlayerCharacter


@export var weapon_name : String = "Base Weapon"
@export var is_equipped : bool = false:
	set(value):
		is_equipped = value
		if is_equipped:
			call_deferred("update_all_stats")
@export var tags : Array[Global.WEAPON_TAG] #tags to group this weapon for passive upgrades, e.g. projectile, aoe, melee, etc. See enum in Global preload for all tags
@export var is_unique : bool = false

var weapon_tier : int = 1 #determines max tier that can be rolled for stats
var shot_once : bool = false
var stats : Array[WeaponStat]


#below stats will be populated for this specific weapon BEFORE adding/multiplying with passives and upgrades
#dependent on the stats array, and rolled for each weapon based on weapon tier
var base_min_damage : float
var base_max_damage : float
var base_attack_speed : float
var base_crit_chance : float
var base_crit_multiplier : float

#below stats to be used for determining final damage after adding/multiplying passives and upgrades
var min_damage : float
var max_damage : float
var attack_speed : float
var crit_chance : float
var crit_multiplier : float

func _init() -> void:
	init_stats()
	roll_base_stats()


func _ready() -> void:
	attack_timer.timeout.connect(on_attack_timer_timeout)


func _physics_process(_delta: float) -> void:
	pass


func init_stats():
	var stat_attack_speed : WeaponStat = WeaponStat.new()
	var stat_crit_chance : WeaponStat = WeaponStat.new()
	var stat_crit_multiplier : WeaponStat = WeaponStat.new()
	var stat_min_damage : WeaponStat = WeaponStat.new()
	var stat_max_damage : WeaponStat = WeaponStat.new()
	
	stat_attack_speed.type = Global.ITEM_STAT_BASE.ATTACK_SPEED
	stat_crit_chance.type = Global.ITEM_STAT_BASE.CRIT_CHANCE
	stat_crit_multiplier.type = Global.ITEM_STAT_BASE.CRIT_MULTI
	stat_min_damage.type = Global.ITEM_STAT_BASE.MIN_DAMAGE
	stat_max_damage.type = Global.ITEM_STAT_BASE.MAX_DAMAGE
	
	stats.append(stat_min_damage)
	stats.append(stat_max_damage)
	stats.append(stat_attack_speed)
	stats.append(stat_crit_chance)
	stats.append(stat_crit_multiplier)


func roll_base_stats(max_tier: int = 1):
	weapon_tier = Global.rng.randi_range(1,max_tier)
	pass #pass and let inherited classes handle this


func roll_precrit_damage_to_deal() -> float:
	return Global.rng.randf_range(min_damage,max_damage)


func deals_crit() -> bool:
	var crit_roll : float = Global.rng.randf()
	#crit chance is a float, randf() returns random float value between 0.0 and 1.0
	#If crit chance is 1.0 or greater, equivalent to 100% chance to crit (always crits)
	if crit_roll > crit_chance:
		#did not crit, random value exceeds crit chance
		return false
	else:
		return true


func on_attack_timer_timeout():
	if is_equipped:
		if not shot_once:
			shot_once = true
		if player == null:
			player = Global.player
		if player.health > 0:
			do_attack()


func do_attack():
	pass #allow inhertied classes to define how their attack works


func update_all_stats():
	#TODO: Update this to account for changes to stats from passive tree/etc
	#call it when player makes changes to anything that impacts weapon stats
	min_damage = base_min_damage
	max_damage = base_max_damage
	attack_speed = base_attack_speed
	crit_chance = base_crit_chance
	crit_multiplier = base_crit_multiplier
