extends KinematicBody2D

var speed = 200
var current_anim = ""
var bomb_index = 0
var prev_bombing = false

func _ready():
	set_player_name("")

func _physics_process(_delta):
	var direction = Vector2.ZERO
	var velocity = Vector2.ZERO

	direction.x = Input.get_action_strength("move_right") - Input.get_action_strength("move_left")
	direction.y = Input.get_action_strength("move_down") - Input.get_action_strength("move_up")

	if direction != Vector2.ZERO:
		direction = direction.normalized()

	velocity = direction * speed

	var new_anim = "standing"

	if direction != Vector2.ZERO:
		if velocity.y < 0:
			new_anim = "walk_up"
		elif velocity.y > 0:
			new_anim = "walk_down"

		if abs(velocity.x) > abs(velocity.y):
			if velocity.x < 0:
				new_anim = "walk_left"
			else:
				new_anim = "walk_right"

	if new_anim != current_anim:
		current_anim = new_anim

		if has_node("anim"):
			get_node("anim").play(current_anim)

	move_and_slide(velocity)

	if has_node("/root/Lobby"):
		var lobby = get_node("/root/Lobby")

		global_position.y = clamp(global_position.y, 0, lobby.rect_size.y)
		global_position.x = clamp(global_position.x, 0, lobby.rect_size.x)

	var bombing = Input.is_action_pressed("set_bomb")

	if bombing and not prev_bombing:
		setup_bomb()

	prev_bombing = bombing

func set_player_name(new_name):
	if has_node("label"):
		get_node("label").set_text(new_name)

func setup_bomb():
	var bomb = preload("res://scenes/bomb.tscn").instance()

	bomb.set_name("LobbyBomb" + str(bomb_index))
	bomb_index += 1

	bomb.global_position = global_position

	get_parent().add_child(bomb)
