extends Node2D

@onready var movement = %MovementRotation
@onready var DEBUG    = $Sprite2D
@onready var camera   = %Camera2D

#region -------------- Input Signals -------------------------#
signal m2Out
signal shiftOut
signal rOut
signal MOut
#endregion
#region -------------- Miotic Control Variables --------------#
enum ControlMode { PLAYER, FOLLOW }
var control_mode: ControlMode = ControlMode.PLAYER
var follow_target: CharacterBody2D
#endregion

#region -------------- Functions -----------------------------#
func _physics_process(delta: float) -> void:
	var mouse_position  = get_global_mouse_position()
	
	var average_position = (global_position + mouse_position)/2
	
	camera.global_position = average_position
	DEBUG.global_position  = average_position
	match control_mode:
		ControlMode.PLAYER:
			movement.player_movement(delta)
		ControlMode.FOLLOW:
			movement.follow_movement(delta)
#endregion
