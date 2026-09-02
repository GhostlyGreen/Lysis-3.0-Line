extends Controller

func _physics_process(delta: float) -> void:
	if target != null:
		distance_to_target = global_position.distance_to(target.global_position)
