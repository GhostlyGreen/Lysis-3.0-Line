class_name Movement_Control
extends Node

@onready var boss = $"../.."
@onready var sustain = $"../AttackControl/SustainLaser"
@onready var sweep = $"../AttackControl/SweepLaser"

@export var base_speed_multiplier = 1.0
@export var debuff_speed_multiplier = 1.0

var navigation_velocity := Vector2.ZERO
var dash_velocity := Vector2.ZERO
var recoil_velocity := Vector2.ZERO



var movement_locked = false

var sweep_rotation = 0
var sustain_rotation = 0
var navigation_rotation = 0

var rotation_set = false
var rotation_amount = 0

var rotation_locked = false

var has_rotation_output = false

func movement_calculator(_delta) -> Vector2:
	var final = Vector2.ZERO
	
	if movement_locked:
		return Vector2.ZERO
	
	final += recoil_velocity
	final += dash_velocity
	final += (navigation_velocity * base_speed_multiplier)
	
	final *= debuff_speed_multiplier
	
	recoil_velocity = recoil_velocity.lerp(Vector2.ZERO, 0.1)
	dash_velocity = dash_velocity.lerp(Vector2.ZERO, 0.2)
	return final

func rotation_calculator(delta) -> float:
	has_rotation_output = false
	var rotation = 0.0
	
	
	if rotation_locked:
		return rotation_amount
	
	if rotation_set:
		return rotation_amount
	
	if sweep.firing == true:
		rotation += sweep_rotation * delta
		has_rotation_output = true
	if sustain.firing == true:
		rotation += sustain_rotation * delta
		has_rotation_output = true
	
	return rotation
#NOTE This may not work properly
