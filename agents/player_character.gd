class_name PlayerCharacter
extends CharacterBody2D

#State machine and states
@export var state_machine : LimboHSM
@onready var idle_state = $LimboHSM/idle
@onready var move_state = $LimboHSM/move
@onready var dash_state = $LimboHSM/dash
@onready var hit_state = $LimboHSM/hit
@onready var death_state = $LimboHSM/death

enum STAT_TYPE{SPEED,DASH_SPEED,MAX_HEALTH,DASH_DURATION_MULTI,EXP_MULTI}

#Base Stats
const BASE_SPEED : float = 6000.0
const BASE_DASH_SPEED : float = 90000.0
const BASE_MAX_HEALTH : float = 100.0
const BASE_DASH_DURATION_MULTIPLIER : float = 1.0
const BASE_DASH_DURATION : float = 0.1 #DO NOT CHANGE THIS UNLESS CHANGING ANIMATION PLAYER 'dash' ANIMATION TO MATCH
const BASE_EXP_MULTIPLIER : float = 1.0
const MAX_LEVEL : int = 100

#Adjustable stats
var speed : float = BASE_SPEED
var max_health : float = BASE_MAX_HEALTH
var health : float = max_health
var dash_speed : float = BASE_DASH_SPEED
var dash_duration_multiplier : float = BASE_DASH_DURATION_MULTIPLIER
var dash_duration : float = BASE_DASH_DURATION * dash_duration_multiplier
var exp_multiplier : float = BASE_EXP_MULTIPLIER
var current_xp : int = 0
var current_level_start_xp : int = 0
var next_level_xp : int = 75
var level : int = 1
var passive_points : int = 0

#Component references
@onready var hurtbox: CollisionShape2D = %Hurtbox
@onready var hurtbox_area_2d: Area2D = %Hurtbox_Area2D
@onready var animation_player: AnimationPlayer = %AnimationPlayer
@onready var health_bar: ProgressBar = %HealthBar
@onready var movement_input : Vector2 = Vector2.ZERO
@onready var collisionbox: CollisionShape2D = %Collisionbox
@onready var main_sprite: Sprite2D = %MainSprite
@onready var monk_ki_bolt_weapon: MonkKiBoltWeapon = %MonkKiBoltWeapon
@onready var touching_items: Array[DroppedItem]
@onready var equipped_items: Array[BaseWeapon]

const DAMAGE_NUMBER_SCENE = preload(Global.DAMAGE_NUMBER_PATH)

#signals
signal touched_item
signal touching_less_items
signal health_depleted


func _ready() -> void:
	Global.player = self
	_initialize_state_machine()
	_init_variables()
	handle_connecting_signals()


func _initialize_state_machine():
	#Define state transititions
	state_machine.add_transition(state_machine.ANYSTATE, hit_state, "to_hit")
	state_machine.add_transition(state_machine.ANYSTATE, death_state, "to_death")
	
	#initialize and activate state machine
	state_machine.initial_state = idle_state
	state_machine.initialize(self)
	state_machine.set_active(true)


func _init_variables():
	reset_all_stats()
	update_healthbar()
	equipped_items.resize(7)
	equipped_items.set(0, monk_ki_bolt_weapon)


func _input(_event: InputEvent) -> void:
	movement_input = Input.get_vector("move_left","move_right","move_up","move_down")


func _physics_process(_delta : float) -> void:
	handle_movement_input()
	move_and_slide()


func update_healthbar():
	#Handle health bar, call when max_health changes
	%HealthBar.max_value = max_health
	%HealthBar.min_value = 0
	%HealthBar.value = health


func emit_health_depleted():
	health_depleted.emit()


func reset_all_stats():
	for stat_type in STAT_TYPE:
		reset_stat(STAT_TYPE[stat_type])


func reset_stat(stat_type: STAT_TYPE):
	#TODO: change logic here to update stats based on external changes
	#e.g. passive tree changes, wave updates, etc
	match stat_type:
		STAT_TYPE.MAX_HEALTH:
			max_health = BASE_MAX_HEALTH
		STAT_TYPE.SPEED:
			speed = BASE_SPEED
		STAT_TYPE.DASH_SPEED:
			dash_speed = BASE_DASH_SPEED
		STAT_TYPE.DASH_DURATION_MULTI:
			dash_duration_multiplier = BASE_DASH_DURATION_MULTIPLIER
			dash_duration = BASE_DASH_DURATION * dash_duration_multiplier
		STAT_TYPE.EXP_MULTI:
			exp_multiplier = BASE_EXP_MULTIPLIER


func handle_movement_input():
	if (movement_input != Vector2.ZERO) and Input.is_action_just_pressed("dash"):
		state_machine.dispatch("to_dash")
	if movement_input != Vector2.ZERO:
		state_machine.dispatch("to_move")
	if movement_input == Vector2.ZERO:
		state_machine.dispatch("to_idle")


func play_animation(strAnimation : String):
	%AnimationPlayer.play(strAnimation)


func set_skew_for_dash_animation():
	var skew_degree : float = 20.0
	if %MainSprite.flip_h:
		skew_degree = skew_degree * -1
	main_sprite.skew = deg_to_rad(skew_degree)


func reset_skew():
	main_sprite.skew = deg_to_rad(0.0)


func set_iframes(enabled : bool):
	#disable the hitbox when we are invulnerable
	hurtbox.set_deferred("disabled", enabled)
	#if enabled:
		##Do not collide with enemies while dashing
		#call_deferred("set_collision_mask_value", Global.COLLISION_LAYER.ENEMIES,false) 
	#else:
		#call_deferred("set_collision_mask_value", Global.COLLISION_LAYER.ENEMIES,true) 


func take_damage(damage_taken : float, is_crit : bool):
	health = health - damage_taken
	health_bar.value = health
	
	if true:
		#show damage numbers TODO: change above 'if' to check player preferences
		var new_number : DamageNumber = DAMAGE_NUMBER_SCENE.instantiate()
		call_deferred("setup_damage_number",new_number,damage_taken,is_crit)
		add_child(new_number)
	
	if health > 0.0:
		state_machine.dispatch("to_hit")
	else:
		state_machine.dispatch("to_death")


func setup_damage_number(new_number : DamageNumber, damage_taken : float, is_crit : bool):
	new_number.is_crit = is_crit
	new_number.damage_amount = damage_taken
	new_number.base_color = Color.LIGHT_CORAL
	new_number.crit_color = Color.DARK_RED
	new_number.base_font_size = 40
	new_number.crit_font_size = 52
	#set Z index high so this number shows up in front
	new_number.set("z_index",10)


func level_up():
	level += 1
	passive_points += 1
	current_level_start_xp = next_level_xp
	next_level_xp += ceili(level ** (2.2 - (float(MAX_LEVEL - level)/float(MAX_LEVEL)))) + 100
	SignalBus.emit_player_leveled_up()


func gain_xp(xp_amount : int):
	current_xp += ceili(xp_amount * exp_multiplier)
	SignalBus.emit_player_xp_gained()
	if current_xp >= next_level_xp:
		level_up()


func on_enemy_death(enemy : BaseEnemy):
	gain_xp(enemy.xp_value)


func on_area_entered(other_area):
	if other_area is DroppedItem:
		touching_items.append(other_area)
		touched_item.emit()


func on_area_exited(other_area):
	if other_area is DroppedItem:
		touching_items.erase(other_area)
		touching_less_items.emit()


func handle_connecting_signals():
	SignalBus.enemy_death.connect(on_enemy_death)
	hurtbox_area_2d.area_entered.connect(on_area_entered)
	hurtbox_area_2d.area_exited.connect(on_area_exited)
