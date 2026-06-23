extends Enemy
class_name Ranged_Enemy

#region HITBOXES
@onready var shootingPoint = $Hitboxes/ShootingPoint

#endregion

#region LOGIC

#endregion

#region VISUALS
@onready var sprite = $Visuals/AnimatedSprite2D
#endregion

#region AUDIO

#endregion

### ------------ VARIABLES ------------ ###

# Attack Related
@export_category("Attack Related")
@export var attack_cooldown = 0.0 # NOTE Placeholders
@export var M1_cooldown = 4.0
@export var m2_cooldown = 4.0

var firing = false
var can_fire = false

enum AttackModes { MELEE, RANGED, IDLE }
var attack_mode: AttackModes = AttackModes.MELEE 
@export var recoil_decay = 0.0
var is_recoiling := false
var recoil_velocity: Vector2 = Vector2.ZERO # SEE HOW THIS WORKS!

# Movement Related
@export_category("Movement")
@export var mobile = false


@export_category("NAV2D settings")
@export var avoidance_enabled = true
@export var radius = 400
@export var neighbor_distance = 500
@export var max_neighbors = 5
@export var time = 1.0

# --- Melee Stage Logic --- #

@export_category("Dash Related")
@export var is_dashing = false
@export var dash_speed = 12000 
@export var dash_velocity = 12000
@export var dash_time_elapsed = 0.0
@export var dash_duration = 1.5 #0.2 

const DASH_STAMINA_COST = 4
@export var DASH_DECAY = 0.9


### ------------ CONSTANTS ------------ ###

# Attack Related



### ------------ FUNCTIONS ------------ ###

# Attack Related
func recoil(amount: float):
	var backward = -Vector2.RIGHT.rotated(shootingPoint.global_rotation)
	recoil_velocity = backward * amount
	is_recoiling = true

# Life Cycle / Regulatory
func _ready():
	super()
	### --- NAV2D AVOIDANCE --- ### 
	nav2d.avoidance_enabled = avoidance_enabled 
	nav2d.radius = radius # How much space to keep between neighbhors
	nav2d.max_speed = speed # How fast should I make way for neighbors
	nav2d.neighbor_distance = neighbor_distance # How far to scan for neighbors
	nav2d.max_neighbors = max_neighbors # Max number of neighbors to consider
	nav2d.time_horizon_agents = time # Time to predict collisions with agents
	can_fire = true

func _physics_process(delta: float) -> void:
	super(delta)
	
	if is_dashing:
		return
	
	if is_recoiling:
		velocity = recoil_velocity
		move_and_slide()
		recoil_velocity *= recoil_decay  # decay factor
		if recoil_velocity.length() < 20:
			is_recoiling = false

# Signal Based
func _on_navigation_agent_2d_velocity_computed(safe_velocity: Vector2) -> void:
	if is_dashing:
		move_and_slide()
		return
	if ((is_actionable and not firing) or (is_actionable and mobile)):
		velocity = safe_velocity
		move_and_slide()
