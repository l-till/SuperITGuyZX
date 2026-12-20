# save_manager.gd
extends Node


#
func save_game():
	var file = FileAccess.open("user://savegame.data", FileAccess.WRITE)
	
	var saved_data = {}
	saved_data["lives"] = GameState.lives
	saved_data["chips"] = GameState.chips
	
	
	file.store_var(saved_data)
	file.close()


#
func load_game():
	if not FileAccess.file_exists("user://savegame.data"):
		return false
	
	var file = FileAccess.open("user://savegame.data", FileAccess.READ)
	if file == null:
		return false
	
	var saved_data = file.get_var()
	GameState.lives = saved_data["lives"]
	GameState.chips = saved_data["chips"]
	
	file.close()
	
	
	
	
