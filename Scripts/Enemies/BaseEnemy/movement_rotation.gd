class_name movement_and_rotation
extends Node2D

@onready var control = %Controllers
@onready var stats = %Stats
@onready var nav2d = $NavigationAgent2D
@onready var shootingPoint = %ShootingPoint
@export var base_speed_multiplier = 1.0
@export var debuff_speed_multiplier = 1.0
@export var recoil_multiplier = 1.0
@export_category("Nav2D Setup")
@export var avoidance_enabled:= true
@export var radius := 75.0
@export var neighbor_distance:= 500
@export var max_neighbors := 10
@export var time_horizon_agents := 1.0

@export_category("Ranged Specific")
@export var recoil_decay = 0.95

var navigation_velocity := Vector2.ZERO
var recoil_velocity := Vector2.ZERO
var dash_velocity := Vector2.ZERO
var Aux3_velocity := Vector2.ZERO
var Aux4_velocity := Vector2.ZERO
var Aux5_velocity := Vector2.ZERO


var movement_locked = false
var rotation_set = false
var rotation_amount = 0
var is_recoiling = false

var rotation_locked = false

var has_rotation_output = false


func _ready():
	nav2d.avoidance_enabled = avoidance_enabled
	nav2d.radius = radius
	nav2d.neighbor_distance = neighbor_distance
	nav2d.max_neighbors = max_neighbors
	nav2d.time_horizon_agents = time_horizon_agents
	nav2d.max_speed = stats.speed


func recoil(amount: float):
	var backward = -Vector2.RIGHT.rotated(shootingPoint.global_rotation)
	recoil_velocity = backward * amount
	is_recoiling = true


func movement_calculator(delta) -> Vector2:
	var final = Vector2.ZERO
	
	
	final += (recoil_velocity * recoil_multiplier)
	final += Aux3_velocity
	final += Aux4_velocity
	if movement_locked:
		return final
	final += dash_velocity
	final += Aux5_velocity
	final += (navigation_velocity * base_speed_multiplier)
	
	final *= debuff_speed_multiplier
	
	recoil_velocity = recoil_velocity.lerp(Vector2.ZERO, 0.1)
	dash_velocity = dash_velocity.lerp(Vector2.ZERO, 0.2)
	return final

func rotation_calculator(_delta) -> float: ### NOTE only really used for specialty attacks
	has_rotation_output = false
	var rotation = 0.0
	
	
	if rotation_locked:
		return rotation_amount
	
	if rotation_set:
		return rotation_amount
	
	return rotation

func _physics_process(delta: float) -> void:
	if control.target != null:
		nav2d.target_position = control.target.global_position
	if is_recoiling:
		recoil_velocity *= recoil_decay  # decay factor
		if recoil_velocity.length() < 20:
			is_recoiling = false
