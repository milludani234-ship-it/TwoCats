extends CharacterBody2D

signal stats_changed(player_id: int, lives: int, milk: int)
signal player_died(player_id: int)

@export var player_id: int = 1
@export var max_lives: int = 3

const SPEED = 130.0
const JUMP_VELOCITY = -300.0
const PIT_DEATH_Y: float = 85.0

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D

var spawn_point: Vector2
var checkpoint_position: Vector2 = Vector2.ZERO
var last_safe_position: Vector2 = Vector2.ZERO
var lives: int = 3
var milk: int = 0
var is_dead: bool = false
var is_game_over: bool = false
var is_invulnerable: bool = false
var is_waiting_at_door: bool = false
var is_respawning: bool = false

func _get_audio_manager() -> Node:
	return get_node_or_null("/root/AudioManager")

func _ready() -> void:
	add_to_group("jugadores")
	if player_id == 1:
		add_to_group("jugador1")
	else:
		add_to_group("jugador2")
	lives = max_lives
	spawn_point = global_position
	checkpoint_position = global_position
	last_safe_position = global_position
	_setup_inputs()

func _physics_process(delta: float) -> void:
	if is_dead or is_game_over:
		velocity = Vector2.ZERO
		return

	# Detección preventiva si el jugador cae al abismo
	if global_position.y > PIT_DEATH_Y and not is_respawning:
		respawn()
		return

	if is_waiting_at_door:
		velocity.x = 0.0
		if not is_on_floor():
			velocity += get_gravity() * delta
		move_and_slide()
		if animated_sprite:
			animated_sprite.play("reposo")
		return

	# Gravedad
	if not is_on_floor():
		velocity += get_gravity() * delta
	elif not is_invulnerable:
		last_safe_position = global_position

	var left_action: String = "p1_left" if player_id == 1 else "p2_left"
	var right_action: String = "p1_right" if player_id == 1 else "p2_right"
	var jump_action: String = "p1_jump" if player_id == 1 else "p2_jump"

	# Salto
	if Input.is_action_just_pressed(jump_action) and is_on_floor():
		velocity.y = JUMP_VELOCITY
		var am: Node = _get_audio_manager()
		if am:
			am.play_jump()

	# Movimiento horizontal
	var direction: float = Input.get_axis(left_action, right_action)
	if direction != 0.0:
		velocity.x = direction * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)

	# Animaciones y orientación
	if animated_sprite:
		if direction != 0.0:
			animated_sprite.play("caminar")
			animated_sprite.flip_h = direction < 0.0
		else:
			animated_sprite.play("reposo")

	move_and_slide()

func collect_milk() -> void:
	if is_dead or is_game_over:
		return
	milk += 1
	print("Gato %d recogió leche. Total: %d" % [player_id, milk])
	var am: Node = _get_audio_manager()
	if am:
		am.play_milk()
	stats_changed.emit(player_id, lives, milk)

func set_checkpoint(new_pos: Vector2) -> void:
	# El punto de control avanza a lo largo del nivel o acepta el checkpoint inicial
	if checkpoint_position == Vector2.ZERO or new_pos.x >= checkpoint_position.x - 50.0:
		checkpoint_position = new_pos

func calculate_respawn_position() -> Vector2:
	var base_target: Vector2 = checkpoint_position if checkpoint_position != Vector2.ZERO else spawn_point
	var offset_x: float = -12.0 if player_id == 1 else 12.0
	return Vector2(base_target.x + offset_x, base_target.y)

func respawn() -> void:
	if is_dead or is_game_over or is_respawning:
		return

	is_respawning = true
	lives -= 1
	print("Gato %d cayó/perdió vida. Vidas restantes: %d" % [player_id, lives])
	stats_changed.emit(player_id, lives, milk)

	if lives <= 0:
		lives = 0
		is_dead = true
		is_game_over = true
		velocity = Vector2.ZERO
		if animated_sprite:
			animated_sprite.play("reposo")
		var am: Node = _get_audio_manager()
		if am:
			am.play_life_lost()
		get_tree().call_group("jugadores", "trigger_game_over")
		player_died.emit(player_id)
	else:
		var am: Node = _get_audio_manager()
		if am:
			am.play_hurt()
		var respawn_pos: Vector2 = calculate_respawn_position()
		global_position = respawn_pos
		velocity = Vector2.ZERO
		is_invulnerable = true
		if animated_sprite:
			animated_sprite.play("reposo")
			animated_sprite.modulate.a = 0.5
		
		# Pausa de protección breve para reubicación limpia
		await get_tree().create_timer(0.2).timeout
		is_respawning = false
		
		# Periodo de invulnerabilidad tras reaparecer
		await get_tree().create_timer(0.8).timeout
		if is_instance_valid(animated_sprite):
			animated_sprite.modulate.a = 1.0
		is_invulnerable = false

