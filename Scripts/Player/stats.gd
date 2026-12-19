extends Node

#region ------------------------------ REFERENCE VARIABLES --------------------------------- ###
# ----- Stamina Related
@onready var attack_cooldown_timer = $Timers/AttackCooldown
@onready var M2_cooldown_timer     = $Timers/M2Cooldown
@onready var shift_cooldown_timer  = $Timers/ShiftCooldown
@onready var R_cooldown_timer      = $Timers/RCooldown
@onready var M_cooldown_timer      = $Timers/MCooldown
@onready var decay_timer           = $Timers/DecayTick
@onready var health_regen_timer    = $Timers/HealthRegen
@onready var Iframes_timer         = $Timers/Iframes

@onready var healthbar             = $"../Visuals/TempHealthbar"
@onready var hurt                  = $"../Visuals/Animations"
#endregion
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
		return (base_speed         * speed_multiplier)         + speed_additive
var dash_speed    : float:
	get:
		return (base_dash_speed    * dash_multiplier)          + dash_additive
var dash_duration : float:
	get:
		return (base_dash_duration * dash_duration_multiplier) + dash_duration_additive

# --- regulation

var is_dashing        : bool   = false 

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
var health_regen_ramp_up    : float   = 0

var _health      : float = 100
var health       : float = 100:
	get:
		return _health
	set(value):
		value = clampf(value, 0.0, max_health)

		if value == _health:
			return
		var difference = value - _health
		_health = value
		health_changed.emit(difference, _health)
var max_health   : float:
	get:
		return (base_max_health * health_multiplier) + health_additive
var health_regen : float:
	get:
		return (base_health_regen * health_regen_multiplier) + health_regen_additive

#regulatory
var can_take_damage : bool = true
#endregion 
#region ------------------------------ STAMINA VARIABLES ----------------------------------- ###


# --- Scaling: Base
var base_attack_cooldown   : float = 0.2
var can_attack             : bool  = true

var _M2_charges            : int   = 1
var M2_charges             : int   = 1:
	get                    :
		return _M2_charges
	set(value)             :
		value = clampi(value, 0, M2_charges_max)

		if value == _M2_charges:
			return

		var difference = value - _M2_charges
		_M2_charges    = value
		M2_charges_changed.emit(difference, _M2_charges)

var base_M2_charges_max    : int   = 1
var base_M2_CD             : float = 2.0

var _stamina               : int   = 1
var stamina                : int   = 1:
	get                    :
		return _stamina
	set(value)             :
		value = clampi(value, 0, stamina_max)

		if value == _stamina:
			return
		var difference = value - _stamina
		_stamina = value
		stamina_changed.emit(difference, _stamina)
var base_stamina_max       : int   = 1
var base_stamina_CD        : float = 2.0

var _R_charges             : int   = 1
var R_charges              : int   = 1:
	get                    :
		return _R_charges
	set(value)             :
		value = clampi(value, 0, r_charges_max)

		if value == _R_charges:
			return
		var difference  = value - _R_charges
		_R_charges = value
		R_charges_changed.emit(difference, _R_charges)
var base_R_charges_max     : int   = 1
var base_R_CD              : float = 8.0

var _M_charges             : int   = 1
var M_charges              : int   = 1:
	get                    :
		return _M_charges
	set(value)             :
		value = clampi(value, 0, M_charges_max)

		if value == _M_charges:
			return
		var difference = value - _M_charges
		_M_charges = value
		M_charges_changed.emit(difference, _M_charges)
var base_M_charges_max     : int   = 1
var base_M_CD              : float = 25.0

# --- Scaling: Scalars

var base_attack_cooldown_multiplier : float = 1.0
var M2_cooldown_multiplier          : float = 1.0
var stamina_cooldown_multiplier     : float = 1.0
var R_cooldown_multiplier           : float = 1.0
var M_cooldown_multiplier           : float = 1.0
var global_cooldown_multiplier      : float = 1.0

var M2_charges_additive             : int = 0
var R_charges_additive              : int = 0
var stamina_additive                : int = 0
var M_charges_additive              : int = 0

var attack_cooldown : float:
	get:
		return base_attack_cooldown * base_attack_cooldown_multiplier * global_cooldown_multiplier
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
		return (base_M_charges_max + M_charges_additive)

var M2_cooldown     : float:
	get:
		return base_M2_CD * M2_cooldown_multiplier * global_cooldown_multiplier
var shift_cooldown  : float:
	get:
		return base_stamina_CD * stamina_cooldown_multiplier * global_cooldown_multiplier
var R_cooldown      : float:
	get:
		return base_R_CD * R_cooldown_multiplier * global_cooldown_multiplier
var M_cooldown      : float:
	get:
		return base_M_CD * M_cooldown_multiplier * global_cooldown_multiplier

