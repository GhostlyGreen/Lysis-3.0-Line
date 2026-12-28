extends CharacterBody2D

@onready var Camera: Camera2D = %CameraMarker.camera



#@onready var badge_healthbar = $Visuals/CanvasLayer/PlayerHealthbar/Panel/OuterMargin/StatusHealthSkill/Healthbar
#@onready var badge = $Visuals/CanvasLayer
#@onready var Animations = $Visuals/Animations

@onready var control  = %Controllers
@onready var stats    = %Stats
@onready var M1       = %M1
@onready var M2       = %M2
@onready var movement = %MovementRotation
@onready var R        = %R
@onready var M        = %M

@onready var hitbox   = $Combat/Hitboxes/Hitbox/Colision



func _ready():
	#healthbar.init_health(health)
	#badge_healthbar.init_health(health)
	add_to_group("Ally")
	collision_layer = 8




#func run_i_time():
	#set_deferred("Colision.disabled", true)
	#can_take_damage = false
	##Animations.play("IFrames")
	#await get_tree().create_timer(I_Time).timeout
	#set_deferred("Colision.disabled", false)
	#can_take_damage = true
	##Animations.play("RESET")





#func take_damage(amount, ignore_iframes:= false): # Take damage methodw
	#if amount == null:
		#return
	#
	#if (can_take_damage == true or clone):
		#health -= amount
		#healthbar.health = health
		##badge_healthbar.health = health
		#if amount > 0 and not ignore_iframes:
			#run_i_time()

func _physics_process(delta: float) -> void:

	if Input.is_action_just_pressed("Mitosis") and stats.can_attack and stats.M_charges > 0 and control.control_mode == control.ControlMode.PLAYER: # Pressed Q and meets conditions
		M.Mitosis()

	# R Logic
	if Input.is_action_just_pressed("R") and stats.can_attack and stats.R_charges > 0 and control.control_mode == control.ControlMode.PLAYER: # Pressed R and meets conditions
		R.R()
		stats.spend_R_charges(1)
	# M2 Logic
	if Input.is_action_pressed("Mouse2") and stats.can_attack and stats.M2_charges > 0 and control.control_mode == control.ControlMode.PLAYER: # Pressed M2 and meets conditions
		M2.M2()
		stats.spend_M2_charges(1)
	# M1 Logic
	if Input.is_action_pressed("Mouse1") and stats.can_attack and control.control_mode == control.ControlMode.PLAYER: # Pressed M1 and meets conditions
		M1.M1()
	
	velocity = movement.movement_calculator(delta)
	
	move_and_slide() 
#	healthbar.health = health
	#badge_healthbar.health = health
