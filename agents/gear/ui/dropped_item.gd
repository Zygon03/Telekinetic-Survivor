class_name DroppedItem
extends Area2D

@onready var visible_on_screen_notifier_2d: VisibleOnScreenNotifier2D = %VisibleOnScreenNotifier2D
@onready var despawn_timer: Timer = %Despawn_Timer
@onready var velocity: Vector2
@onready var sprite_2d: Sprite2D = %Sprite2D
@onready var item: BaseWeapon
@onready var collision_shape_2d: CollisionShape2D = %CollisionShape2D

@export var inital_position: Vector2

var has_landed: bool = false

const GRAVITY: int = 600

func _ready() -> void:
	handle_connecting_signals()
	
	#give the number a pseudo-random trajectory upwards
	velocity.y = randf_range(-180,-250)
	velocity.x = randf_range(-90,90)
	
	call_deferred("init_details")

func init_details():
	global_position = inital_position
	#TODO: update color/sprite based on item tier


func _physics_process(delta: float) -> void:
	#only let it fly so far from where it spawned. Use a flag so we don't have to calculate distance anymore after landing
	if !has_landed:
		if global_position.distance_squared_to(inital_position) > 8000:
			has_landed = true
			collision_shape_2d.disabled = false
		else:
			velocity.y += GRAVITY * delta
			position += velocity * delta

func on_entered_screen():
	despawn_timer.stop()

func on_exited_screen():
	despawn_timer.start()

func despawn():
	queue_free()

func handle_connecting_signals():
	despawn_timer.timeout.connect(despawn)
	visible_on_screen_notifier_2d.screen_exited.connect(on_entered_screen)
	visible_on_screen_notifier_2d.screen_entered.connect(on_exited_screen)
