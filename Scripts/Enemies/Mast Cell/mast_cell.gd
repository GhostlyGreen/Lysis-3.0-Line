extends Ranged_Enemy

#region HITBOXES
@onready var firing_hitbox = $Hitboxes/FiringHitbox/CollisionShape2D
@onready var hitbox_script = $Hitboxes/Hitbox
@onready var M2laser = $Hitboxes/ShootingPoint/M2Laser
@onready var M2indicator = $Hitboxes/ShootingPoint/LaserIndicator


#endregion
#region LOGIC
@onready var attack_reset = $Logic/AttackReset
#endregion
#region VISUALS
@onready var dash_indicator = $"Hitboxes/ShootingPoint/Dash Indicator"
#endregion
#region AUDIO
@onready var indicator = $Audio/MastIndicator
@onready var dash_indicatorfx = $Audio/DashIndicator
@onready var dashfx = $Audio/Dash
@onready var laser = $Audio/Laser
#endregion

### ------------ VARIABLES ------------ ###

#NOTE test state logic for M1/M2

var direction = Vector2.ZERO
var preparing_dash = false
# --- Ranged State Logic --- # 

enum AnimationStates {IDLE, OPEN, CLOSE, INDICATE, DASH, COOLDOWN, CHARGE}
var animation_state: AnimationStates = AnimationStates.IDLE 
enum FireState {}

signal step 
signal indicator_step

var dash_count = 0
var open = false
var warming_up = false
var laser_warmup = 3.0
var locked = false
var dash_start_position = Vector2.ZERO
var stop = false
var dash_target = Vector2.ZERO


### ------------ FUNCTIONS ------------ ###

# --- Attacks --- #

func start_dash():
	if preparing_dash:
		return

	nav2d.set_velocity(Vector2.ZERO)
	animation_state = AnimationStates.IDLE
	dash_count += 1
	
	animation_state = AnimationStates.INDICATE
	dash_start_position = global_position
	dash_target = target.global_position
	direction = (dash_target - dash_start_position).normalized()
	sprite.rotation = direction.angle()
	shootingPoint.look_at(dash_target)
	
	await indicator_step
	animation_state = AnimationStates.DASH
	preparing_dash = false
	is_dashing = true
	
	dash_velocity = dash_speed # Sets the dash varsiable speed to the initial speeda
	dash_time_elapsed = 0.0 # Reset dash time


func update_dash(delta):
	if dashfx.playing == false:
		dashfx.pitch_scale = randf_range(0.95,1.05)
		dashfx.play()
	hitbox_script.contact_damage = 40
	dash_time_elapsed += delta
	dash_velocity *= DASH_DECAY
	velocity = direction * dash_velocity
	if dash_velocity < (speed + 400) or dash_time_elapsed > dash_duration: # terminates dash
		is_dashing = false
		animation_state = AnimationStates.IDLE
		
		if dash_count < 3:
			start_dash()
		
		else:
			dash_count = 0
			attack_mode = AttackModes.IDLE
			animation_state = AnimationStates.IDLE
			attack_reset.start()
			hitbox_script.contact_damage = 0

func M1(_delta): # Melees
	stamina -= 3
	if dash_count == 0 and is_dashing == false:
		start_dash()

func M2_open():
	M2indicator.is_casting = true
	indicator.play()
	warming_up = true
	speed /= 2
	await get_tree().create_timer(laser_warmup).timeout
	animation_state = AnimationStates.OPEN
	locked = true

func M2(): # Ranged
	laser.pitch_scale = randf_range(0.95,1.05)
	laser.play()
	M2indicator.is_casting = false
	M2laser.is_casting = true
	stop = true
	recoil(1500)
	await get_tree().create_timer(0.25).timeout
	
	M2laser.is_casting = false
	warming_up = false
	locked = false
	stamina -= 4
	attack_reset.start()
	attack_mode = AttackModes.IDLE
	animation_state = AnimationStates.CLOSE
	speed *= 2
	stop = false

func attack_select():
	if distance_to_target < 1250 and distance_to_target > 750:
		attack_mode = AttackModes.RANGED
	elif distance_to_target < 750:
		if randf() > 0.75:
			attack_mode = AttackModes.RANGED
		else:
			attack_mode = AttackModes.MELEE

# --- Life Cycle --- #

func _ready():
	super()
	animation_state = AnimationStates.IDLE
	dash_indicator.frame = 0
	$Hitboxes/ShootingPoint/M2Laser/Line2D.self_modulate = Color("c562d9") * 2
	$Hitboxes/ShootingPoint/LaserIndicator/Line2D.self_modulate = Color("b57300") * 1.6


func _physics_process(delta: float) -> void:
	super(delta)
	match animation_state:
		AnimationStates.IDLE:
			if sprite.animation != "Idle - PLACEHOLDER":
				sprite.play("Idle - PLACEHOLDER")
		AnimationStates.OPEN:
			if sprite.animation != "Open":
				sprite.play("Open")
				hitbox.disabled = true
				firing_hitbox.disabled = false
		AnimationStates.CLOSE:
			if sprite.animation != "Close":
				sprite.play("Close")
				hitbox.disabled = false
				firing_hitbox.disabled = true
		AnimationStates.INDICATE:
			dash_indicator.visible = true
			dash_indicator.play("default")
			if sprite.animation != "Idle - PLACEHOLDER":
				sprite.play("Idle - PLACEHOLDER")
		AnimationStates.DASH:
			dash_indicator.visible = false
			dash_indicator.pause()
			if sprite.animation != "Dash":
				sprite.play("Dash")
	
	if not locked and animation_state != AnimationStates.INDICATE and animation_state != AnimationStates.DASH and target != null:
		sprite.rotation = get_angle_to(target.global_position) #BUG This doesnt target nearest ally for some reason - troubleshoot
		shootingPoint.look_at(target.global_position)
	
	if is_dashing == true:
		update_dash(delta)
		move_and_slide()
		return
	
	if can_attack == true:
		attack_select()
	
	match attack_mode:
		AttackModes.RANGED:
			if can_attack and not warming_up:
				M2_open()
				can_attack = false
		AttackModes.MELEE:
			if dash_count == 0 and can_attack:
				M1(delta)
				can_attack = false
	
	if animation_state == AnimationStates.INDICATE or stop == true:
		return
	var axis = (nav2d.get_next_path_position() - global_position).normalized()
	var intended_velocity = axis * speed
	nav2d.target_position = target.global_position
	nav2d.set_velocity(intended_velocity)



func _on_animated_sprite_2d_animation_finished() -> void:
	step.emit()
	match sprite.animation:
		"Open":
			M2()
		"Close":
			animation_state = AnimationStates.IDLE


func _on_attack_reset_timeout() -> void:
	can_attack = true


func _on_dash_indicator_animation_finished() -> void:
	indicator_step.emit()


func _on_dash_indicator_frame_changed() -> void:
	if dash_indicator.visible == true:
		dash_indicatorfx.play()