func take_damage() -> void:
	if is_invulnerable or is_dead or is_game_over:
		return
	respawn()

func trigger_game_over() -> void:
	is_game_over = true
	is_dead = true
	velocity = Vector2.ZERO
	set_physics_process(false)
	if animated_sprite:
		animated_sprite.play("reposo")

func wait_at_door(target_x: float) -> void:
	if is_game_over:
		return
	is_waiting_at_door = true
	velocity = Vector2.ZERO
	global_position.x = target_x
	if animated_sprite:
		animated_sprite.play("reposo")

func _setup_inputs() -> void:
	var actions_config: Dictionary = {
		"p1_left": {
			"key": KEY_A,
			"device": 0,
			"button": JOY_BUTTON_DPAD_LEFT,
			"axis": JOY_AXIS_LEFT_X,
			"axis_val": -1.0
		},
		"p1_right": {
			"key": KEY_D,
			"device": 0,
			"button": JOY_BUTTON_DPAD_RIGHT,
			"axis": JOY_AXIS_LEFT_X,
			"axis_val": 1.0
		},
		"p1_jump": {
			"key": KEY_W,
			"device": 0,
			"button": JOY_BUTTON_X, # button_index = 2 (X inferior en los mandos físicos)
			"axis": -1,
			"axis_val": 0.0
		},
		"p2_left": {
			"key": KEY_LEFT,
			"device": 1,
			"button": JOY_BUTTON_DPAD_LEFT,
			"axis": JOY_AXIS_LEFT_X,
			"axis_val": -1.0
		},
		"p2_right": {
			"key": KEY_RIGHT,
			"device": 1,
			"button": JOY_BUTTON_DPAD_RIGHT,
			"axis": JOY_AXIS_LEFT_X,
			"axis_val": 1.0
		},
		"p2_jump": {
			"key": KEY_UP,
			"device": 1,
			"button": JOY_BUTTON_X, # button_index = 2 (X inferior en los mandos físicos)
			"axis": -1,
			"axis_val": 0.0
		}
	}

	for action_name in actions_config:
		var cfg: Dictionary = actions_config[action_name]
		if not InputMap.has_action(action_name):
			InputMap.add_action(action_name, 0.5)

		var has_key: bool = false
		var has_btn: bool = false
		var has_motion: bool = false

		for ev in InputMap.action_get_events(action_name):
			if ev is InputEventKey and ev.keycode == cfg["key"]:
				has_key = true
			elif ev is InputEventJoypadButton and ev.device == cfg["device"] and ev.button_index == cfg["button"]:
				has_btn = true
			elif ev is InputEventJoypadMotion and cfg["axis"] != -1 and ev.device == cfg["device"] and ev.axis == cfg["axis"] and is_equal_approx(ev.axis_value, cfg["axis_val"]):
				has_motion = true

		if not has_key:
			var key_ev: InputEventKey = InputEventKey.new()
			key_ev.keycode = cfg["key"]
			InputMap.action_add_event(action_name, key_ev)

		if not has_btn:
			var btn_ev: InputEventJoypadButton = InputEventJoypadButton.new()
			btn_ev.device = cfg["device"]
			btn_ev.button_index = cfg["button"]
			InputMap.action_add_event(action_name, btn_ev)

		if not has_motion and cfg["axis"] != -1:
			var motion_ev: InputEventJoypadMotion = InputEventJoypadMotion.new()
			motion_ev.device = cfg["device"]
			motion_ev.axis = cfg["axis"]
			motion_ev.axis_value = cfg["axis_val"]
			InputMap.action_add_event(action_name, motion_ev)
