extends movement_and_rotation

@onready var controllers = %Controllers


func _physics_process(delta: float) -> void:
	super(delta)
	
	
	var axis = (nav2d.get_next_path_position() - global_position).normalized()
	var intended_velocity = axis * stats.speed
	if controllers.target != null:
		nav2d.target_position = controllers.target.global_position
	nav2d.set_velocity(intended_velocity)


func _on_navigation_agent_2d_velocity_computed(safe_velocity: Vector2) -> void:
	navigation_velocity = safe_velocity
