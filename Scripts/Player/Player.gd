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
enum ControlMode { PLAYER, FOLLOW }
var control_mode: ControlMode = ControlMode.PLAYER
var follow_target: CharacterBody2D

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


#endregion
#endregion -----------------------------------------------------------------------------------------

@onready var badge_healthbar = $Visuals/CanvasLayer/PlayerHealthbar/Panel/OuterMargin/StatusHealthSkill/Healthbar
@onready var badge = $Visuals/CanvasLayer
@onready var Animations = $Visuals/Animations


signal m2Out
signal shiftOut
signal rOut
#signal MOut

#region FUNCTIONS #---------------------------------------------------------------------------------

# LIFE CYCLE ---------------------------------------




func _ready():
	healthbar.init_health(health)
	badge_healthbar.init_health(health)
	add_to_group("Ally")
	health = health_max
	collision_layer = 8


func start_dash():
	if stamina > 0: #  Can you dash?
		Engine.time_scale = 0.05
		await get_tree().create_timer(0.05, true, false, true).timeout
		Engine.time_scale = 1.0
		
		is_dashing = true # Regulatory var -> true
		ghostTimer.start()
		stamina -= 1 # Reduce Stamina
		shiftOut.emit()
		stamina_changed.emit() # Stamina has changed
		dash_velocity = dash_speed # Sets the dash variable speed to the initial speed
		dash_time_elapsed = 0.0 # Reset dash time
		DashSFX.pitch_scale = randf_range(0.85,1.15)
		DashSFX.play()
		DashStartVFX.emitting = true

		var tween = create_tween()
		tween.set_trans(Tween.TRANS_BOUNCE)
		tween.set_ease(Tween.EASE_OUT)

		var tween2 = create_tween()
		tween2.set_trans(Tween.TRANS_BACK)
		tween2.set_ease(Tween.EASE_OUT)
		



		scale = Vector2(1.5,0.75)
		tween.tween_property(self, "scale", Vector2(1.0,1.0), 1.0)

		Camera.zoom = Vector2(0.65,0.65)
		tween2.tween_property(Camera, "zoom", Vector2(0.75,0.75), 1.0)

func run_i_time():
	set_deferred("Colision.disabled", true)
	can_take_damage = false
	Animations.play("IFrames")
	await get_tree().create_timer(I_Time).timeout
	set_deferred("Colision.disabled", false)
	can_take_damage = true
	Animations.play("RESET")

func player_movement(delta):
	var direction = Input.get_vector("move_left","move_right","move_up","move_down") # Gets velocity vector
	if direction != Vector2.ZERO:
		Sprite.rotation = direction.angle() + (3.14/2) # align the sprite
		# Dash Logic
	if Input.is_action_just_pressed("Shift"): # Calls dash function
		start_dash()
	if is_dashing:
		dash_time_elapsed += delta
		var decay_rate = 0.95 if miotic else 0.9
		var end_threshold = speed + 400 if miotic else base_speed + 400
		dash_velocity *= decay_rate
		velocity = direction * dash_velocity
		if dash_velocity < end_threshold or dash_time_elapsed > dash_duration:
			is_dashing = false
			Hitbox.disabled = false
			ghostTimer.stop()
			
	else: 
		velocity = direction * speed # applies movement
		Sprite.play("Moving")
		if direction == Vector2.ZERO and Sprite.animation != "Idle":
			Sprite.play("Idle")
	if is_dashing and miotic: 
		dash_time_elapsed += delta # Updates dash time elapsed
		dash_velocity *= 0.95 # Exponentially decreases dash velocity
		velocity = direction * dash_velocity # applies dash movement
		if (dash_velocity < (speed + 400) or dash_time_elapsed > dash_duration) and miotic:
			is_dashing = false
			Hitbox.disabled = false

func follow_movement(_delta):
	if follow_target == null:
		return
	
	
	var to_target = follow_target.global_position - global_position
	var distance = to_target.length()
	
	var follow_distance = 120.0
	
	if distance > follow_distance:
		var dir = to_target.normalized()
		#if chase == true:
		velocity = dir * speed * 0.9
		Sprite.play("Moving") # This is Bad, dont do this
	else:
		velocity = Vector2.ZERO
		Sprite.play("Idle")
	if to_target != Vector2.ZERO:
		Sprite.rotation = to_target.angle() + PI/2
	
	if GameManager.mark_target != null:
		AutonM2()
		AutonM1()

