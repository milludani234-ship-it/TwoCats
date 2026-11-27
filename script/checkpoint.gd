extends Area2D

signal checkpoint_activated(pos: Vector2)

@export var is_initial_checkpoint: bool = false

@onready var sprite: Sprite2D = $Sprite2D
@onready var status_label: Label = $StatusLabel

var is_active: bool = false

func _ready() -> void:
	if is_initial_checkpoint:
		activate(false)
	else:
		_set_visual_state(false)

func _on_body_entered(body: Node2D) -> void:
	if is_active:
		return
	if body.is_in_group("jugadores") or body.has_method("collect_milk"):
		activate(true)

func activate(notify: bool = true) -> void:
	if is_active and notify:
		return
	is_active = true
	_set_visual_state(true)
	
	# Actualizar punto de control en todos los gatos
	get_tree().call_group("jugadores", "set_checkpoint", global_position)
	checkpoint_activated.emit(global_position)
	
	if notify:
		print("Checkpoint activado en: ", global_position)
		var am: Node = get_node_or_null("/root/AudioManager")
		if am:
			am.play_checkpoint()
		if status_label:
			status_label.text = "✅ ¡Punto guardado!"
			await get_tree().create_timer(2.0).timeout
			if is_instance_valid(status_label):
				status_label.text = "✅ Checkpoint"

func _set_visual_state(active: bool) -> void:
	if sprite:
		# Frame 2: nido con huevo (activo). Frame 3: nido vacío (inactivo)
		sprite.frame = 2 if active else 3
		sprite.modulate = Color(1.0, 1.0, 1.0, 1.0) if active else Color(0.85, 0.85, 0.85, 0.75)
	if status_label:
		if active:
			status_label.text = "✅ Checkpoint"
			status_label.modulate = Color(0.65, 1.0, 0.65, 1.0)
		else:
			status_label.text = "🚩 Checkpoint"
			status_label.modulate = Color(0.9, 0.9, 0.9, 0.75)
