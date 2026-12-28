extends Node2D

@onready var movement = %MovementRotation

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
	match control_mode:
		ControlMode.PLAYER:
			movement.player_movement(delta)
		ControlMode.FOLLOW:
			movement.follow_movement(delta)
#endregion
