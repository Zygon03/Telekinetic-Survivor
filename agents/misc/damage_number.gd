class_name DamageNumber
extends Node2D

@export var damage_amount : float = 10.0:
	set(value):
		damage_amount = value
		label.text = str(int(round(value)))
@export var is_crit : bool = false
@export var base_color : Color
@export var crit_color : Color
@export var base_font_size : int = 26
@export var crit_font_size : int = 38
@export var duration : float = 0.5:
	set(value):
		duration = value
		timer.wait_time = duration

@onready var timer: Timer = %Timer
@onready var label: Label = %Label
@onready var velocity: Vector2

const GRAVITY: int = 600

func _ready() -> void:
	timer.timeout.connect(_on_timer_timeout)
	
	#give the number a pseudo-random trajectory upwards
	velocity.y = randf_range(-150,-220)
	velocity.x = randf_range(-50,50)
	
	call_deferred("init_details")
	
	timer.start(duration)

func init_details():
	#setup the label text and color
	label.text = str(int(round(damage_amount)))
	if is_crit:
		label.set("theme_override_colors/font_color",crit_color)
		label.set("theme_override_font_sizes/font_size",crit_font_size)
	else:
		label.set("theme_override_colors/font_color",base_color)
		label.set("theme_override_font_sizes/font_size",base_font_size)

func _physics_process(delta: float) -> void:
	velocity.y += GRAVITY * delta
	position += velocity * delta

func _on_timer_timeout():
	queue_free()
