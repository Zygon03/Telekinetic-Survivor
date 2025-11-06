extends LimboState

@export var animation_player : AnimationPlayer
@export var animation : StringName

#Called when the entity first enters this state
func _enter() -> void:
	animation_player.queue(animation)

#Called like _process but only when in this state
func _update(delta: float) -> void:
	agent.velocity = agent.movement_input * agent.speed * delta

#Called when the node enters the scene tree for the first time
func _ready() -> void:
	add_event_handler("to_move", handle_to_move)

func handle_to_move(_cargo=null) -> bool:
	animation_player.play("idle_to_move")
	get_root().change_active_state(agent.move_state)
	return true
