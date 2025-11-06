class_name CharacterInventoryEquipment
extends Control

@onready var character_hex: Polygon2D = %CharacterHex
@onready var weapon_hex_1: Polygon2D = %WeaponHex1
@onready var weapon_hex_2: Polygon2D = %WeaponHex2
@onready var weapon_hex_3: Polygon2D = %WeaponHex3
@onready var weapon_hex_4: Polygon2D = %WeaponHex4
@onready var weapon_hex_5: Polygon2D = %WeaponHex5
@onready var weapon_hex_6: Polygon2D = %WeaponHex6

@onready var character_area_2d: Area2D = %CharacterArea2D
@onready var weapon_area_2d_1: Area2D = %WeaponArea2D1
@onready var weapon_area_2d_2: Area2D = %WeaponArea2D2
@onready var weapon_area_2d_3: Area2D = %WeaponArea2D3
@onready var weapon_area_2d_4: Area2D = %WeaponArea2D4
@onready var weapon_area_2d_5: Area2D = %WeaponArea2D5
@onready var weapon_area_2d_6: Area2D = %WeaponArea2D6

@onready var character_collision: CollisionPolygon2D = %CharacterCollision
@onready var weapon_collision_1: CollisionPolygon2D = %WeaponCollision1
@onready var weapon_collision_2: CollisionPolygon2D = %WeaponCollision2
@onready var weapon_collision_3: CollisionPolygon2D = %WeaponCollision3
@onready var weapon_collision_4: CollisionPolygon2D = %WeaponCollision4
@onready var weapon_collision_5: CollisionPolygon2D = %WeaponCollision5
@onready var weapon_collision_6: CollisionPolygon2D = %WeaponCollision6

signal character_hovered
signal weapon1_hovered
signal weapon2_hovered
signal weapon3_hovered
signal weapon4_hovered
signal weapon5_hovered
signal weapon6_hovered
signal character_clicked
signal weapon1_clicked
signal weapon2_clicked
signal weapon3_clicked
signal weapon4_clicked
signal weapon5_clicked
signal weapon6_clicked

func _ready() -> void:
	link_collision_shapes()
	handle_connecting_signals()


func link_collision_shapes():
	character_collision.polygon = character_hex.polygon
	character_collision.position = character_hex.position
	character_collision.scale = character_hex.scale
	weapon_collision_1.polygon = weapon_hex_1.polygon
	weapon_collision_1.position = weapon_hex_1.position
	weapon_collision_1.scale = weapon_hex_1.scale
	weapon_collision_2.polygon = weapon_hex_2.polygon
	weapon_collision_2.position = weapon_hex_2.position
	weapon_collision_2.scale = weapon_hex_2.scale
	weapon_collision_3.polygon = weapon_hex_3.polygon
	weapon_collision_3.position = weapon_hex_3.position
	weapon_collision_3.scale = weapon_hex_3.scale
	weapon_collision_4.polygon = weapon_hex_4.polygon
	weapon_collision_4.position = weapon_hex_4.position
	weapon_collision_4.scale = weapon_hex_4.scale
	weapon_collision_5.polygon = weapon_hex_5.polygon
	weapon_collision_5.position = weapon_hex_5.position
	weapon_collision_5.scale = weapon_hex_5.scale
	weapon_collision_6.polygon = weapon_hex_6.polygon
	weapon_collision_6.position = weapon_hex_6.position
	weapon_collision_6.scale = weapon_hex_6.scale


func on_character_menu_visibility_changed():
	pass


func emit_character_hovered():
	character_hovered.emit()


func emit_weapon1_hovered():
	weapon1_hovered.emit()


func emit_weapon2_hovered():
	weapon2_hovered.emit()


func emit_weapon3_hovered():
	weapon3_hovered.emit()


func emit_weapon4_hovered():
	weapon4_hovered.emit()


func emit_weapon5_hovered():
	weapon5_hovered.emit()


func emit_weapon6_hovered():
	weapon6_hovered.emit()


func handle_character_input_event(_viewport: Node, _event: InputEvent, _shape_idx: int):
	if Input.is_action_just_released("mouseLeft") or Input.is_action_just_released("ui_select"):
		character_clicked.emit()

func handle_weapon1_input_event(_viewport: Node, _event: InputEvent, _shape_idx: int):
	if Input.is_action_just_released("mouseLeft") or Input.is_action_just_released("ui_select"):
		weapon1_clicked.emit()


func handle_weapon2_input_event(_viewport: Node, _event: InputEvent, _shape_idx: int):
	if Input.is_action_just_released("mouseLeft") or Input.is_action_just_released("ui_select"):
		weapon2_clicked.emit()


func handle_weapon3_input_event(_viewport: Node, _event: InputEvent, _shape_idx: int):
	if Input.is_action_just_released("mouseLeft") or Input.is_action_just_released("ui_select"):
		weapon3_clicked.emit()


func handle_weapon4_input_event(_viewport: Node, _event: InputEvent, _shape_idx: int):
	if Input.is_action_just_released("mouseLeft") or Input.is_action_just_released("ui_select"):
		weapon4_clicked.emit()


func handle_weapon5_input_event(_viewport: Node, _event: InputEvent, _shape_idx: int):
	if Input.is_action_just_released("mouseLeft") or Input.is_action_just_released("ui_select"):
		weapon5_clicked.emit()


func handle_weapon6_input_event(_viewport: Node, _event: InputEvent, _shape_idx: int):
	if Input.is_action_just_released("mouseLeft") or Input.is_action_just_released("ui_select"):
		weapon6_clicked.emit()



func handle_connecting_signals():
	character_area_2d.mouse_entered.connect(emit_character_hovered)
	weapon_area_2d_1.mouse_entered.connect(emit_weapon1_hovered)
	weapon_area_2d_2.mouse_entered.connect(emit_weapon2_hovered)
	weapon_area_2d_3.mouse_entered.connect(emit_weapon3_hovered)
	weapon_area_2d_4.mouse_entered.connect(emit_weapon4_hovered)
	weapon_area_2d_5.mouse_entered.connect(emit_weapon5_hovered)
	weapon_area_2d_6.mouse_entered.connect(emit_weapon6_hovered)
	character_area_2d.input_event.connect(handle_character_input_event)
	character_area_2d.input_event.connect(handle_weapon1_input_event)
	character_area_2d.input_event.connect(handle_weapon2_input_event)
	character_area_2d.input_event.connect(handle_weapon3_input_event)
	character_area_2d.input_event.connect(handle_weapon4_input_event)
	character_area_2d.input_event.connect(handle_weapon5_input_event)
	character_area_2d.input_event.connect(handle_weapon6_input_event)
	SignalBus.character_menu_visibility_changed.connect(on_character_menu_visibility_changed)
