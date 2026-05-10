extends KinematicBody2D
onready var animated_sprite: AnimatedSprite = $AnimatedSprite
export var speed: float = 96.0
export var change_direction_timeout: float = 3.0
const TILE_SIZE: int = 48
var current_change_direction_timeout: float = 0.0
var direction: Vector2 = Vector2.LEFT
var is_dead: bool = false
var can_damage: bool = true  # FIX 3

func _ready() -> void:
	position.x = round(position.x / TILE_SIZE) * TILE_SIZE
	position.y = round(position.y / TILE_SIZE) * TILE_SIZE
	# FIX 1: LEFT at RIGHT lang
	var dirs = [Vector2.LEFT, Vector2.RIGHT]
	dirs.shuffle()
	direction = dirs[0]
	change_sprite_direction(direction)
	animated_sprite.connect("animation_finished", self, "_on_animated_sprite_animation_finished")

func _physics_process(delta: float) -> void:
	if is_dead:
		return
	current_change_direction_timeout += delta
	var tile_center = Vector2(
		round(position.x / TILE_SIZE) * TILE_SIZE,
		round(position.y / TILE_SIZE) * TILE_SIZE
	)
	# FIX 1: Y snap lang kasi horizontal movement na lang
	position.y = lerp(position.y, tile_center.y, 0.3)
	var motion = direction * speed * delta
	var collision = move_and_collide(motion)
	if collision:
		var collider = collision.collider
		if collider.is_in_group("enemies"):
			return
		# FIX 3: isang damage lang per second
		if collider.has_method("take_damage") and can_damage:
			collider.take_damage(1)
			can_damage = false
			yield(get_tree().create_timer(1.0), "timeout")
			can_damage = true
			return
		_pick_new_direction()
		return
	var dist = position.distance_to(tile_center)
	if dist < 4.0 and current_change_direction_timeout >= change_direction_timeout:
		position = tile_center
		_pick_new_direction()

func _pick_new_direction() -> void:
	# FIX 1: LEFT at RIGHT lang ang choices
	var dirs = [Vector2.LEFT, Vector2.RIGHT]
	dirs.shuffle()
	for d in dirs:
		if d == -direction:
			continue
		var test = move_and_collide(d * (TILE_SIZE * 0.6), true, true, true)
		if test == null or (test.collider != null and test.collider.is_in_group("enemies")):
			direction = d
			change_sprite_direction(direction)
			current_change_direction_timeout = 0
			return
	direction = -direction
	change_sprite_direction(direction)
	current_change_direction_timeout = 0

func change_sprite_direction(new_dir: Vector2):
	if animated_sprite.animation != "walk":
		animated_sprite.play("walk")

func exploded(_by_who = null):
	die()

func die():
	if is_dead:
		return
	is_dead = true
	animated_sprite.play("die")
	set_physics_process(false)

# FIX 2: Tinitiyak na queue_free() tatawagin pagkatapos ng die animation
func _on_animated_sprite_animation_finished() -> void:
	if animated_sprite.animation == "die":
		queue_free()
