class_name DeathScreen
extends CanvasLayer

@onready var animation_player: AnimationPlayer = %AnimationPlayer
@onready var reconsider_button: Button = %ReconsiderButton

signal reconsider_button_pressed

func _ready() -> void:
	reconsider_button.pressed.connect(_on_reconsider_pressed)

func _on_reconsider_pressed():
	reconsider_button_pressed.emit()

func play_game_over_animation():
	animation_player.play("game_over")
