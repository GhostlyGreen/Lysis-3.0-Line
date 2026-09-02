extends Enemy

#region HITBOXES

#endregion

#region LOGIC

#endregion

#region VISUALS
#endregion

#region AUDIO
@onready var NkFire1 = $Audio/NkFire1
@onready var NkFire2 = $Audio/NkFire2
#endregion

#### --- LIFE CYCLE --- ###
func _physics_process(delta: float) -> void:
	velocity = movement.movement_calculator(delta)
	move_and_slide()
	#
	#
	#
	## Movement script
	#var axis = (nav2d.get_next_path_position() - global_position).normalized()
	#var intended_velocity = axis * speed
	#target = get_nearest_ally()
	#nav2d.target_position = target.global_position
	#nav2d.set_velocity(intended_velocity)
	#sprite.rotation = get_angle_to(target.global_position) # This doesnt target nearest ally for some reason - troubleshoot
	#shootingPoint.look_at(target.global_position)
	#
	#if distance_to_target <= 1200 and stamina >= 3 and can_fire:
		#can_fire = false
		#await attack()
		#stamina -= 3
	#
#
#func play_sound(sound):
	#sound.pitch_scale = randf_range(0.95,1.05)
	#sound.play()
#
#
#func _ready() -> void:
	#super()
