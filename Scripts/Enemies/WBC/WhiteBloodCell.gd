extends Enemy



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

var dash_time_elapsed = 0.0
var dash_duration = 1.5 #0.2 




func _physics_process(delta: float) -> void:
	velocity = movement.movement_calculator(delta)
	move_and_slide()
