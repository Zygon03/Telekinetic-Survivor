class_name PlayerKeybindResource
extends Resource

const MOVE_RIGHT : String = "move_right"
const MOVE_LEFT : String = "move_left"
const MOVE_UP : String = "move_up"
const MOVE_DOWN : String = "move_down"
const DASH : String = "dash"
const OPTIONS_MENU : String = "options_menu"
const INVENTORY_MENU : String = "inventory_menu"

@export var DEFAULT_MOVE_RIGHT_KEY = InputEventKey.new()
@export var DEFAULT_MOVE_LEFT_KEY = InputEventKey.new()
@export var DEFAULT_MOVE_UP_KEY = InputEventKey.new()
@export var DEFAULT_MOVE_DOWN_KEY = InputEventKey.new()
@export var DEFAULT_DASH_KEY = InputEventKey.new()
@export var DEFAULT_OPTIONS_MENU_KEY = InputEventKey.new()
@export var DEFAULT_INVENTORY_MENU_KEY = InputEventKey.new()

var move_right_key = InputEventKey.new()
var move_left_key = InputEventKey.new()
var move_up_key = InputEventKey.new()
var move_down_key = InputEventKey.new()
var dash_key = InputEventKey.new()
var options_menu_key = InputEventKey.new()
var inventory_menu_key = InputEventKey.new()
