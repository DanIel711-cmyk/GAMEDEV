																																																																					extends KinematicBody2D

const MOTION_SPEED = 150.0
const MAX_HEALTH = 5

const CHARACTER_INDEX_TO_PATH = {
	1: "res://assets/charwalk.png",
	2: "res://assets/betty.png"
}

var current_anim = ""
var prev_bombing = false
var bomb_index = 0
var current_health = MAX_HEALTH

func init(index_char):
	if CHARACTER_INDEX_TO_PATH.has(index_char):
		var file_path_character = CHARACTER_INDEX_TO_PATH[index_char]

		if has_node("sprite"):
			get_node("sprite").texture = load(file_path_character)
		elif has_node("Sprite"):
			get_node("Sprite").texture = load(file_path_character)

func _ready():
	current_health = MAX_HEALTH

func _physics_process(delta):
	var direction = Vector2.ZERO
	var velocity = Vector2.ZERO
	var new_anim = "standing"

	# Player movement
	direction.x = Input.get_action_strength("move_right") - Input.get_action_strength("move_left")
	direction.y = Input.get_action_strength("move_down") - Input.get_action_strength("move_up")

	if direction != Vector2.ZERO:
		direction = direction.normalized()

	velocity = direction * MOTION_SPEED

	# Bomb placement
	var bombing = Input.is_action_pressed("set_bomb")
	if bombing and not prev_bombing:
		setup_bomb()

	prev_bombing = bombing

	# Animation change based on movement direction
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

	play_anim(new_anim)

	move_and_slide(velocity)

func play_anim(anim_name):
	if anim_name == current_anim:
		return

	current_anim = anim_name

	if has_node("anim"):
		var anim_player = get_node("anim")

		if anim_player.has_animation(anim_name):
			anim_player.play(anim_name)

func setup_bomb():
	var bomb = preload("res://scenes/bomb.tscn").instance()

	bomb.set_name("Bomb" + str(bomb_index))
	bomb_index += 1

	bomb.global_position = global_position

	var world = get_parent()

	if world.name == "Players":
		world = world.get_parent()

	world.add_child(bomb)

func exploded(_by_who = null):
	take_damage(1)

func take_damage(amount):
	if current_health <= 0:
		return

	current_health -= amount

	var world = get_parent()

	if world.name == "Players":
		world = world.get_parent()

	if world.has_node("Score"):
		world.get_node("Score").modify_health(0, current_health)

	if current_health <= 0:
		die()

func die():
	queue_free()

func set_player_name(new_name):
	if has_node("label"):
		get_node("label").set_text(new_name)
