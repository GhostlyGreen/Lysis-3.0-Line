extends Enemy

var direction = Vector2.ZERO

#region HITBOXES
@onready var dash_hitbox = $Hitboxes/DashHitbox/CollisionShape2D
#endregion

#region LOGIC

#endregion

#region VISUALS
@onready var sprite = $Visuals/AnimatedSprite2D
#endregion

#region AUDIO

#endregion



var is_dashing = false
var dash_speed = 12000 
var dash_velocity = 12000
var dash_time_elapsed = 0.0
var dash_duration = 1.5 #0.2 

const DASH_STAMINA_COST = 4
const DASH_DETECTION_RADIUS = 1000
const DASH_DECAY = 0.95

func _ready() -> void:
	super()
	sprite.play("Idle")
	stamina = 2
	
	collision_layer = 1
	collision_mask = 8
	
	### --- NAV2D AVOIDANCE --- ### 
	nav2d.avoidance_enabled = true 
	nav2d.radius = 75 # How much space to keep between neighbhors
	nav2d.max_speed = speed # How fast should I make way for neighbors
	nav2d.neighbor_distance = 500 # How far to scan for neighbors
	nav2d.max_neighbors = 10 # Max number of neighbors to consider
	nav2d.time_horizon_agents = 1.0 # Time to predict collisions with agents


func get_nearest_ally():
	var allies = get_tree().get_nodes_in_group("Ally")
	var nearest = null
	var nearest_dist = INF
	
	for a in allies:
		if not is_instance_valid(a):
			continue
		var d = global_position.distance_to(a.global_position)
		nearest_dist = d
		nearest = a
	return nearest


func start_dash():
	is_dashing = true # Regulatory var -> true
	stamina -= DASH_STAMINA_COST # Reduce Stamina
	direction = (target.global_position - global_position).normalized()
	dash_velocity = dash_speed # Sets the dash variable speed to the initial speed
	dash_time_elapsed = 0.0 # Reset dash time
	sprite.play("DashCharge")



func _physics_process(delta: float) -> void:
	super._physics_process(delta)
	
	sprite.rotation = velocity.angle()
	
	
	# Movement script
	var axis = (nav2d.get_next_path_position() - global_position).normalized()
	var intended_velocity = axis * speed
	target = get_nearest_ally()
	if not is_dashing:
		nav2d.target_position = target.global_position
		nav2d.set_velocity(intended_velocity)
	
	# Attack Script
	var distance_to_target = position.distance_to(target.global_position)
	if distance_to_target < DASH_DETECTION_RADIUS and stamina >= DASH_STAMINA_COST and not is_dashing:
		start_dash()
	if is_dashing:
		is_actionable = false
		
		await get_tree().create_timer(0.25).timeout
		
		hitbox.disabled = true
		dash_hitbox.disabled = false
		sprite.play("Dash")
		
		dash_time_elapsed += delta # Updates dash time elapsed
		dash_velocity *= DASH_DECAY # Exponentially decreases dash velocity
		velocity = direction * dash_velocity # applies dash movement
		
		move_and_slide()
		if dash_velocity < (speed + 400) or dash_time_elapsed > dash_duration: # terminates dash
			is_dashing = false
			dash_hitbox.disabled = true
			sprite.play("Cooldown")
			await get_tree().create_timer(0.5).timeout
			is_actionable = true
			hitbox.disabled = false
			sprite.play("Idle")
		
		

func _on_navigation_agent_2d_velocity_computed(safe_velocity: Vector2) -> void:
	if not is_dashing and is_actionable:
		velocity = safe_velocity
		move_and_slide()
