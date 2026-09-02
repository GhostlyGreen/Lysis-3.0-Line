extends Enemy

##### ---------------- NOTE You were working on attacks when you left off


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


# --- Ranged State Logic --- # 



signal step 
signal indicator_step




### ------------ FUNCTIONS ------------ ###
# --- Life Cycle --- #

func _ready():
	super()
	#animation_state = AnimationStates.IDLE
	#dash_indicator.frame = 0
	#$Hitboxes/ShootingPoint/M2Laser/Line2D.self_modulate = Color("c562d9") * 2
	#$Hitboxes/ShootingPoint/LaserIndicator/Line2D.self_modulate = Color("b57300") * 1.6


func _physics_process(delta: float) -> void:
	#match animation_state:
		#AnimationStates.IDLE:
			#if sprite.animation != "Idle - PLACEHOLDER":
				#sprite.play("Idle - PLACEHOLDER")
		#AnimationStates.OPEN:
			#if sprite.animation != "Open":
				#sprite.play("Open")
				#hitbox.disabled = true
				#firing_hitbox.disabled = false
		#AnimationStates.CLOSE:
			#if sprite.animation != "Close":
				#sprite.play("Close")
				#hitbox.disabled = false
				#firing_hitbox.disabled = true
		#AnimationStates.INDICATE:
			#dash_indicator.visible = true
			#dash_indicator.play("default")
			#if sprite.animation != "Idle - PLACEHOLDER":
				#sprite.play("Idle - PLACEHOLDER")
		#AnimationStates.DASH:
			#dash_indicator.visible = false
			#dash_indicator.pause()
			#if sprite.animation != "Dash":
				#sprite.play("Dash")
	
	#if not locked and animation_state != AnimationStates.INDICATE and animation_state != AnimationStates.DASH and target != null:
		#sprite.rotation = get_angle_to(target.global_position) #BUG This doesnt target nearest ally for some reason - troubleshoot
		#shootingPoint.look_at(target.global_position)
	

	

	
	#if animation_state == AnimationStates.INDICATE or stop == true:
		#return
	velocity = movement.movement_calculator(delta)
	move_and_slide()



#func _on_animated_sprite_2d_animation_finished() -> void:
	#step.emit()
	#match sprite.animation:
		#"Open":
			#M2()
		#"Close":
			#animation_state = AnimationStates.IDLE
#
#
#func _on_attack_reset_timeout() -> void:
	#can_attack = true



func _on_dash_indicator_animation_finished() -> void:
	indicator_step.emit()


func _on_dash_indicator_frame_changed() -> void:
	if dash_indicator.visible == true:
		dash_indicatorfx.play()
