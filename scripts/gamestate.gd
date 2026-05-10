extends Node

var player_name = "Player"
var player_character_index = 1

# Start the game, change to World scene
func start_game(new_player_name, char_index):
	player_name = new_player_name
	player_character_index = char_index

	# Go straight to World scene
	var error = get_tree().change_scene("res://scenes/world.tscn")
	if error != OK:
		print("Failed to load World scene. Error: " + str(error))

# End the game and return to  or restart
func end_game():
	emit_signal("game_ended")
	var error = get_tree().reload_current_scene()
	if error != OK:
		print("Failed to restart game. Error: " + str(error))
