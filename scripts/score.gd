extends HBoxContainer

const MAX_HEALTH = 5

var player_label = null
var player_name = "Player"
var score = 0
var health = MAX_HEALTH
var game_finished = false

func _ready():
	if has_node("../Winner"):
		get_node("../Winner").hide()

	set_process(true)

func _process(_delta):
	if game_finished:
		return

	if health <= 0:
		game_finished = true

		if has_node("../Winner"):
			get_node("../Winner").set_text("GAME OVER")
			get_node("../Winner").show()

		return

	if has_node("../Rocks"):
		var rocks_left = get_node("../Rocks").get_child_count()

		if rocks_left == 0:
			game_finished = true

			if has_node("../Winner"):
				get_node("../Winner").set_text("YOU WIN!\nSCORE: " + str(score))
				get_node("../Winner").show()

func add_player(_id, new_player_name):
	player_name = new_player_name

	var l = Label.new()
	l.set_align(Label.ALIGN_CENTER)
	l.set_h_size_flags(SIZE_EXPAND_FILL)

	if ResourceLoader.exists("res://assets/montserrat.otf"):
		var font = DynamicFont.new()
		font.set_size(18)
		font.set_font_data(preload("res://assets/montserrat.otf"))
		l.add_font_override("font", font)

	add_child(l)

	player_label = l
	refresh_score_and_health()

func increase_score(amount):
	score += amount
	refresh_score_and_health()

func modify_health(_player_id, new_health):
	health = new_health
	refresh_score_and_health()

func refresh_score_and_health():
	if player_label == null:
		return

	player_label.set_text(
		player_name
		+ "\nscore: "
		+ str(score)
		+ "\nhealth: "
		+ str(health)
	)

func _on_exit_game_pressed():
	gamestate.end_game()
