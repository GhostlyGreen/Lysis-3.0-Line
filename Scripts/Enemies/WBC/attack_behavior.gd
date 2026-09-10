extends Node2D

@onready var stats = %Stats
@onready var controllers = %Controllers
@onready var movement = %Movement_Rotation
@onready var animation = %Animation

@onready var Audio = %Audio



@onready var hitbox = $"../../Combat/Hitbox/Hitboxshape"
@onready var dash_hitbox = $"../../Combat/DashHitbox/Dashhitboxshape"
@onready var ghost_time = $"../../Visuals/Ghost_Timer"

@onready var WBC = get_parent().get_parent()



var is_dashing = false
var dash_time_elapsed = 0.0

func start_dash():

	if controllers.target == null:
		return

	
	
	stats.spend_Mstamina(stats.DASH_STAMINA_COST)
	controllers.direction = (controllers.target.global_position - global_position).normalized()
	stats.dash_velocity = stats.dash_speed # Sets the dash variable speed to the initial speed
	dash_time_elapsed = 0.0 # Reset dash time
	animation.play_animation("DashCharge")
	animation.play_charge_particles()
	Audio.play_sound(Audio.dash_charge)
	stats.is_actionable = false # these used to be in the phys process node
	movement.movement_locked = true
	await get_tree().create_timer(0.3).timeout
	
	ghost_time.start()
	var tween = create_tween()
	tween.set_trans(Tween.TRANS_BOUNCE)
	tween.set_ease(Tween.EASE_OUT)
	
	WBC.scale = Vector2(1,0.75)
	tween.tween_property(WBC, "scale", Vector2(1.0,1.0), 1.0)
	
	movement.movement_locked = false
	is_dashing = true # Regulatory var -> true
	Audio.play_sound(Audio.dash)
	animation.show_dash_particles()

func _physics_process(delta: float) -> void:
	if (controllers.distance_to_target < stats.DASH_DETECTION_RADIUS) and (stats.Mstamina >= stats.DASH_STAMINA_COST) and is_dashing == false:
		start_dash()
	
	if is_dashing == true:
		hitbox.disabled = true
		dash_hitbox.disabled = false
		animation.play_animation("Dash")
		
		dash_time_elapsed += delta # Updates dash time elapsed
		stats.dash_velocity *= stats.DASH_DECAY # Exponentially decreases dash velocity
		movement.dash_velocity = controllers.direction * stats.dash_velocity # applies dash movement
		
		if stats.dash_velocity < (stats.speed + 400) or dash_time_elapsed > stats.dash_duration: # terminates dash
			is_dashing = false
			animation.hide_dash_particles()
			dash_hitbox.disabled = true
			movement.movement_locked = true
			ghost_time.stop()
			animation.play_animation("Cooldown")
			await get_tree().create_timer(0.25).timeout
			movement.movement_locked = false
			stats.is_actionable = true
			hitbox.disabled = false
			animation.play_animation("Idle")
