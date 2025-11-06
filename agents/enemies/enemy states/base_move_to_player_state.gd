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


#Called like _process but only when in this state
func _update(delta: float) -> void:
	var direction = agent.global_position.direction_to(Global.player.global_position)
	if direction.x < 0:
		agent.main_sprite.flip_h = true
	else:
		agent.main_sprite.flip_h = false
	agent.velocity = direction * agent.speed * delta
	agent.move_and_slide()


#Called as the agent is leaving this state
func _exit() -> void:
	pass #place code here
