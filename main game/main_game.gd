class_name MainGame
extends Node2D

@onready var character_menu: CharacterMenu = %CharacterMenu
@onready var hud_canvas: HUDCanvas = %HUD_Canvas
@onready var options_menu: OptionsMenu = %OptionsMenu
@onready var player_character: PlayerCharacter = %PlayerCharacter
@onready var round_timer: Timer = %RoundTimer
@onready var enemy_spawn_timer: Timer = %EnemySpawnTimer
@onready var death_screen: DeathScreen = %DeathScreen
@onready var current_wave: int = 1:
	set(value):
		current_wave = value
		Global.current_wave = value
@onready var enemies_defeated : int = 0

const SECONDS_PER_WAVE: int = 60


func _ready() -> void:
	handle_connecting_signals()
	player_character.set_process(true)
	Global.get_player() # init global reference to player
	round_timer.wait_time = SECONDS_PER_WAVE
	round_timer.start()


func _process(_delta: float) -> void:
	handle_menu_actions()
	handle_enemy_spawning()


func handle_enemy_spawning():
	if enemy_spawn_timer.is_stopped():
		#spawn some enemies when timer is over, and restart timer
		spawn_enemy_mob()
		enemy_spawn_timer.start()


func spawn_enemy_mob():
	#pseudo randomly spawn enemies near the player
	var base_spawn_location : Vector2 = random_location_near_player()
	print("Spawning enemies at: " + str(base_spawn_location))
	var enemies_to_spawn: Array[BaseEnemy] = generate_mob_array()
	
	#spawn the enemies in a spiral around the base spawn location
	var index: int = 0
	var spawn_locations: Array[Vector2] = Global.get_points_on_spiral(90,50,enemies_to_spawn.size())
	for location_offset in spawn_locations:
		var enemy: BaseEnemy = enemies_to_spawn[index]
		enemy.global_position = base_spawn_location + location_offset
		#adjust max spawn delay based on how many enemies we are spawning, but don't let it be too excessive
		var max_spawn_delay: float = clampf(float(enemies_to_spawn.size())/4, 0, 2.5)
		Global.add_child_random_delay(max_spawn_delay, enemy, self)
		index += 1


func generate_mob_array() -> Array[BaseEnemy]:
	#adjust following based on current wave/level:
	#	amount of enemies spawned
	#	health/damage/crit chance/crit damage multi/speed
	#	has elite enemies/number of elite enemies
	var result: Array[BaseEnemy]
	
	var numEnemies: int = 1 #TODO: make this smart depending on wave
	var all_same: bool = randf() < .5 #50/50 chance all enemies in mob will be same type
	var new_enemy_scene_path = Global.get_random_enemy_scene_path()
	
	for i in numEnemies:
		if !all_same:
			new_enemy_scene_path = Global.get_random_enemy_scene_path()
		var new_enemy = load(new_enemy_scene_path).instantiate()
		result.append(new_enemy)
	
	return result


func drop_random_item(global_pos : Vector2):
	var new_item: DroppedItem = load(Global.DROPPED_ITEM_PATH).instantiate()
	new_item.inital_position = global_pos
	new_item.item = generate_random_item()
	add_child(new_item)


func generate_random_item() -> BaseWeapon:
	#TODO: abstract this method, make it drop items pseudo-randomly depending on wave and passives
	#also consider having item types be unlocked between runs by spending a currency
	var item: BaseWeapon = load(Global.WEAPON_PATHS_ARRAY[Global.WEAPON.SHOTGUN]).instantiate()
	return item


