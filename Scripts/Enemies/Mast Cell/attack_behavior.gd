extends Node2D

@onready var controller = %Controllers
@onready var stats = %Stats
@onready var movement = %Movement_Rotation
@onready var animation = %Animation
@onready var audioplayer = %Audio
@onready var animationPlayer = %Animation1

@onready var hitbox_script = $"../../Combat/Hitboxes/Hitbox"

@onready var dash_indicator = $"../../Combat/Hitboxes/ShootingPoint/Dash Indicator"
@onready var M2indicator = $"../../Combat/Hitboxes/ShootingPoint/LaserIndicator"

@onready var shootingPoint = %ShootingPoint

@onready var M2laser = %M2Laser


### -------------------------- BEHAVIOR -------------------------- ###

func attack_select():
	if controller.distance_to_target < 1250 and controller.distance_to_target > 750 and stats.Rstamina >= 4:
		stats.attack_mode = stats.AttackModes.RANGED
	elif controller.distance_to_target < 750:
		if randf() > 0.75:
			stats.attack_mode = stats.AttackModes.RANGED
		else:
			stats.attack_mode = stats.AttackModes.MELEE

### -------------------------- ATTACKS -------------------------- ###

func start_dash():
	if stats.preparing_dash:
		return

	movement.nav2d.set_velocity(Vector2.ZERO)
	animation.animation_state = animation.AnimationStates.IDLE
	stats.dash_count += 1
	
	animation.animation_state = animation.AnimationStates.INDICATE
	stats.dash_start_position = global_position
	stats.dash_target = controller.target.global_position
	stats.direction = (stats.dash_target - stats.dash_start_position).normalized()
	animation.sprite.rotation = get_angle_to(stats.dash_target)
	shootingPoint.look_at(stats.dash_target)
	movement.rotation_locked = true
	movement.movement_locked = true
	
	await animation.indicator_step
	animation.animation_state = animation.AnimationStates.DASH
	stats.preparing_dash = false
	stats.is_dashing = true
	
	movement.movement_locked = false
	stats.dash_velocity = stats.dash_speed # Sets the dash varsiable speed to the initial speed
	stats.dash_time_elapsed = 0.0 # Reset dash time

func update_dash(delta):
	if audioplayer.dash.playing == false:
		audioplayer.play_sound(audioplayer.dash)
	hitbox_script.contact_damage = 40
	stats.dash_time_elapsed += delta
	stats.dash_velocity *= stats.DASH_DECAY
	movement.dash_velocity = stats.direction * stats.dash_velocity
	if stats.dash_velocity < (stats.speed + 400) or stats.dash_time_elapsed > stats.dash_duration: # terminates dash
		stats.is_dashing = false
		animation.animation_state = animation.AnimationStates.IDLE
		movement.rotation_locked = false
		if stats.dash_count < 3:
			start_dash()
		
		else:
			stats.dash_count = 0
			stats.attack_mode = stats.AttackModes.IDLE
			animation.animation_state = animation.AnimationStates.IDLE
			stats.attack_reset()
			hitbox_script.contact_damage = 0

func M1(_delta): # Melees
	stats.spend_Mstamina(3)
	if stats.dash_count == 0 and stats.is_dashing == false:
		start_dash()

func M2_open():
	M2indicator.is_casting = true
	audioplayer.play_raw_sound(audioplayer.indicator) # audio
	stats.warming_up = true
	stats.speed /= 2
	await get_tree().create_timer(stats.laser_warmup).timeout
	animation.animation_state = animation.AnimationStates.OPEN
	movement.rotation_locked = true ### NOTE CONNECT THIS TO THE SPRITE ROTATION
	#await animation.step 
	#M2()

func M2(): # Ranged
	audioplayer.play_sound(audioplayer.laser)
	M2indicator.is_casting = false
	M2laser.is_casting = true
	movement.movement_locked = true
	movement.recoil(1500)
	animation.animation_state = animation.AnimationStates.CLOSE
	
func M2_reset():
	M2laser.is_casting = false
	stats.warming_up = false
	movement.rotation_locked = false
	stats.spend_Rstamina(4)
	stats.attack_mode = stats.AttackModes.IDLE
	animation.animation_state = animation.AnimationStates.CLOSE
	
	stats.speed *= 2
	movement.movement_locked = false
	stats.attack_reset()

### -------------------------- DELTA -------------------------- ###
func _physics_process(delta: float) -> void:
	if stats.can_attack == true:
		attack_select()
	
	if stats.is_dashing == true:
		update_dash(delta)
	
	
	
	match stats.attack_mode:
		stats.AttackModes.RANGED:
			if stats.can_attack and not stats.warming_up:
				M2_open()
				stats.can_attack = false
		stats.AttackModes.MELEE:
			if stats.dash_count == 0 and stats.can_attack:
				M1(delta)
				stats.can_attack = false
