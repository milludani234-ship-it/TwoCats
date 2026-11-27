extends Area2D

signal cat_arrived(player_id: int)
signal victory_achieved()

@onready var animated_door: AnimatedSprite2D = $AnimatedDoor
@onready var status_label: Label = $StatusLabel

var arrived_cats: Array[int] = []
var is_victory: bool = false
var is_game_over: bool = false

func _ready() -> void:
	if status_label:
		status_label.text = "META"
	if animated_door:
		animated_door.play("cerrada")

func trigger_game_over() -> void:
	is_game_over = true

func _on_body_entered(body: Node2D) -> void:
	if is_victory or is_game_over:
		return

	if body.has_method("collect_milk") and "player_id" in body:
		var pid: int = body.player_id
		if not arrived_cats.has(pid):
			arrived_cats.append(pid)

			# Dejar al gato esperando a un lado de la puerta sin poder avanzar
			var wait_offset: float = -18.0 if arrived_cats.size() == 1 else 18.0
			if body.has_method("wait_at_door"):
				body.wait_at_door(global_position.x + wait_offset)

			if animated_door:
				animated_door.play("abierta")

			cat_arrived.emit(pid)

			if arrived_cats.size() == 1:
				if status_label:
					status_label.text = "¡Gato %d listo! (1/2)" % pid
			elif arrived_cats.size() >= 2:
				is_victory = true
				if status_label:
					status_label.text = "¡Nivel completado!"
				victory_achieved.emit()
