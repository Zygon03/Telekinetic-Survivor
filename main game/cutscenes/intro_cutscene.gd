extends Node2D
@onready var dark_monk: BaseEnemy = %DarkMonk
@onready var player_character: PlayerCharacter = %PlayerCharacter
@onready var animation_player: AnimationPlayer = %AnimationPlayer
@onready var timer: Timer = %Timer

func _ready() -> void:
	player_character.set_process_input(false)
	dark_monk.health_bar.visible = false
	player_character.health_bar.visible = false
	play_intro_cutscene()

func play_intro_cutscene():
	anim_intro_init()
	animation_player.play("Intro")

func anim_intro_init():
	player_character.animation_player.play("read_book")
	dark_monk.animation_player.play("move")

func anim_darkmonk_attack():
	dark_monk.animation_player.play("move_to_idle")
	dark_monk.animation_player.queue("idle")
	%Timer.start(3)
	await %Timer.timeout
	%Timer.stop()
	dark_monk.animation_player.play("sword_attack")
	await dark_monk.animation_player.animation_finished
	player_character.animation_player.play("idle")
	%Timer.start(.5)
	await %Timer.timeout
	%Timer.stop()
	player_character.animation_player.play("death")
	await player_character.animation_player.animation_finished
	%Timer.start(2)
	await %Timer.timeout
	%Timer.stop()
	%AnimationPlayer.play("GameOverText")


func _on_button_pressed() -> void:
	player_character.set_process_input(true)
	get_tree().change_scene_to_packed(preload(Global.MAIN_GAME_PATH))
