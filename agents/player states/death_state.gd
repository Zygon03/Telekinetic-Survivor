extends LimboState

@export var animation_player : AnimationPlayer
@export var animation : StringName


#Called when the entity first enters this state
func _enter() -> void:
	agent.speed = 0.0
	agent.velocity = Vector2(0,0)
	agent.dash_speed = 0.0
	agent.hurtbox.disabled = true
	animation_player.clear_queue()
	animation_player.play(animation)
	await animation_player.animation_finished
	agent.health_depleted.emit()
	get_tree().paused = true

#Called like _process but only when in this state
func _update(_delta: float) -> void:
	pass

#Called when the node enters the scene tree for the first time
func _ready() -> void:
	pass
