extends movement_and_rotation

func player_movement(delta):
	var direction = Input.get_vector("move_left","move_right","move_up","move_down") # Gets velocity vector
	#if direction != Vector2.ZERO:
		#Sprite.rotation = direction.angle() + (3.14/2) # align the sprite
		# Dash Logic
	#if Input.is_action_just_pressed("Shift"): # Calls dash function
		#start_dash()
	if stats.is_dashing:
		stats.dash_time_elapsed += delta
		var decay_rate = 0.95 
		var end_threshold = stats.speed + 400
		stats.dash_velocity *= decay_rate
		navigation_velocity = direction * stats.dash_velocity
		if stats.dash_velocity < end_threshold or stats.dash_time_elapsed > stats.dash_duration:
			stats.is_dashing = false
			#Hitbox.disabled = false
			#ghostTimer.stop()
			
	else: 
		navigation_velocity = direction * stats.speed # applies movement
		#Sprite.play("Moving")
		#if direction == Vector2.ZERO and Sprite.animation != "Idle":
			#Sprite.play("Idle")
	if stats.is_dashing and stats.miotic: 
		stats.dash_time_elapsed += delta # Updates dash time elapsed
		stats.dash_velocity *= 0.95 # Exponentially decreases dash velocity
		navigation_velocity = direction * stats.dash_velocity # applies dash movement
		if (stats.dash_velocity < (stats.speed + 400) or stats.dash_time_elapsed > stats.dash_duration) and stats.miotic:
			stats.is_dashing = false
			#Hitbox.disabled = false
