extends Enemy
class_name Ranged_Enemy


#@export_category("NAV2D settings")
#@export var avoidance_enabled = true
#@export var radius = 400
#@export var neighbor_distance = 500
#@export var max_neighbors = 5
#@export var time = 1.0
#
#
#### ------------ CONSTANTS ------------ ###
#
## Attack Related
#
#
#
#### ------------ FUNCTIONS ------------ ###
#
## Attack Related

#
## Life Cycle / Regulatory
#func _ready():
	#super()
	#### --- NAV2D AVOIDANCE --- ### 
	#nav2d.avoidance_enabled = avoidance_enabled 
	#nav2d.radius = radius # How much space to keep between neighbhors
	#nav2d.max_speed = speed # How fast should I make way for neighbors
	#nav2d.neighbor_distance = neighbor_distance # How far to scan for neighbors
	#nav2d.max_neighbors = max_neighbors # Max number of neighbors to consider
	#nav2d.time_horizon_agents = time # Time to predict collisions with agents
	#can_fire = true
