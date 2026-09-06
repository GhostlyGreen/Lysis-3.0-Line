extends CharacterBody2D
class_name Boss
@export_category("Base Stats")


@onready var stats = %Stats
@onready var movement = %Movement_Rotation


func _ready() -> void: # Enemy Inital setup 
	stats.Died.connect(_on_death)

func _on_death(): # Death Logic
	queue_free()

#
#
#### ---------------------- VARIABLES ---------------------- ###
#### /////////////////////////////////////////////////////// ###
#### /////////////////////////////////////////////////////// ### 
#
#
#
#
#### ------------ VARIABLES: HEALTH AND SURVIVAL ------------ ###
#
#
## Health
#@export var max_health: int = 100
#var _health: int = 100
#@export var health: int = 100:
	#get:
		#return _health
	#set(value):
		#_health = clamp(value, 0, max_health)

#
#### ------------ VARIABLES: LIFE CYCLE ------------ ###
#@export var speed = 100
#var phase = 1
## Melee Stamina
#@export var Mstamina_max = 6 # Max number of dashes
#@export var Mstamina = 3:
	#get: return Mstamina
	#set(value):
		#Mstamina = clamp(value, 0, Mstamina_max)
#@export var Mstamina_regen_amount = 3
#@export var Mstamina_regen_time = 10
#
## Ranged Stamina
#@export var Rstamina = 0:
	#get: return Rstamina
	#set(value):
		#Rstamina = clamp(value, 0, Rstamina_max)
#@export var Rstamina_max = 0 # Max number of dashes
#@export var Rstamina_regen_amount = 1
#@export var Rstamina_regen_time = 1
#
## State Logic
#@export var is_poisonable = true
#@export var is_stunnable = true
#
#
## Tracking and detection
#var target = Vector2.ZERO
#var distance_to_target = null
#
## Nav2D
#@export_category("NAV2D settings")
#@export var avoidance_enabled = true
#@export var radius = 400
#@export var neighbor_distance = 500
#@export var max_neighbors = 5
#@export var time = 1.0
#
## Attack Regulatory
#var is_actionable = true
#var can_fire = true
#var is_poisoned = false
#var poison_damage: float
#var can_attack = false
#var target_timer = 0.35
#var firing = false
## Mark
#var marked = false
#
#
#### ------------ VARIABLES: REFERENCES  ------------ ###
#
#
##region HITBOXES
#@onready var hitbox = $Hitboxes/Hitbox/CollisionShape2D
#@onready var shooting_point = $Hitboxes/ShootingPoint
##endregion
#
##region LOGIC
#@onready var poision_timer = $Logic/Poision
#@onready var poision_tick = $Logic/PoisionTick
#@onready var Mstamina_regen = $Logic/MStaminaRegen
#@onready var Rstamina_regen = $Logic/RStaminaRegen
#@onready var nav2d = $Logic/NavigationAgent2D
#@onready var attack_reset =  $Logic/AttackReset
#@onready var player = get_node("/root/Game/Player")
##endregion
#
##region VISUALS
#@onready var healthbar = $Visuals/UI/BossUiBadge/Container/MarginContainer/NameHealthSCT/MarginContainer2/Healthbar
#@onready var sprite = $Visuals/AnimatedSprite2D
##endregion
#
##region AUDIO
#@onready var hitSFX = $Audio/Hitsound
##endregion
#
#
#
#
#### ---------------------- FUNCTIONS ---------------------- ###
#### /////////////////////////////////////////////////////// ###
#### /////////////////////////////////////////////////////// ### 
#
#
#
#
#### ------------ FUNCTIONS: REGULATORY ------------ ###
#
#
#func apply_mark():
	#marked = true
#func remove_mark():
	#marked = false
#
#func _ready() -> void: # Enemy Inital setup 
	#
	## UI Setup
	#healthbar.init_health(health)
	#
	## Grouping
	#add_to_group("Enemy")
	#if is_poisonable == true:
		#add_to_group("Poisonable")
	#if is_stunnable:
		#add_to_group("Stunnable")
	#can_attack = true
	#
	#poison_damage = max_health * 0.01 * poison_resistance
	#
	#collision_layer = 1
	#collision_mask = 8
	#target = get_nearest_ally()
#
#
#### ------------ FUNCTIONS: LIFE CYCLE ------------ ###
#
#
#func get_nearest_ally():
	#var allies = get_tree().get_nodes_in_group("Ally")
	#var nearest = null
	#var _nearest_dist = INF
	#
	#for a in allies:
		#if not is_instance_valid(a):
			#continue
		#var d = global_position.distance_to(a.global_position)
		#_nearest_dist = d
		#nearest = a
	#return nearest
#
#func take_damage(amount): # Take damage method
	#health -= (amount * damage_resistance)
	#if amount > 0: # Dont play noise if damage dealt = 0
		#hitSFX.pitch_scale = randf_range(0.95, 1.05)
		#hitSFX.volume_db = -22.5
		#hitSFX.play()
	#healthbar.health = health
#
#func apply_poison(): # Poison Logic
	#if is_poisoned and poision_timer.is_stopped() and is_in_group("Poisonable"): # Case 1 : Poisoned and not Poisioned Already?
		#poision_timer.start() # Start poison timer
		#poision_tick.start() # start poison damage
	#elif is_poisoned: # Case 2 : Poisoned, Poisoned already?
		#poision_timer.start() # Restart Poison timer
#
#func die(): # Death Logic
	#queue_free()
#
#func _physics_process(delta: float) -> void:
	#if health <= poison_damage: # Nonlethal Poison Logic
		#poison_damage = 0
	#
	#target_timer -= delta
	#if target_timer <= 0:
		#target = get_nearest_ally()
		#target_timer = 0.35
	#
	#if target != null:
		#distance_to_target = global_position.distance_to(target.global_position)  
		#nav2d.target_position = target.global_position
	#
	#if health <= 0:
		#die()
	#
#
#
#### ------------ FUNCTIONS: SIGNAL BASED ------------ ###
#
#
## Poison
#func _on_poision_timeout() -> void:
	#is_poisoned = false # Stop poison effect
	#poision_tick.stop() # Stop poison damage
#func _on_poision_tick_timeout() -> void:
	#take_damage(poison_damage) # take poison damage
#
## Stamina
#
## Mark
#func _on_mark_applied():
	#if marked == true:
		#marked = false
