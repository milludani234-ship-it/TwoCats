extends CharacterBody2D

@export var speed: float = 35.0
@export var patrol_distance: float = 50.0

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D

var start_x: float
var direction: float = 1.0
var is_game_over: bool = false

func _ready() -> void:
	add_to_group("enemigos")
	start_x = position.x
	if animated_sprite:
		animated_sprite.play("caminar")

func _physics_process(delta: float) -> void:
	if is_game_over:
		velocity = Vector2.ZERO
		return

	# Apply gravity so the enemy walks naturally on the terrain.
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Patrol left and right within the patrol range.
	if direction > 0.0 and position.x >= start_x + patrol_distance:
		direction = -1.0
	elif direction < 0.0 and position.x <= start_x:
		direction = 1.0

	# Reverse direction if hitting a wall.
	if is_on_wall():
		direction = -direction

	velocity.x = direction * speed

	if animated_sprite:
		# Chicken sprite in Sprout Lands faces left by default.
		animated_sprite.flip_h = direction > 0.0

	move_and_slide()

func trigger_game_over() -> void:
	is_game_over = true
	velocity = Vector2.ZERO
	set_physics_process(false)
	if animated_sprite:
		animated_sprite.play("reposo")

func _on_hitbox_body_entered(body: Node2D) -> void:
	if is_game_over:
		return
	if body.has_method("respawn"):
		body.respawn()
