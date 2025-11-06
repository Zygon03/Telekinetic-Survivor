extends LimboState

#animation exports, connect agent's animation player to this in properties and give animation to play in this state
@export var animation_player : AnimationPlayer
@export var animation : StringName

#Called when the node enters the scene tree for the first time
func _ready() -> void:
	pass #place code here
	#add_event_handler("to_idle", handle_to_idle) #sample event handler for transitions, define logic in func


#Called when the entity first enters this state
func _enter() -> void:
	agent.play_animation(animation)
	agent.pause_movement(.1)
	get_root().change_active_state(agent.move_to_player_state)


#Called like _process but only when in this state
func _update(_delta: float) -> void:
	pass #place code here


#Called as the agent is leaving this state
func _exit() -> void:
	pass #place code here