func take_damage(amount, ignore_iframes:= false): # Take damage methodw
	if amount == null:
		return
	
	if (can_take_damage == true or clone):
		health -= amount
		healthbar.health = health
		badge_healthbar.health = health
		if amount > 0 and not ignore_iframes:
			run_i_time()

func cleave(amount):
	health_max = (R_health_max/amount)
	health = min(health, health_max)
	healthbar.health = health  
	badge_healthbar.health = health
	cleaved.emit(amount)  
# ATTACKS -----------------------------------------

func instance_ghost():
	var ghost = GhostScene.instantiate()
	
	get_tree().current_scene.add_child(ghost)
	ghost.global_rotation = Sprite.global_rotation
	ghost.global_position = Sprite.global_position

func M1():
	const MOUSE1 = preload("res://Scenes/Projectiles/Player/M1/M1Projectile.tscn") # File location of M1 scene
	var new_bullet = MOUSE1.instantiate() # Start new instance
	
	new_bullet.set("Player", self) # set owner as player
	get_tree().current_scene.add_child(new_bullet) # make the new bullet a child of the player
	M1SFX.pitch_scale = randf_range(0.95, 1.05)
	M1SFX.play()
	var M1_offset = Vector2(40, 0).rotated($Hitboxes/ShootingPoint.global_rotation) # shooting point slightly outside player
	new_bullet.global_position = $Hitboxes/ShootingPoint.global_position + M1_offset # Spawn bullet at shooting point
	new_bullet.global_rotation = $Hitboxes/ShootingPoint.global_rotation # set rotation to rotation of setting point
	can_attack = false 
	await get_tree().create_timer(attack_cooldown).timeout # M1 cooldown
	can_attack = true

func AutonM1():
	if can_attack: # Pressed M1 and meets conditions
		const MOUSE1 = preload("res://Scenes/Projectiles/Player/M1/M1Projectile.tscn") # File location of M1 scene
		var new_bullet = MOUSE1.instantiate() # Start new instance
		new_bullet.set("Player", self) # set owner as player
		new_bullet.speed *= 1.65
		get_tree().current_scene.add_child(new_bullet) # make the new bullet a child of the player
		M1SFX.pitch_scale = randf_range(0.95, 1.05)
		M1SFX.play()
		var M1_offset = Vector2(40, 0).rotated($Hitboxes/ShootingPoint.global_rotation) # shooting point slightly outside player
		new_bullet.global_position = $Hitboxes/ShootingPoint.global_position + M1_offset # Spawn bullet at shooting point
		new_bullet.global_rotation = $Hitboxes/ShootingPoint.global_rotation # set rotation to rotation of setting point
		can_attack = false 
		await get_tree().create_timer(attack_cooldown * randf_range(0.9, 1.1)).timeout # M1 cooldown
		can_attack = true

func M2():
	# Refer to M1 documentation
	const MOUSE2 = preload("res://Scenes/Projectiles/Player/M2/M2Projectile.tscn")
	var new_bullet = MOUSE2.instantiate()
	new_bullet.set("Player", self)
	new_bullet.speed *= 1.25
	get_tree().current_scene.add_child(new_bullet)
	M2SFX.pitch_scale = randf_range(0.95, 1.05)
	M2SFX.play()
	new_bullet.global_position = $Hitboxes/ShootingPoint.global_position
	new_bullet.global_rotation = $Hitboxes/ShootingPoint.global_rotation
	can_attack = false
	m2Out.emit()
	M2_Cooldown.start(autonM2_CD * randf_range(0.9, 1.1))
	await get_tree().create_timer(attack_cooldown * randf_range(0.9, 1.1)).timeout
	can_attack = true
	M2_Charges -= 1


