class_name BaseEnemy
extends CharacterBody2D

enum ANIMATION{MOVE,IDLE,DEATH,HIT}
enum STAT_TYPE{MAX_HEALTH,SPEED,CRIT_MULTI,CRIT_CHANCE,DAMAGE,XP_VALUE,DROP_CHANCE}
const DAMAGE_NUMBER_SCENE = preload(Global.DAMAGE_NUMBER_PATH)

#Exports
@export var base_max_health : float = 100.0
@export var base_speed : float = 3000.0
@export var base_crit_multiplier : float = 1.5
@export var base_crit_chance : float = .10
@export var base_damage : float = 10.0
@export var base_xp_value : int = 10
@export var base_drop_chance : float = 0.1
@export var label : String:
	set(value):
		label = value
		%Label.text = value
@export var is_elite : bool = false
@export var is_boss : bool = false
@export var is_cutscene : bool = false

#State machine and states
@export var state_machine : LimboHSM
@onready var idle_state = $LimboHSM/idle
@onready var move_to_player_state = $"LimboHSM/move to player"
@onready var spawn_state = $LimboHSM/spawn
@onready var hit_state = $LimboHSM/hit
@onready var death_state = $LimboHSM/death

#Components
@onready var animation_player: AnimationPlayer = %AnimationPlayer
@onready var hurtbox: CollisionShape2D = %Hurtbox
@onready var hurtbox_area_2d: Area2D = %Hurtbox_Area2D
@onready var hitbox: CollisionShape2D = %Hitbox
@onready var hitbox_area_2d: Area2D = %Hitbox_Area2D
@onready var collisionbox: CollisionShape2D = %Collisionbox
@onready var health_bar: ProgressBar = %HealthBar
@onready var main_sprite: Sprite2D = %MainSprite
@onready var damage_tick_timer: Timer = %DamageTickTimer
@onready var spawn_aura_sprite: Sprite2D = %SpawnAuraSprite
@onready var shadow_sprite: Sprite2D = %ShadowSprite

#Flags
@onready var is_touching_player: bool = false
@onready var death_acknowledged: bool = false

var max_health : float = base_max_health
var health : float = base_max_health
var speed : float = base_speed
var crit_multiplier : float = base_crit_multiplier
var crit_chance : float = base_crit_chance
var damage : float = base_damage
var xp_value : int = base_xp_value
var drop_chance : float = base_drop_chance

var orig_modulate

func _init() -> void:
	pass


func _ready() -> void:
	init_values()
	scale_spawn_aura_to_shadow_sprite()
	if !is_cutscene:
		_handle_connecting_signals()
		_initialize_state_machine()


func _physics_process(_delta: float) -> void:
	if !is_cutscene:
		check_touching_player()


func _initialize_state_machine():
	#Define state transititions
	state_machine.add_transition(state_machine.ANYSTATE, hit_state, "to_hit")
	state_machine.add_transition(state_machine.ANYSTATE, death_state, "to_death")
	
	#initialize and activate state machine
	state_machine.initial_state = spawn_state
	state_machine.initialize(self)
	state_machine.set_active(true)


func init_values():
	#Handle enemy label
	if !label.is_empty():
		%Label.text = label
	if is_boss:
		%Label.visible = true
	else:
		%Label.visible = false
	
	#update stats from base stats to modified values
	reset_all_stats()
	
	#Handle health bar
	health = max_health
	health_bar.max_value = max_health
	health_bar.min_value = 0
	health_bar.value = health


func reset_all_stats():
	for stat_type in STAT_TYPE:
		reset_stat(STAT_TYPE[stat_type])


func reset_stat(stat_type: STAT_TYPE):
	#TODO: change logic here to update stats based on external changes
	#e.g. passive tree changes, wave updates, etc
	match stat_type:
		STAT_TYPE.MAX_HEALTH:
			max_health = base_max_health
		STAT_TYPE.SPEED:
			speed = base_speed
		STAT_TYPE.CRIT_CHANCE:
			crit_chance = base_crit_chance
		STAT_TYPE.CRIT_MULTI:
			crit_multiplier = base_crit_multiplier
		STAT_TYPE.DAMAGE:
			damage = base_damage
		STAT_TYPE.XP_VALUE:
			xp_value = base_xp_value
		STAT_TYPE.DROP_CHANCE:
			drop_chance = base_drop_chance


func pause_movement(seconds: float):
	speed = 0
	var temp_timer : Timer = Timer.new()
	add_child(temp_timer)
	temp_timer.wait_time = seconds
	temp_timer.start()
	await temp_timer.timeout
	reset_stat(STAT_TYPE.SPEED)
	temp_timer.queue_free()


func on_my_hitbox_entered(other_area: Area2D):
	if other_area == Global.player.hurtbox_area_2d:
		is_touching_player = true
		speed = 1


func on_my_hitbox_exited(other_area: Area2D):
	if other_area == Global.player.hurtbox_area_2d:
		is_touching_player = false
		reset_stat(STAT_TYPE.SPEED)