func random_location_near_player(min_x: int = 300, max_x: int = 900, min_y: int = 250, max_y: int = 700) -> Vector2:
	#choose a pseudo random coordinate pair near (but not too near) the player
	#The possible coordinates are defined by two boxes, where points cannot be chosen inside the inner box
	#nor can they be chosen outside of the outer box.  These box dimensions are defined by optional arguments
	#The player will always be treated as the center of both boxes. The arguments are min/max distance from the player
	
	#get X values for potential spawn area
	var left_inner_spawn_border : int = int(player_character.global_position.x) - min_x
	var left_outer_spawn_border : int = int(player_character.global_position.x) - max_x
	var right_inner_spawn_border : int = int(player_character.global_position.x) + min_x
	var right_outer_spawn_border : int = int(player_character.global_position.x) + max_x
	
	#get Y values for potential spawn area
	var top_inner_spawn_border : int = int(player_character.global_position.y) - min_y
	var top_outer_spawn_border : int = int(player_character.global_position.y) - max_y
	var bottom_inner_spawn_border : int = int(player_character.global_position.y) + min_y
	var bottom_outer_spawn_border : int = int(player_character.global_position.y) + max_y
	
	#First, pick X or Y as primary coordinate (50/50 chance)
	var is_x_primary : bool = Global.rng.randf() < 0.5
	var x_spawn_center : int
	var y_spawn_center : int
	
	if is_x_primary:
		x_spawn_center = Global.rng.randi_range(left_outer_spawn_border,right_outer_spawn_border)
		if x_spawn_center < right_inner_spawn_border and x_spawn_center > left_inner_spawn_border:
			#x value picked could land in inner box, pick a y value outside of it
			#50/50 chance whether we choose to spawn in the top zone vs bottom zone
			var choose_top : bool = Global.rng.randf() < 0.5
			if choose_top:
				y_spawn_center = Global.rng.randi_range(top_outer_spawn_border,top_inner_spawn_border)
			else:
				y_spawn_center = Global.rng.randi_range(bottom_inner_spawn_border,bottom_outer_spawn_border)
		else:
			#can pick any Y value within outer borders
			y_spawn_center = Global.rng.randi_range(top_outer_spawn_border,bottom_outer_spawn_border)
	else:
		#duplicate of above logic, but we pick Y coordinate first then select X coordinate accordingly instead
		y_spawn_center = Global.rng.randi_range(bottom_outer_spawn_border,top_outer_spawn_border)
		#remember that Y values get smaller/more negative in up direction, and larger/more positive in down direction
		if y_spawn_center < bottom_inner_spawn_border and y_spawn_center > top_inner_spawn_border:
			var choose_right : bool = Global.rng.randf() < 0.5
			if choose_right:
				x_spawn_center = Global.rng.randi_range(right_inner_spawn_border,right_outer_spawn_border)
			else:
				x_spawn_center = Global.rng.randi_range(left_outer_spawn_border,left_inner_spawn_border)
		else:
			x_spawn_center = Global.rng.randi_range(left_outer_spawn_border,right_outer_spawn_border)
	
	return Vector2(x_spawn_center,y_spawn_center)


func handle_menu_actions():
	if Input.is_action_just_released("inventory_menu"):
		open_inventory_menu()
	if Input.is_action_just_released("options_menu"):
		open_options_menu()


func open_inventory_menu():
	get_tree().paused = true
	character_menu.visible = true
	character_menu.set_process(true)
	character_menu.tab_container.current_tab = 0


func open_options_menu():
	get_tree().paused = true
	options_menu.visible = true
	options_menu.set_process(true)


func open_passive_tree_menu():
	open_inventory_menu()
	character_menu.tab_container.current_tab = 1


func on_exit_options_menu():
	options_menu.set_process(false)
	options_menu.visible = false
	get_tree().paused = false


func on_exit_character_menu():
	character_menu.set_process(false)
	character_menu.visible = false
	get_tree().paused = false


func on_player_death():
	death_screen.play_game_over_animation()


func on_reconsider_pressed():
	#TODO: change this to handle allocating prestige points and starting new run
	get_tree().change_scene_to_file(Global.MAIN_MENU_PATH)


func _exit_tree() -> void:
	get_tree().paused = false


func on_enemy_spawn_timer_timeout():
	enemy_spawn_timer.stop()


func on_enemy_death(enemy : BaseEnemy):
	if !enemy.death_acknowledged:
		#For some reason this method is triggering twice despite signal only emitting once
		#so, flag enemy once it is accounted for and do not count same enemy twice
		enemy.death_acknowledged = true
		enemies_defeated += 1
		if Global.rng.randf() <= enemy.drop_chance:
			drop_random_item(enemy.global_position)


func on_hud_level_up_pressed():
	open_passive_tree_menu()


func on_round_timer_timeout():
	current_wave += 1


func on_player_touched_item():
	open_inventory_menu()


func handle_connecting_signals():
	options_menu.options_menu_back_to_game_pressed.connect(on_exit_options_menu)
	character_menu.character_menu_back_to_game_pressed.connect(on_exit_character_menu)
	player_character.health_depleted.connect(on_player_death)
	death_screen.reconsider_button_pressed.connect(on_reconsider_pressed)
	enemy_spawn_timer.timeout.connect(on_enemy_spawn_timer_timeout)
	SignalBus.enemy_death.connect(on_enemy_death)
	hud_canvas.level_up_button_pressed.connect(on_hud_level_up_pressed)
	round_timer.timeout.connect(on_round_timer_timeout)
	player_character.touched_item.connect(on_player_touched_item)
