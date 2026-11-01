extends Node

#region ------------------------------ MOVEMENT VARIABLES ---------------------------------- ###


# --- Scaling: Base

var base_speed         := 600.0
var base_dash_speed    := 8000.0   # Initial speed for dash
var dash_velocity      := 0.0      # Regulatory speed for dash
var base_dash_duration := 0.3 

# --- Scaling: Scalars

var speed_multiplier         : float   = 1
var speed_additive           : float   = 0
 
var dash_multiplier          : float   = 1
var dash_additive            : float   = 0

var dash_duration_multiplier : float   = 1
var dash_duration_additive   : float   = 0

var speed         : float:
	get: 
		return (base_speed * speed_multiplier) + speed_additive
var dash_speed    : float:
	get:
		return (base_dash_speed * dash_multiplier) + dash_additive
var dash_duration : float:
	get:
		return (base_dash_duration * dash_duration_multiplier) + dash_duration_additive

# --- regulation

var is_dashing        : bool   = false 
var dash_time_elapsed : float  = 0.0 
#endregion
#region ------------------------------ HEALTH VARIABLES ------------------------------------ ###


# --- Scaling: Base

var base_max_health         : float = 100
var base_health_regen       : float = 1.0

# --- Scaling: Scalars

var health_multiplier       : float   = 1

var health_additive         : float   = 0
var health_regen_multiplier : float   = 1
var health_regen_additive   : float   = 0

var health       : float = 100:
	set(value):
		health = clampf(value, 0.0, max_health)
var max_health   : float:
	get:
		return (base_max_health * health_multiplier) + health_additive
var health_regen : float:
	get:
		return (base_health_regen * health_regen_multiplier) + health_regen_additive
#endregion 
#region ------------------------------ STAMINA VARIABLES ----------------------------------- ###


# --- Scaling: Base
var base_attack_cooldown   : float = 0.2
var can_attack             : bool  = true

var M2_charges             : int   = 1
var base_M2_charges_max    : int   = 1

var stamina                : int   = 1
var base_stamina_max       : int   = 1

var R_charges              : int   = 1
var base_R_charges_max     : int   = 1

var M_charges              : int   = 1
var base_M_charges_max     : int   = 1

# --- Scaling: Scalars

var base_attack_cooldown_multiplier : float = 1.0

var M2_charges_additive             : int = 0
var R_charges_additive              : int = 0
var stamina_additive                : int = 0

var attack_cooldown : float:
	get:
		return base_attack_cooldown * base_attack_cooldown_multiplier
var M2_charges_max  : int  :
	get:
		return base_M2_charges_max + M2_charges_additive
var stamina_max     : int  :
	get:
		return (base_stamina_max + stamina_additive)
var r_charges_max   : int  :
	get:
		return (base_R_charges_max + R_charges_additive)
var M_charges_max   : int  :
	get:
		return (base_M_charges_max + M2_charges_additive)
#endregion
#region ------------------------------ LIFE CYCLE VARIABLES -------------------------------- ###
var I_Time  = 0.5
var Iignore = false

enum ControlMode { PLAYER, FOLLOW }
var control_mode  : ControlMode     = ControlMode.PLAYER
var follow_target : CharacterBody2D

var decay  = false
var miotic = false
var chase  = true
var clone  = false
#endregion
#region ------------------------------ SIGNALS --------------------------------------------- ###
signal stamina_changed
signal cleaved
#endregion


##region PLAYER VARIABLES
#@export_category("Player Variables")


#@export var R_health_max = 100.0
#var health_max = R_health_max
#var _health = 100.0
#@export var health := 100.0:
	#get: return _health
	#set(value):
		#_health = clamp(value, 0, health_max)
#@export var M2_Charges_max: int = 1
#
#var _M2_Charges: int = 1
#
#@export var M2_Charges: int:
	#get:
		#return _M2_Charges
	#set(value):
		#_M2_Charges = clamp(value, 0, M2_Charges_max)
#@export var R_Charges_max = 1
#@export var R_Charges = 1:
	#get: return R_Charges
	#set(value):
		#R_Charges = clamp(value, 0, R_Charges_max)
#@export var Mitosis_Charges_max = 1
#@export var Mitosis_Charges = 1:
	#get: return Mitosis_Charges
	#set(value):
		#Mitosis_Charges = clamp(value, 0, Mitosis_Charges_max)
#
#
#@export_category("Dash Variables")


#@export var stamina = 1:
	#get: return stamina
	#set(value):
		#stamina = clamp(value, 0, stamina_max)
