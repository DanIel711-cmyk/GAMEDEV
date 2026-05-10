extends Node2D

const PLAYER_SCENE = preload("res://scenes/player.tscn")

func _ready():
	init_world()

func init_world():
	var player = PLAYER_SCENE.instance()

	var spawn_pos = Vector2.ZERO  # Default spawn position (0, 0)

	# Ensure the path is correct and exists
	var spawn_points_node = get_node("SpawnPoints")
	if spawn_points_node and spawn_points_node.get_child_count() > 0:
		spawn_pos = spawn_points_node.get_child(0).position  # Get position of the first spawn point
	else:
		print("Spawn point 0 not found. Defaulting to (0, 0).")

	player.position = spawn_pos
	player.set_name("Player")

	if has_node("/root/gamestate"):  # Ensure gamestate exists
		player.init(gamestate.player_character_index)  # Make sure this init() method exists in player.gd
		player.set_player_name(gamestate.player_name)

	# Add the player to the scene
	$Players.add_child(player)

	# Add score if Score node exists
	if has_node("Score"):
		$Score.add_player(0, gamestate.player_name)


