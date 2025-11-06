extends Node

signal save_game_data(data : Dictionary)
signal load_game_data(data : Dictionary)
signal enemy_death(enemy : BaseEnemy)
signal player_xp_gained
signal player_leveled_up
signal character_menu_visibility_changed


func emit_player_xp_gained():
	player_xp_gained.emit()


func emit_player_leveled_up():
	player_leveled_up.emit()


func emit_save_game_data(data : Dictionary):
	save_game_data.emit(data)


func emit_load_game_data(data : Dictionary):
	load_game_data.emit(data)


func emit_enemy_death(enemy : BaseEnemy):
	enemy_death.emit(enemy)


func emit_character_menu_visibility_changed():
	character_menu_visibility_changed.emit()
