extends LimboState

@export var animation_player : AnimationPlayer
@export var animation : StringName

#Called when the entity first enters this state
func _enter() -> void:
	animation_player.queue(animation)

#Called when the node enters the scene tree for the first time
func _ready() -> void:
	add_event_handler("to_idle", handle_to_idle)
	add_event_handler("to_dash", handle_to_dash)

func _update(delta: float) -> void:
	var face_left = bool(agent.movement_input.x < 0)
	var face_right = bool(agent.movement_input.x > 0)
	
	if face_left: 
		%MainSprite.flip_h = true
		%ShadowSprite.flip_h = true
	elif face_right: 
		%MainSprite.flip_h = false
		%ShadowSprite.flip_h = false
	
	agent.velocity = agent.movement_input * agent.speed * delta

func handle_to_idle(_cargo=null) -> bool:
	animation_player.play("move_to_idle")
	get_root().change_active_state(agent.idle_state)
	return true

func handle_to_dash(_cargo=null) -> bool:
	get_root().change_active_state(agent.dash_state)
	return true
