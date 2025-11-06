class_name Shotgun
extends BaseProjectileWeapon

const PROJECTILE_SCENE = preload("res://agents/projectiles/shotgun_projectile.tscn")

func _ready() -> void:
	super()

func _physics_process(delta: float) -> void:
	super(delta)

func roll_base_stats(max_tier: int = 1):
	#roll the base stats for this specific item. These are not affected by passives/upgrades
	super()
	weapon_name = "Shotgun"
	for stat in stats:
		stat.tier = Global.rng.randi_range(1,weapon_tier)
		match stat.type:
			Global.ITEM_STAT_BASE.MIN_DAMAGE :
				base_min_damage = 3
				stat.value = base_min_damage
			Global.ITEM_STAT_BASE.MAX_DAMAGE :
				base_max_damage = 7
				stat.value = base_max_damage
			Global.ITEM_STAT_BASE.ATTACK_SPEED :
				base_attack_speed = 0.5
				stat.value = base_attack_speed
			Global.ITEM_STAT_BASE.CRIT_CHANCE :
				base_crit_chance = 0.08
				stat.value = base_crit_chance
			Global.ITEM_STAT_BASE.CRIT_MULTI :
				base_crit_multiplier = 1.5
				stat.value = base_crit_multiplier
			Global.ITEM_STAT_BASE.TARGET_RANGE :
				base_targeting_range = 450
				stat.value = base_targeting_range
			Global.ITEM_STAT_BASE.PROJECTILE_RANGE :
				base_projectile_range = 450
				stat.value = base_projectile_range
			Global.ITEM_STAT_BASE.PROJECTILE_SPEED :
				base_projectile_speed = 900
				stat.value = base_projectile_speed
			Global.ITEM_STAT_BASE.NUM_PROJECTILES :
				base_num_projectiles = 7
				stat.value = base_num_projectiles
	
	call_deferred("update_all_stats")

func shoot_projectile():
	#Do whatever is defined in super class (base_projectile_weapon)
	super()
	
	#Get scene of projectile to shoot and add as child		
	for i in num_projectiles:
		var new_projectile: BaseProjectile = PROJECTILE_SCENE.instantiate()
		var rotation_offset: float = 0.0
		
		#Match position and rotation to weapon (weapon will be looking at target)
		new_projectile.global_position = projectile_spawner.global_position
		if num_projectiles > 1:
			var spread_range : float = 0.6
			
			#This will randomly distribute the shots within the spread
			var min_shot_rotation = -1 * (spread_range/2)
			var max_shot_rotation = spread_range/2
			rotation_offset = Global.rng.randf_range(min_shot_rotation,max_shot_rotation)
			
			#below will instead spread evenly across range
			#rotation_offset = ((1.0/(num_projectiles-1.0)) * i) * spread_range - (spread_range/2)
			
		new_projectile.global_rotation = projectile_spawner.global_rotation + rotation_offset
		#Give the projectiles semi-random speed for more shotgunny feel
		new_projectile.projectile_speed = projectile_speed * Global.rng.randf_range(0.75, 1.5)
		new_projectile.max_travel_distance = projectile_range
		
		#Damage and crit
		new_projectile.damage_to_deal = roll_precrit_damage_to_deal()
		new_projectile.is_crit = deals_crit()
		if new_projectile.is_crit:
			new_projectile.damage_to_deal *= crit_multiplier
		projectile_spawner.add_child(new_projectile)
