extends Area2D

var is_collected: bool = false

func _on_body_entered(body: Node2D) -> void:
	if is_collected:
		return
	if body.has_method("collect_milk"):
		is_collected = true
		set_deferred("monitoring", false)
		body.collect_milk()
		queue_free()
	else:
		print("+1 leche.")
		queue_free()
