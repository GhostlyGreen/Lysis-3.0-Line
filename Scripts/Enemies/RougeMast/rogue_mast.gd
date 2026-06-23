extends Boss
###--- CRITICAL THE SUSTAINED LASER IS A BUGGY MESS - FIX ASAP! ---###


### ---------------------- VARIABLES ---------------------- ###
### /////////////////////////////////////////////////////// ###
### /////////////////////////////////////////////////////// ### 

#region HITBOXES
@onready var hitbox_script = $Hitboxes/Hitbox
@onready var dash_indicator = $Visuals/AnimatedSprite2D/DashIndicator
#endregion

@onready var movement_control = %MovementControl
@onready var animation_control = %AnimationControl
#endregion

#region VISUALS

#endregion

#region AUDIO

#endregion






######################## <FUNCTIONS> ########################
### /////////////////////////////////////////////////////// ###
### /////////////////////////////////////////////////////// ### 




### ------------ FUNCTIONS: REGULATORY ------------ ###

func _ready() -> void:
	super()
	### --- NAV2D AVOIDANCE --- ### 
	nav2d.avoidance_enabled = avoidance_enabled 
	nav2d.radius = radius # How much space to keep between neighbhors
	nav2d.max_speed = speed # How fast should I make way for neighbors
	nav2d.neighbor_distance = neighbor_distance # How far to scan for neighbors
	nav2d.max_neighbors = max_neighbors # Max number of neighbors to consider
	nav2d.time_horizon_agents = time # Time to predict collisions with agents
	can_fire = true
	can_fire = true
	
	




func _physics_process(delta: float) -> void:
	super(delta)

	
	
	# NOTE put this at the very end
	var axis = (nav2d.get_next_path_position() - global_position).normalized()
	var intended_velocity = axis * speed
	nav2d.target_position = target.global_position
	nav2d.set_velocity(intended_velocity)
	
	velocity = movement_control.movement_calculator(delta)
	var delta_rotation = movement_control.rotation_calculator(delta)
	if movement_control.rotation_locked:
		pass
	elif movement_control.has_rotation_output == true:
		rotation += delta_rotation
	else:
		rotation = (target.global_position - global_position).angle()
	move_and_slide()


### ------------ FUNCTIONS: SIGNAL BASED ------------ ###


func _on_navigation_agent_2d_velocity_computed(safe_velocity: Vector2) -> void:
	if is_actionable:
		movement_control.navigation_velocity = safe_velocity
