extends Marker2D

@onready var control = %Controllers

func _physics_process(_delta: float) -> void:
	if control.control_mode == control.ControlMode.PLAYER:
		look_at(get_global_mouse_position())
	elif control.control_mode == control.ControlMode.FOLLOW:
		if GameManager.mark_target != null:
			look_at(GameManager.mark_target.global_position)
