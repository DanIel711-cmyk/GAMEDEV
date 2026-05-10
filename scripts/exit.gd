extends Area2D

func _on_Exit_body_entered(body):
	if body.is_in_group("player"):
		print("Player entered exit!")  # debug check
		get_tree().change_scene("res://scenes/town.tscn")
