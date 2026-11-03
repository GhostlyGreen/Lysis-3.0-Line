# --- This script handles most aspects of the player charecter, including:
# Player Variables
# M1, M2, Shift, and R abilities
# Variable Regulation ---#
extends CharacterBody2D

#region VARIABLES # --------------------------------------------------------------------------------
#region HITBOXES
@onready var Hitbox = $Hitboxes/Hitbox/Colision
#endregion
#region LOGIC
@onready var stamina_regen = $Logic/StaminaRegen
@onready var M2_Cooldown = $Logic/M2Cooldown
@onready var R_Cooldown = $Logic/RCooldown
@onready var mitosisCooldown = $Logic/MitosisCooldown
@onready var decayTick = $Logic/DecayTick
@onready var mioticDebuff = $Logic/MioticDebuff
@onready var ghostTimer = $Logic/GhostTime

@onready var Nav2d = $Logic/NavigationAgent2D
#endregion

#region VISUALS
@onready var Sprite = $Visuals/Sprite
@onready var healthbar = $Visuals/PlayerHealthbar
@onready var DashStartVFX = $Visuals/Sprite/DashStartVFX
@onready var Camera = $Visuals/Camera2D
#endregion

#region AUDIO
@onready var DashSFX = $Audio/Dash
@onready var M1SFX = $Audio/M1
@onready var M2SFX = $Audio/M2
@onready var RSFX = $Audio/Rrelease
#endregion
 
const GhostScene = preload("res://Scenes/ghost.tscn")

#region PLAYER VARIABLES
@export_category("Player Variables")
@export var base_speed = 600.0
var speed = base_speed 
@export var R_health_max = 100.0
var health_max = R_health_max
var _health = 100.0
@export var health := 100.0:
	get: return _health
	set(value):
		_health = clamp(value, 0, health_max)
@export var M2_Charges_max: int = 1

var _M2_Charges: int = 1

@export var M2_Charges: int:
	get:
		return _M2_Charges
	set(value):
		_M2_Charges = clamp(value, 0, M2_Charges_max)
@export var R_Charges_max = 1
@export var R_Charges = 1:
	get: return R_Charges
	set(value):
		R_Charges = clamp(value, 0, R_Charges_max)
@export var Mitosis_Charges_max = 1
@export var Mitosis_Charges = 1:
	get: return Mitosis_Charges
	set(value):
		Mitosis_Charges = clamp(value, 0, Mitosis_Charges_max)


@export_category("Dash Variables")
@export var dash_speed = 8000.0 # Dash initial speed
@export var dash_duration = 0.3 # Dash Duration
@export var stamina = 1:
	get: return stamina
	set(value):
		stamina = clamp(value, 0, stamina_max)
@export var stamina_max = 1 # Max number of dashes

var can_take_damage = true
var I_Time = 0.5
var Iignore = false

var dash_velocity = 0.0 # Dash variable speed (constantly updated)
var is_dashing = false # Regulatory variable for dashes
var dash_time_elapsed = 0.0 # updates dash progress

# Mitosis Variables


var autonM2_CD: float = 2.0
var decay = false
var miotic = false
var chase = true
var clone = false

# Attack Variables
var can_attack = true # Regulatory attack cooldown variable
var attack_cooldown = 0.2
# signal -------------------------
signal stamina_changed
signal cleaved



@onready var control = %Controllers

#endregion
#endregion -----------------------------------------------------------------------------------------

#@onready var badge_healthbar = $Visuals/CanvasLayer/PlayerHealthbar/Panel/OuterMargin/StatusHealthSkill/Healthbar
#@onready var badge = $Visuals/CanvasLayer
#@onready var Animations = $Visuals/Animations

@onready var stats    = %Stats
@onready var M1       = %M1
@onready var M2       = %M2
@onready var movement = %MovementRotation
@onready var R        = %R
@onready var M        = %M

#region FUNCTIONS #---------------------------------------------------------------------------------

# LIFE CYCLE ---------------------------------------




func _ready():
	#healthbar.init_health(health)
	#badge_healthbar.init_health(health)
	add_to_group("Ally")
	health = health_max
	collision_layer = 8




func run_i_time():
	set_deferred("Colision.disabled", true)
	can_take_damage = false
	#Animations.play("IFrames")
	await get_tree().create_timer(I_Time).timeout
	set_deferred("Colision.disabled", false)
	can_take_damage = true
	#Animations.play("RESET")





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

func cleave(amount):
	health_max = (R_health_max/amount)
	health = min(health, health_max)
	healthbar.health = health  
	#badge_healthbar.health = health
	cleaved.emit(amount)  
# ATTACKS -----------------------------------------

func instance_ghost():
	var ghost = GhostScene.instantiate()
	
	get_tree().current_scene.add_child(ghost)
	ghost.global_rotation = Sprite.global_rotation
	ghost.global_position = Sprite.global_position








# PHYSICS ---------------------------------------

func _physics_process(delta: float) -> void:

	# animations
	
	
	# Stamina Logic
	if stamina < stamina_max and stamina_regen.is_stopped() == true: # if stamina is below max and timer hasnt already started
		stamina_regen.start() # start regen timer
	
	
	
	# Mitosis Logic
	if Input.is_action_just_pressed("Mitosis") and stats.can_attack and stats.M_charges > 0 and control.control_mode == control.ControlMode.PLAYER: # Pressed Q and meets conditions
		M.Mitosis()
		stats.spend_M_charges(1)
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
	
	
	move_and_slide() # calculates movement and physics interaction 
#	healthbar.health = health
	#badge_healthbar.health = health
	
	if decay == true:
		if decayTick.is_stopped():
			decayTick.start()
		R_Charges_max = 0
		R_Charges = 0
		Mitosis_Charges_max = 0
		Mitosis_Charges = 0
	
		
		#if health <= 0:
			#if miotic or decay:
				#queue_free()
			#else:
				#pass
 
# REGULATORY -------------------------------------

func _on_stamina_regen_timeout() -> void:
	stamina += 1 # increase stamina
	stamina_changed.emit()
	if stamina >= stamina_max:
		stamina_regen.stop() # stop if stamina is at max
func _on_m_2_cooldown_timeout() -> void:
	M2_Charges += 1 # increase M2
	if M2_Charges >= M2_Charges_max:
		M2_Cooldown.stop() # stop if M2 is at max
func _on_r_cooldown_timeout() -> void:
	R_Charges += 1 # increase R
	if R_Charges >= R_Charges_max:
		R_Cooldown.stop() # stop if R is at max
func _on_mitosis_cooldown_timeout() -> void:
	Mitosis_Charges += 1 # increase M
	if Mitosis_Charges >= Mitosis_Charges_max:
		mitosisCooldown.stop() # stop if M is at max
func _on_decay_tick_timeout() -> void:
	stats.take_damage(health_max * (0.067/8)) 
func _on_miotic_debuff_timeout() -> void:
	health_max = R_health_max
	stats.take_damage(-1 * (R_health_max/2))
func _on_area_2d_area_entered(_area: Area2D) -> void:
	chase = false
func _on_area_2d_area_exited(_area: Area2D) -> void:
	chase = true
#endregion -----------------------------------------------------------------------------------------


func _on_ghost_time_timeout() -> void:
	instance_ghost()
