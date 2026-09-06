extends Boss


signal step 
signal indicator_step

#region HITBOXES
#@onready var firing_hitbox = $Hitboxes/FiringHitbox/CollisionShape2D
@onready var hitbox_script = $Combat/Hitboxes/Hitbox

@onready var controllers = %Controllers
@onready var movement_control = %MovementControl

# Lasers
@onready var scatter = %ScatterLaser
@onready var sweep = %SweepLaser
@onready var sustain = %SustainLaser


#endregion
#region LOGIC
@onready var attack_reset = $Stats/AttackReset
#endregion
#region VISUALS
@onready var dash_indicator = %DashIndicator
@onready var sweep_indicator = %SweepIndicator
@onready var scatter_indicator = %ScatterIndicator
@onready var sustain_indicator = %SustainIndicator
#endregion
#region AUDIO

# CRITICAL REDO THIS SYSTEM
@onready var indicator = $Audio/MastIndicator
@onready var dash_indicatorfx = $Audio/DashIndicator
@onready var dashfx = $Audio/Dash
@onready var laser = $Audio/Laser
#endregion





######################## <FUNCTIONS> ########################
### /////////////////////////////////////////////////////// ###
### /////////////////////////////////////////////////////// ### 




### ------------ FUNCTIONS: REGULATORY ------------ ###

func _ready() -> void:
	super()
	### --- NAV2D AVOIDANCE --- ### 
	#nav2d.avoidance_enabled = avoidance_enabled 
	#nav2d.radius = radius # How much space to keep between neighbhors
	#nav2d.max_speed = speed # How fast should I make way for neighbors
	#nav2d.neighbor_distance = neighbor_distance # How far to scan for neighbors
	#nav2d.max_neighbors = max_neighbors # Max number of neighbors to consider
	#nav2d.time_horizon_agents = time # Time to predict collisions with agents
	#can_fire = true
	#can_fire = true




func _physics_process(delta: float) -> void:

	
	
	# NOTE put this at the very end

	
	velocity = movement_control.movement_calculator(delta)
	var delta_rotation = movement_control.rotation_calculator(delta)
	if movement_control.rotation_locked:
		pass
	elif movement_control.has_rotation_output == true:
		rotation += delta_rotation
	else:
		rotation = (controllers.target.global_position - global_position).angle()
	move_and_slide()


### ------------ FUNCTIONS: SIGNAL BASED ------------ ###


func _on_navigation_agent_2d_velocity_computed(safe_velocity: Vector2) -> void:
	if stats.is_actionable:
		movement_control.navigation_velocity = safe_velocity
