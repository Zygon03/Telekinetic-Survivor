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
	agent.velocity = Vector2(0,0)
	agent.hurtbox.set_deferred("disabled", true)
	agent.hitbox.set_deferred("disabled", true)
	agent.collisionbox.set_deferred("disabled", true)
	agent.main_sprite.modulate = Color.TRANSPARENT
	agent.play_animation(animation)
	await agent.animation_player.animation_finished
	agent.orig_modulate = agent.main_sprite.modulate
	get_root().change_active_state(agent.move_to_player_state)


#Called like _process but only when in this state
func _update(_delta: float) -> void:
	pass #place code here


#Called as the agent is leaving this state
func _exit() -> void:
	agent.hurtbox.set_deferred("disabled", false)
	agent.hitbox.set_deferred("disabled", false)
	agent.collisionbox.set_deferred("disabled", false)
	agent.spawn_aura_sprite.queue_free()
