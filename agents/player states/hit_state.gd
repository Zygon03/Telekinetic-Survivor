extends LimboState

@export var animation_player : AnimationPlayer
@export var animation : StringName

#Called when the entity first enters this state
func _enter() -> void:
	animation_player.play(animation)

#Called like _process but only when in this state
func _update(_delta: float) -> void:
	pass

#Called when the node enters the scene tree for the first time
func _ready() -> void:
	add_event_handler("to_move", handle_to_move)
	add_event_handler("to_idle", handle_to_idle)
	add_event_handler("to_dash", handle_to_dash)

func handle_to_move(_cargo=null) -> bool:
	get_root().change_active_state(agent.move_state)
	return true

func handle_to_idle(_cargo=null) -> bool:
	get_root().change_active_state(agent.idle_state)
	return true

func handle_to_dash(_cargo=null) -> bool:
	get_root().change_active_state(agent.dash_state)
	return true
