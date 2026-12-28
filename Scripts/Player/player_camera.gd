extends Marker2D

@export var movement: Node2D
@export var player  : CharacterBody2D
@export var stats   : Node

@export var camera  : Camera2D

@export_category("Camera Settings")
@export var mouse_influence    : float = 0.35
@export var velocity_influence : float = 0.2

var offset_smoothing           : float  = 4.0
var last_offset                : Vector2

const CAMERA_FOLLOW_SPEED      : float  = 2.0

func find_camera_position(_delta) -> Vector2:

	var player_position = movement.global_position

	# Mouse influence
	var mouse_position = get_global_mouse_position()
	var aim_offset = (mouse_position - player_position) * mouse_influence

	# Movement influence
	var velocity                 = player.get_real_velocity()
	var velocity_offset : Vector2
	
	if stats.is_dashing == false:
		velocity_offset = velocity * velocity_influence
		last_offset     = velocity * velocity_influence
	else:
		velocity_offset = last_offset / 2
	
	return player_position + aim_offset + velocity_offset

func _physics_process(delta: float) -> void:
	var target = find_camera_position(delta)
	global_position = global_position.lerp(target, 1.0 - exp(-offset_smoothing * delta))
