extends Marker2D

@onready var Player = $"../.."

func _physics_process(_delta: float) -> void:
	if Player.control_mode == Player.ControlMode.PLAYER:
		look_at(get_global_mouse_position())
	elif Player.control_mode == Player.ControlMode.FOLLOW:
		if GameManager.mark_target != null:
			look_at(GameManager.mark_target.global_position)
