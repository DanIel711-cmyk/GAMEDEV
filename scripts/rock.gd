extends KinematicBody2D

var destroyed = false

func exploded(_by_who = null):
	if destroyed:
		return

	destroyed = true

	var world = get_parent()

	if world.name == "Rocks":
		world = world.get_parent()

	if world.has_node("Score"):
		world.get_node("Score").increase_score(1)

	if has_node("CollisionShape2D"):
		get_node("CollisionShape2D").disabled = true

	if has_node("AnimationPlayer"):
		var anim_player = get_node("AnimationPlayer")

		if anim_player.has_animation("explode"):
			anim_player.play("explode")
			yield(anim_player, "animation_finished")

	queue_free()
