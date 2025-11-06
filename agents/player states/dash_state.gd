extends LimboState

@export var animation_player : AnimationPlayer
@export var animation : StringName

@onready var _dash_timer : Timer = Timer.new()

#Called when the entity first enters this state
func _enter() -> void:
	agent.set_iframes(true)
	_dash_timer.start(agent.dash_duration)
	var animation_speed : float = 1/agent.dash_duration_multiplier #animation speed is inverse of duration multi
	animation_player.play("move") #we want the sprite to be in full movement state if dashing, not stuck in transition
	animation_player.advance(0.0) #do the above move animation immediately, before calling dash animation
	animation_player.play(animation, -1,animation_speed,false)


#Called like _process but only when in this state
func _update(delta: float) -> void:
	var face_left = bool(agent.movement_input.x < 0)
	var face_right = bool(agent.movement_input.x > 0)
	
	if face_left: 
		%MainSprite.flip_h = true
		%ShadowSprite.flip_h = true
	elif face_right: 
		%MainSprite.flip_h = false
		%ShadowSprite.flip_h = false
	agent.velocity = agent.movement_input * agent.dash_speed * delta
	

#Called when the node enters the scene tree for the first time
func _ready() -> void:
	add_child(_dash_timer)
	_dash_timer.timeout.connect(dash_timer_ended)
	add_event_handler("to_move", handle_to_move)
	add_event_handler("to_idle", handle_to_idle)

func _exit() -> void:
	agent.set_iframes(false)

func dash_timer_ended():
	_dash_timer.stop()

func handle_to_move(_cargo=null) -> bool:
	if(_dash_timer.is_stopped()):
		get_root().change_active_state(agent.move_state)
	return true

func handle_to_idle(_cargo=null) -> bool:
	if(_dash_timer.is_stopped()):
		animation_player.play("move_to_idle")
		get_root().change_active_state(agent.idle_state)
	return true
