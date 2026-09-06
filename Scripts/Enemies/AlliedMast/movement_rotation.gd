extends movement_and_rotation

@onready var controllers = %Controllers

func _ready():
	nav2d.avoidance_enabled = avoidance_enabled
	nav2d.radius = radius
	nav2d.neighbor_distance = neighbor_distance
	nav2d.max_neighbors = max_neighbors
	nav2d.time_horizon_agents = time_horizon_agents
	nav2d.max_speed = stats.speed

func _physics_process(delta: float) -> void:
	
	if not is_instance_valid(controllers.target):
		return  # no valid target, skip movement this frame
	
	var axis = (nav2d.get_next_path_position() - global_position).normalized()
	var intended_velocity = axis * stats.speed
	nav2d.target_position = controllers.target.global_position
	nav2d.set_velocity(intended_velocity)


func _on_navigation_agent_2d_velocity_computed(safe_velocity: Vector2) -> void:
	navigation_velocity = safe_velocity