#endregion
#region ------------------------------ LIFE CYCLE VARIABLES -------------------------------- ###
var base_global_damage_multiplier : float = 1.00
var global_damage_multiplier      : float = 1.00                 #NOTE This doesnt work yet.

var m1_damage : float = 10 * global_damage_multiplier
var m2_damage : float = 25 * global_damage_multiplier
var R_damage  : float = 5  * global_damage_multiplier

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

# ----- Combat
signal health_changed     (amount: float, total: float)
signal died               
signal cleaved            (amount: float)

# ----- Stamina
signal stamina_changed    (amount: int, total: int)
signal M2_charges_changed (amount: int, total: int)
signal R_charges_changed  (amount: int, total: int)
signal M_charges_changed  (amount: int, total: int)


#endregion
#region ------------------------------ MISC VARIABLES -------------------------------------- ###
var health_ramp_tween: Tween

var number_of_m1_projectiles : int  = 1
var m1_homing                : bool = false
#endregion
#region ------------------------------ FUNCTIONS ------------------------------------------- ###

func _ready():
	update_cooldowns()
	health_changed.connect(_on_health_changed)
	healthbar.init_health(health)

func update_cooldowns():
	attack_cooldown_timer.wait_time = attack_cooldown
	M2_cooldown_timer.wait_time     = M2_cooldown
	shift_cooldown_timer.wait_time  = shift_cooldown
	R_cooldown_timer.wait_time      = R_cooldown
	M_cooldown_timer.wait_time      = M_cooldown

func spend_stamina    (amount) :
	stamina    -=      amount
	if shift_cooldown_timer.is_stopped():
		shift_cooldown_timer.start(shift_cooldown)
func spend_M2_charges (amount) :
	M2_charges -=      amount
	if M2_cooldown_timer.is_stopped():
		M2_cooldown_timer.start(M2_cooldown)
func spend_R_charges  (amount) :
	R_charges  -=      amount
	if R_cooldown_timer.is_stopped():
		R_cooldown_timer.start(R_cooldown)
func spend_M_charges  (amount) :
	M_charges  -=      amount
	if M_cooldown_timer.is_stopped():
		M_cooldown_timer.start(M_cooldown)

func take_damage(amount):
	if can_take_damage == true:
		health         -= amount
		hurt.play("Base/TakeDamage")
		can_take_damage = false
		Iframes_timer.start()
	
	if health_ramp_tween and health_ramp_tween.is_running():
		health_ramp_tween.kill()
	
	health_regen_ramp_up = 0.0
	health_ramp_tween = create_tween()
	health_ramp_tween.set_trans(Tween.TRANS_QUART)
	health_ramp_tween.set_ease(Tween.EASE_IN)
	health_ramp_tween.tween_property(self, "health_regen_ramp_up", 1.0, 10.0)

	if health <= 0:
		died.emit()
func take_damage_no_Iframes(amount):
	health         -= amount
	
	if health_ramp_tween and health_ramp_tween.is_running():
		health_ramp_tween.kill()
	
	health_regen_ramp_up = 0.0
	health_ramp_tween = create_tween()
	health_ramp_tween.set_trans(Tween.TRANS_QUART)
	health_ramp_tween.set_ease(Tween.EASE_IN)
	health_ramp_tween.tween_property(self, "health_regen_ramp_up", 1.0, 10.0)

	if health <= 0:
		died.emit()
func heal(amount):
	if amount <= 0:
		return
	health += amount
func cleave(amount):
	take_damage(max_health/amount)
func miotic_decay():
	decay = true
	decay_timer.start()
func _on_health_changed(_amount: float, _total: float) -> void:
	healthbar.health = health
	if health < max_health:
		if health_regen_timer.is_stopped():
			health_regen_timer.start()
	else:
		health_regen_timer.stop()
func _on_m_2_cooldown_timeout() -> void:
	M2_charges        += 1 
	
	if M2_charges     < M2_charges_max:
		M2_cooldown_timer.start(M2_cooldown)
func _on_shift_cooldown_timeout() -> void:
	stamina        += 1 
	
	if stamina     < stamina_max:
		shift_cooldown_timer.start(shift_cooldown)
func _on_r_cooldown_timeout() -> void:
	R_charges        += 1 
	
	if R_charges     < r_charges_max:
		R_cooldown_timer.start(R_cooldown)
func _on_m_cooldown_timeout() -> void:
	M_charges        += 1 
	
	if M_charges     < M_charges_max:
		M_cooldown_timer.start(M_cooldown)
func _on_attack_cooldown_timeout() -> void:
	can_attack = true
func _on_decay_tick_timeout() -> void:
	take_damage_no_Iframes(max_health * 0.05)
func _on_health_regen_timeout() -> void:
	heal(health_regen * health_regen_ramp_up)
func _on_iframes_timeout() -> void:
	can_take_damage = true
#endregion
