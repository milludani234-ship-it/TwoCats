extends Area2D

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("jugadores") and body.has_method("respawn"):
		body.respawn()
