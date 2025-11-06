extends Node

enum WEAPON_TAG{PROJECTILE,MELEE,AREA_DAMAGE}
enum ENEMY_TYPE{DARK_MONK,ANGERMELON,BIZEE,BLUE_BAT,BONEDEAD,DERPEA,DOUBTS_SHADOW,GRUMP_BIRD,HORNBALL,SLUGLY,SQUIZARD,SWHORL}
enum COLLISION_LAYER{ZERO,PLAYER,ENEMIES,PLAYER_PROJECTILES,ENEMY_PROJECTILES,TERRAIN}
enum TARGET_PRIORITY{CLOSEST,FARTHEST,LOWEST_PERCENT_HEALTH,HIGHEST_PERCENT_HEALTH,LEAST_HEALTH,MOST_HEALTH,FIRST,LAST,MOUSE,RANDOM}
enum WEAPON{SHOTGUN}
enum ITEM_STAT_BASE{MIN_DAMAGE,MAX_DAMAGE,ATTACK_SPEED,CRIT_CHANCE,CRIT_MULTI,TARGET_RANGE,PROJECTILE_RANGE,PROJECTILE_SPEED,NUM_PROJECTILES}

const DROPPED_ITEM_PATH = "res://agents/gear/ui/dropped_item.tscn"
const MAIN_GAME_PATH = "res://main game/main_game.tscn"
const MAIN_MENU_PATH = "res://menus/main menu/main_menu.tscn"
const INTRO_CUTSCENE_PATH = "res://main game/cutscenes/intro_cutscene.tscn"
const PLAYER_NODE_MAIN_GAME = "/root/MainGame/PlayerCharacter"
const NODE_MAIN_GAME = "/root/MainGame"
const DAMAGE_NUMBER_PATH = "res://agents/misc/damage_number.tscn"

const WEAPON_PATHS_ARRAY : Array[String] = [
	#keep this in the same order as what is in the WEAPON enum
	"res://agents/gear/shotgun.tscn"
]

const ENEMY_PATHS_ARRAY : Array[String] = [
	#keep this in the same order as what is in ENEMY_TYPE enum
	"res://agents/enemies/dark_monk.tscn",
	"res://agents/enemies/angermelon.tscn",
	"res://agents/enemies/bizee.tscn",
	"res://agents/enemies/blue_bat.tscn",
	"res://agents/enemies/bonedead.tscn",
	"res://agents/enemies/derpea.tscn",
	"res://agents/enemies/doubts_shadow.tscn",
	"res://agents/enemies/grump_bird.tscn",
	"res://agents/enemies/hornball.tscn",
	"res://agents/enemies/slugly.tscn",
	"res://agents/enemies/squizard.tscn",
	"res://agents/enemies/swhorl.tscn"
]

var rng : RandomNumberGenerator = RandomNumberGenerator.new() #Can set seed property on this to get reproducible outcomes
var game_speed = 1.0
var player : PlayerCharacter
var current_wave : int = 1

func get_enemy_scene_path(enemy: ENEMY_TYPE) -> String:
	return ENEMY_PATHS_ARRAY[enemy]


func get_random_enemy_scene_path() -> String:
	return ENEMY_PATHS_ARRAY[randi_range(0,ENEMY_PATHS_ARRAY.size()-1)]


func get_player() -> PlayerCharacter:
	player = get_node(PLAYER_NODE_MAIN_GAME)
	return player


func get_main_game() -> MainGame:
	return get_node(NODE_MAIN_GAME)


func enum_to_array(_enum: Dictionary) -> Array:
	return _enum.values().map(func(key): return key)


func is_whole_number(value: float) -> bool:
	return round(value) == value


func round_to_dec(num, digit: int):
	#rounds num to nearest digit value given.  Value of 0 for digit rounds to nearest whole number
	#Value 2 for digit rounds to second decimal place (2.4517 -> 2.45)
	#Value -2 for digit rounds to 100s (2234.342 -> 2200)
	return round(num * pow(10.0, digit)) / pow(10.0, digit)


func layers_to_bit_value(layers: Array[int]) -> int:
	#returns the bitwise value of the list of given layers combined together
	#This is the equivalent of the value in Node.collisionmask or Node.collision_layer
	#useful for setting these properties to proper value without have to worry about bitwise functions
	var bit_value : int = 0
	for cur_layer in layers:
		bit_value = bit_value | cur_layer
	return bit_value


func toggle_layers(input_bitmask: int, layers_to_toggle: Array[int]) -> int:
	# ALSO SEE BUILT IN FUNCTIONS set_collision_layer_value and set_collision_mask_value
	#input_bitmask often will be the currdent Node.collisionmask or Node.collision_layer
	#toggles the layers
	var toggle_bitmask : int = layers_to_bit_value(layers_to_toggle)
	#apply exclusive OR (XOR) on the two masks to get final value with specied layers toggled
	return input_bitmask ^ toggle_bitmask


func polar_to_cartesian(r:float, phi:float) -> Vector2:
	return Vector2(r * cos(phi), r * sin(phi))


func get_points_on_spiral(arc:float, separation:float,numpoints:int) -> Array[Vector2]:
	var result: Array[Vector2] = [Vector2(0,0)]
	if numpoints > 1:
		var r: float = arc
		var b: float = separation / (2 * PI)
		var phi: float = r/b
		
		var remaining: int = numpoints - 1 #we already have first point at 0,0
		while remaining > 0:
			result.append(polar_to_cartesian(r, phi))
			phi += arc/r
			r = b * phi
			remaining -= 1
	return result


func add_child_random_delay(max_wait:float, child:Node, parent:Node):
	#add the given child node as child to given parent after some random wait time between 0 and given max_wait
	var timer: Timer = Timer.new()
	parent.add_child(timer)
	timer.wait_time = randf_range(0,max_wait)
	timer.start()
	await timer.timeout
	parent.add_child(child)
	timer.queue_free()
