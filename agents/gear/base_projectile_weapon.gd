class_name BaseProjectileWeapon
extends BaseWeapon

@onready var projectile_spawner: Marker2D = %ProjectileSpawner
@onready var targeting_area_2d: Area2D = %TargetingArea2D
@onready var targeting_shape: CollisionShape2D = %TargetingShape2D

@export var targeting_priority : Global.TARGET_PRIORITY = Global.TARGET_PRIORITY.LEAST_HEALTH

#below stats will be populated for this specific weapon BEFORE adding/multiplying with passives and upgrades
#dependent on the stats array, and rolled for each weapon based on weapon tier
var base_num_projectiles : int
var base_targeting_range : float
var base_projectile_range : float
var base_projectile_speed : float

#below stats to be used for determining final damage after adding/multiplying passives and upgrades
var targeting_range: float
var projectile_range: float
var projectile_speed: float
var num_projectiles: int

var target_enemy : BaseEnemy = null
var enemies_in_range : Array[Node2D]

func _ready() -> void:
	super()


func _physics_process(delta: float) -> void:
	super(delta)
	if is_equipped:
		handle_shooting()


func _set_target_area_size():
	targeting_shape.shape.set_deferred("radius",targeting_range)


func _set_projectile_range():
	projectile_range = targeting_range


func _check_target_area_size():
	if targeting_shape.shape.radius != targeting_range:
		_set_target_area_size()
		_set_projectile_range()


func init_stats():
	#Base Weapon stat call
	super()
	
	var stat_num_projectiles : WeaponStat = WeaponStat.new()
	var stat_projectile_range : WeaponStat = WeaponStat.new()
	var stat_targeting_range : WeaponStat = WeaponStat.new()
	var stat_projectile_speed : WeaponStat = WeaponStat.new()
	
	stat_num_projectiles.type = Global.ITEM_STAT_BASE.NUM_PROJECTILES
	stat_projectile_range.type = Global.ITEM_STAT_BASE.PROJECTILE_RANGE
	stat_targeting_range.type = Global.ITEM_STAT_BASE.TARGET_RANGE
	stat_projectile_speed.type = Global.ITEM_STAT_BASE.PROJECTILE_SPEED
	
	stats.append(stat_num_projectiles)
	stats.append(stat_projectile_range)
	stats.append(stat_targeting_range)
	stats.append(stat_projectile_speed)


func roll_base_stats(max_tier: int = 1):
	super()
	pass #pass and let inherited classes handle this


func handle_shooting():
	#aim at the appropriate target (mouse, or prioritized target in range)
	#and shoot + start the attack timer if it is not already running
	if  targeting_priority == Global.TARGET_PRIORITY.MOUSE:
		handle_mouse_target_shooting()
	else:
		handle_priority_target_shooting()


func handle_mouse_target_shooting():
	aim_at_mouse()
	if attack_timer.is_stopped() and attack_speed > 0:
		attack_timer.start(1/attack_speed)
		do_attack()


func handle_priority_target_shooting():
	enemies_in_range = targeting_area_2d.get_overlapping_bodies()
	target_enemy = choose_target(enemies_in_range)
	if enemies_in_range.size() > 0:
		if target_enemy != null:
			look_at(target_enemy.global_position)
			if attack_timer.is_stopped() and attack_speed > 0:
				attack_timer.start(1/attack_speed)
				do_attack()


func update_all_stats():
	super()
	#TODO: adjust from base stats based on upgrades/passives
	projectile_speed = base_projectile_speed
	targeting_range = base_targeting_range
	projectile_range = base_projectile_range
	num_projectiles = base_num_projectiles
	if is_equipped:
		_check_target_area_size()


func aim_at_mouse():
	var mouse_pos = get_global_mouse_position()
	look_at(mouse_pos)


func choose_target(enemy_list: Array[Node2D]) -> BaseEnemy:
	#choose a single BaseEnemy type node from the given array based on the selected target_priority
	var selected_target : BaseEnemy = null
	var previous_enemy_health : float = -1.0
	var previous_enemy_distance : float = -1.0
	
	for enemy in enemy_list:
		if enemy is BaseEnemy:
			#only care about nodes that inherit from BaseEnemy class
			#cast as this type so we can access health property
			var cur_enemy: BaseEnemy = enemy
			if cur_enemy.health <= 0:
				continue #don't target enemies that are dead/dying
			
			match targeting_priority:
				Global.TARGET_PRIORITY.CLOSEST:
					var cur_distance := global_position.distance_squared_to(cur_enemy.global_position)
					if previous_enemy_distance < 0 or cur_distance < previous_enemy_distance:
						selected_target = cur_enemy
						previous_enemy_distance = cur_distance
						
				Global.TARGET_PRIORITY.FARTHEST:
					var cur_distance := global_position.distance_squared_to(cur_enemy.global_position)
					if previous_enemy_distance < 0 or cur_distance > previous_enemy_distance:
						selected_target = cur_enemy
						previous_enemy_distance = cur_distance
					
				Global.TARGET_PRIORITY.FIRST:
					#immediately return out of the method for first enemy that meets basic criteria
					return cur_enemy
					
				Global.TARGET_PRIORITY.LAST:
					#update to latest enemy every time until done to get last.
					#This may seem to unnecissarily loop over every element, 
					#but it ensures we don't select a non-BaseEnemy node or some enemy that already has 0 hp
					selected_target = cur_enemy
					
				Global.TARGET_PRIORITY.MOST_HEALTH:
					if previous_enemy_health < 0 or cur_enemy.health > previous_enemy_health:
						selected_target = cur_enemy
						previous_enemy_health = cur_enemy.health
					
				Global.TARGET_PRIORITY.LEAST_HEALTH:
					if previous_enemy_health < 0 or cur_enemy.health < previous_enemy_health:
						selected_target = cur_enemy
						previous_enemy_health = cur_enemy.health
					
				Global.TARGET_PRIORITY.HIGHEST_PERCENT_HEALTH:
					if previous_enemy_health < 0 or (cur_enemy.health/cur_enemy.max_health) > previous_enemy_health:
						selected_target = cur_enemy
						previous_enemy_health = cur_enemy.health/cur_enemy.max_health
					
				Global.TARGET_PRIORITY.LOWEST_PERCENT_HEALTH:
					if previous_enemy_health < 0 or (cur_enemy.health/cur_enemy.max_health) < previous_enemy_health:
						selected_target = cur_enemy
						previous_enemy_health = cur_enemy.health/cur_enemy.max_health
					
				Global.TARGET_PRIORITY.RANDOM:
					if selected_target == null:
						#make sure we select something if there is at least one valid target
						selected_target = cur_enemy
					else:
						#TODO: not sure how to handle logic here for randomly selecting from only the valid enemies
						#in the array - just pass for now, meaning RANDOM will behave like FIRST until changed
						pass
					
	return selected_target


func do_attack():
	super()
	if enemies_in_range.size() <= 0:
		attack_timer.stop()
	else:
		shoot_projectile()


func shoot_projectile():
	#pass and allow inherited weapon class to determine specific logic for how projectile behaves
	pass
