extends Area2D

export(float) var fuse_time = 4.0

var in_area = []
var has_exploded = false

func _ready():
	if has_node("KinematicBody/CollisionShape2D"):
		get_node("KinematicBody/CollisionShape2D").disabled = true

	start_fuse()

func start_fuse():
	yield(get_tree().create_timer(fuse_time), "timeout")

	if has_exploded:
		return

	if has_node("AnimationPlayer"):
		var anim_player = get_node("AnimationPlayer")

		if anim_player.has_animation("explode"):
			anim_player.play("explode")
			return

	explode()
	done()

func explode():
	if has_exploded:
		return

	has_exploded = true

	for p in in_area:
		if p == null:
			continue

		if p.has_method("exploded"):
			var blocked_by_wall = false
			var world_state = get_world_2d().direct_space_state

			var exclude_list = [self]

			if has_node("KinematicBody"):
				exclude_list.append(get_node("KinematicBody"))

			var result = world_state.intersect_ray(global_position, p.global_position, exclude_list)

			if not result.empty():
				if result["collider"] is TileMap:
					blocked_by_wall = true

			if not blocked_by_wall:
				p.exploded(null)

func done():
	queue_free()

func _on_bomb_body_enter(body):
	if not body in in_area:
		in_area.append(body)

func _on_bomb_body_exit(body):
	in_area.erase(body)

func disable_kinematic_collision():
	if has_node("KinematicBody/CollisionShape2D"):
		get_node("KinematicBody/CollisionShape2D").disabled = false

func _on_BombAreaCollision_body_exited(_body):
	call_deferred("disable_kinematic_collision")