func on_my_hurtbox_entered(_other_area: Area2D):
	pass #TODO: take damage from other area's source if appropriate (e.g. poison cloud, aoe attack)?


func on_my_hurtbox_exited(_other_area: Area2D):
	pass #not needed?


func stop_damage_tick_timer():
	damage_tick_timer.stop()


func check_touching_player():
	if damage_tick_timer.is_stopped() and is_touching_player:
		var damage_to_deal: float = damage
		var is_crit: bool = deals_crit()
		#determine if hit is a critical and multiply
		if(is_crit):
			damage_to_deal = damage * crit_multiplier
		#start the damage tick timer so we don't deal damage every frame, and deal the damage
		damage_tick_timer.start()
		Global.player.take_damage(damage_to_deal,is_crit)
	else:
		#if we just damaged the player, don't damage again until timer resets
		return


func deals_crit() -> bool:
	var crit_roll : float = Global.rng.randf()
	#crit chance is a float, randf() returns random float value between 0.0 and 1.0
	#If crit chance is 1.0 or greater, equivalent to 100% chance to crit (always crits)
	if crit_roll > crit_chance:
		#did not crit, random value exceeds crit chance
		return false
	else:
		return true


func take_damage(damage_taken: float, is_crit: bool = false):
	if health > 0:
		health -= damage_taken
		health_bar.value = health
		
		if true:
			#show damage numbers TODO: change above 'if' to check player preferences
			var new_number : DamageNumber = DAMAGE_NUMBER_SCENE.instantiate()
			call_deferred("setup_damage_numbers",new_number,damage_taken,is_crit)
			add_child(new_number)
		
		
		if health <= 0 :
			#Died
			state_machine.dispatch("to_death")
		else:
			state_machine.dispatch("to_hit")


func setup_damage_numbers(new_number : DamageNumber, damage_taken : float, is_crit : bool):
	new_number.is_crit = is_crit
	new_number.damage_amount = damage_taken
	new_number.base_color = Color.WHITE
	new_number.crit_color = Color.YELLOW


func play_animation_from_enum(animation : ANIMATION):
	match animation:
		ANIMATION.MOVE:
			play_animation("move")
		ANIMATION.DEATH:
			play_animation("death")
		ANIMATION.IDLE:
			play_animation("idle")
		ANIMATION.HIT:
			play_animation("hit")


func play_tween_death():
	var tween = get_tree().create_tween()
	tween.tween_property(main_sprite, "modulate", Color.RED, .3)
	tween.tween_property(main_sprite, "scale", Vector2(), .3)
	await tween.finished


func play_tween_hit():
	var tween = get_tree().create_tween()
	main_sprite.modulate = Color.RED
	tween.tween_property(main_sprite, "modulate", orig_modulate, .2)


func play_animation(strAnimation : String):
	if animation_player.has_animation(strAnimation):
		if strAnimation == "death":
			animation_player.play(strAnimation)
			await animation_player.animation_finished
			return
		elif strAnimation == "move" or strAnimation == "idle":
			animation_player.queue(strAnimation)
			return
		else:
			animation_player.play(strAnimation)
			return
	#if the animation is not available in the player, try to match it with a tween
	match strAnimation:
		"death" : 
			await play_tween_death()
			return
		"hit" : 
			play_tween_hit()
			return
	
	if animation_player.has_animation("idle"):
		#if animation not found, try defaulting to idle
		#print("BaseEnemy (" + %Label.text + "): Tried to play animation '" + strAnimation + "' but it could not be found. Calling idle instead.")
		animation_player.queue("idle")
	else:
		#Can't find idle either, do nothing and print
		print("BaseEnemy (" + %Label.text + "): Tried to play animation '" + strAnimation + "' but it could not be found. Idle animation also not found.")


func scale_spawn_aura_to_shadow_sprite():
	var shadow_sprite_size: Vector2 = get_shadow_sprite_size()
	var spawn_aura_orig_width = spawn_aura_sprite.texture.get_width()
	var scale_ratio : float = (shadow_sprite_size.x * 15)/spawn_aura_orig_width #spawn aura sprite size is bigger than shadow
	spawn_aura_sprite.scale.x = scale_ratio
	spawn_aura_sprite.position.y = shadow_sprite.position.y - 15


func get_shadow_sprite_size() -> Vector2:
	return Vector2(
		shadow_sprite.texture.get_width(),
		shadow_sprite.texture.get_height()
	) * shadow_sprite.scale


func _handle_connecting_signals():
	hitbox_area_2d.area_entered.connect(on_my_hitbox_entered)
	hurtbox_area_2d.area_entered.connect(on_my_hurtbox_entered)
	hitbox_area_2d.area_exited.connect(on_my_hitbox_exited)
	hurtbox_area_2d.area_exited.connect(on_my_hurtbox_exited)
	damage_tick_timer.timeout.connect(stop_damage_tick_timer)
