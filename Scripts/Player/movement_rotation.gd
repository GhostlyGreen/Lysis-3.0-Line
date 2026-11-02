extends movement_and_rotation

@onready var sprite = %Sprite
@onready var hitbox = %Hitbox
@onready var ghost_timer = $GhostTime
@onready var Camera = $"../../Visuals/Camera2D"

func player_movement(delta):
	var direction = Input.get_vector("move_left","move_right","move_up","move_down") # Gets velocity vector

	if direction != Vector2.ZERO:
		sprite.rotation = direction.angle() + (3.14/2) # align the sprite
		# Dash Logic
	if Input.is_action_just_pressed("Shift"):         # Calls dash function
		start_dash()

	if stats.is_dashing:
		stats                .dash_time_elapsed   += delta
		var decay_rate                             = 0.95 
		var end_threshold                          = stats.speed + 400
		stats                .dash_velocity       *= decay_rate
		navigation_velocity                        = direction * stats.dash_velocity
		
		if stats.dash_velocity < end_threshold or stats.dash_time_elapsed > stats.dash_duration:

			stats            .is_dashing = false
			hitbox           .disabled = false
			ghost_timer      .stop()

	else: 

		navigation_velocity = direction * stats.speed # applies movement
		sprite.play("Moving")
		if direction == Vector2.ZERO and sprite.animation != "Idle":
			sprite.play("Idle")

	if stats.is_dashing and stats.miotic: 
		
		stats                .dash_time_elapsed   += delta                             # Updates dash time elapsed
		stats                .dash_velocity       *= 0.95                              # Exponentially decreases dash velocity
		navigation_velocity                        = direction * stats.dash_velocity   # applies dash movement
		
		if (stats.dash_velocity < (stats.speed + 400) or stats.dash_time_elapsed > stats.dash_duration) and stats.miotic:
			stats    .is_dashing = false
			hitbox   .disabled   = false
#func follow_movement(_delta):
	#if follow_target == null:
		#return
	
	
	#var to_target                        = follow_target.global_position - global_position
	#var distance                         = to_target.length()
	#var follow_distance                  = 120.0
	
	#if distance                          > follow_distance:
		#var dir                          = to_target.normalized()
		#if chase == true:
		#velocity                         = dir * speed * 0.9
		#Sprite                           .play("Moving")                                            # This is Bad, dont do this
	#else:
		#velocity                         = Vector2.ZERO
		#Sprite                           .play("Idle")
	#if to_target                        != Vector2.ZERO:
		#Sprite.rotation                  = to_target.angle() + PI/2
	
	#if GameManager.mark_target          != null:
		#AutonM2()
		#AutonM1()

func start_dash():
	if stats.stamina             > 0:                                              #  Can you dash?
		Engine.time_scale        = 0.05
		await get_tree()         .create_timer(0.05, true, false, true).timeout
		Engine.time_scale        = 1.0

		stats.is_dashing         = true                                            # Regulatory var -> true
		ghost_timer              .start()
		stats.stamina           -= 1                                               # Reduce Stamina
		stats.shiftOut           .emit()
		stats.stamina_changed    .emit()                                           # Stamina has changed
		stats.dash_velocity      = stats.dash_speed                                # Sets the dash variable speed to the initial speed
		stats.dash_time_elapsed  = 0.0                                             # Reset dash time
		#DashSFX.pitch_scale     = randf_range(0.85,1.15)
		#DashSFX                 .play()
		#DashStartVFX.emitting   = true

		var tween                = create_tween()
		tween                    .set_trans(Tween.TRANS_BOUNCE)
		tween                    .set_ease(Tween.EASE_OUT)

		var tween2               = create_tween()
		tween2                   .set_trans(Tween.TRANS_BACK)
		tween2                   .set_ease(Tween.EASE_OUT)
		



		scale                    = Vector2(1.5,0.75)
		tween                    .tween_property(self, "scale", Vector2(1.0,1.0), 1.0)

		Camera                   .zoom = Vector2(0.65,0.65)
		tween2                   .tween_property(Camera, "zoom", Vector2(0.75,0.75), 1.0)