func AutonM2():
	if can_attack and M2_Charges > 0: # Pressed M2 and meets conditions
		# Refer to M1 documentation
		$Hitboxes/ShootingPoint.look_at(GameManager.mark_target.global_position)
		const MOUSE2 = preload("res://Scenes/Projectiles/Player/M2/M2Projectile.tscn")
		var new_bullet = MOUSE2.instantiate()
		new_bullet.set("Player", self)
		new_bullet.speed *= 1.25
		get_tree().current_scene.add_child(new_bullet)
		M2SFX.pitch_scale = randf_range(0.95, 1.05)
		M2SFX.play()
		new_bullet.global_position = $Hitboxes/ShootingPoint.global_position
		new_bullet.global_rotation = $Hitboxes/ShootingPoint.global_rotation
		can_attack = false
		await get_tree().create_timer(attack_cooldown).timeout
		can_attack = true
		M2_Charges -= 1
		M2_Cooldown.start()

func R():
	# refer to M1 documentation
	const r = preload("res://Scenes/Projectiles/Player/R/r_projectile.tscn")
	var new_bullet = r.instantiate()
	new_bullet.set("Player", self)
	get_tree().current_scene.add_child(new_bullet)
	RSFX.pitch_scale = randf_range(0.95, 1.05)
	RSFX.play()
	new_bullet.global_position = $Hitboxes/ShootingPoint.global_position
	new_bullet.global_rotation = $Hitboxes/ShootingPoint.global_rotation
	can_attack = false
	rOut.emit()
	await get_tree().create_timer(attack_cooldown).timeout
	can_attack = true

func Mitosis():
	var new_mob = preload("res://Scenes/Player.tscn").instantiate()
	decay = true
	get_tree().current_scene.add_child(new_mob)
	
	new_mob.global_position = global_position
	new_mob.miotic = true
	new_mob.Mitosis_Charges = 0
	control_mode = ControlMode.FOLLOW
	
	
	var cam = Camera
	new_mob.get_node("Visuals/Camera2D").queue_free()   
	cam.reparent(new_mob)
	cam.make_current()
	new_mob.Camera = cam             
	
	new_mob.start_dash()   
	
	cleave(2)
	clone = true
	new_mob.cleave(2)
	
	if new_mob.mioticDebuff.is_stopped():
		new_mob.mioticDebuff.start()
	
	follow_target = new_mob
	new_mob.Hitbox.disabled = true
	speed *= 1.35   
	attack_cooldown *= 0.9
	new_mob.mitosisCooldown.start()
	
	call_deferred("emit_signal", "MOut")
	badge.visible = false

# PHYSICS ---------------------------------------

func _physics_process(delta: float) -> void:
	match control_mode:
		ControlMode.PLAYER:
			player_movement(delta)
		ControlMode.FOLLOW:
			follow_movement(delta)
	# animations
	
	
	# Stamina Logic
	if stamina < stamina_max and stamina_regen.is_stopped() == true: # if stamina is below max and timer hasnt already started
		stamina_regen.start() # start regen timer
	
	
	
	# Mitosis Logic
	if Input.is_action_just_pressed("Mitosis") and can_attack and Mitosis_Charges > 0 and control_mode == ControlMode.PLAYER: # Pressed Q and meets conditions
		Mitosis()
		Mitosis_Charges -= 1
		mitosisCooldown.start()
	# R Logic
	if Input.is_action_just_pressed("R") and can_attack and R_Charges > 0 and control_mode == ControlMode.PLAYER: # Pressed R and meets conditions
		R()
		R_Charges -= 1
		R_Cooldown.start()
	# M2 Logic
	if Input.is_action_pressed("Mouse2") and can_attack and M2_Charges > 0 and control_mode == ControlMode.PLAYER: # Pressed M2 and meets conditions
		M2()
		M2_Charges -= 1
	# M1 Logic
	if Input.is_action_pressed("Mouse1") and can_attack and control_mode == ControlMode.PLAYER: # Pressed M1 and meets conditions
		M1()
	
	
	move_and_slide() # calculates movement and physics interaction 
	healthbar.health = health
	badge_healthbar.health = health
	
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
	take_damage(health_max * (0.067/8)) 
func _on_miotic_debuff_timeout() -> void:
	health_max = R_health_max
	take_damage(-1 * (R_health_max/2))
func _on_area_2d_area_entered(_area: Area2D) -> void:
	chase = false
func _on_area_2d_area_exited(_area: Area2D) -> void:
	chase = true
#endregion -----------------------------------------------------------------------------------------


func _on_ghost_time_timeout() -> void:
	instance_ghost()
