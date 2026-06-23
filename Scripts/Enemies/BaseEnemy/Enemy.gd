# --- Base class for all enemies, defines global variables and properties of enemies --- #
class_name Enemy
extends CharacterBody2D

@export_category("Base Stats")
@export var max_health: int = 10000
var _health: int = 10000

@export var health: int = 100:
	get:
		return _health
	set(value):
		_health = clamp(value, 0, max_health)

@export var speed = 100
@export var is_poisonable = true
@export var is_stunnable = true
@export var stamina = 0:
	get: return stamina
	set(value):
		stamina = clamp(value, 0, stamina_max)
@export var stamina_max = 0 # Max number of dashes
@export var stamina_regen_amount = 1
@export var stamina_regen_time = 1
@export var DEBUG = true

#region HITBOXES
@onready var hitbox = $Hitboxes/Hitbox/CollisionShape2D
#endregion

#region LOGIC
@onready var poision_timer = $Logic/Poision
@onready var poision_tick = $Logic/PoisionTick
@onready var stamina_regen = $Logic/StaminaRegen
@onready var nav2d = $Logic/NavigationAgent2D
@onready var player = get_node("/root/Game/Player")
#endregion

#region VISUALS
@onready var healthbar = $Visuals/EnemyUiBadge/Panel/OuterMargin/StatusHealth/Healthbar
#endregion

#region AUDIO
@onready var hitSFX = $Audio/Hitsound
#endregion


var is_actionable = true
var is_poisoned = false
var poison_damage: float

var can_attack = true

var marked = false

var target_timer = 0.35

var target = null
var distance_to_target = null

func apply_mark():
	marked = true
func remove_mark():
	marked = false

func _ready() -> void: # Enemy Inital setup 
	
	# UI Setup
	healthbar.init_health(health)
	
	# Grouping
	add_to_group("Enemy")
	if is_poisonable == true:
		add_to_group("Poisonable")
	if is_stunnable:
		add_to_group("Stunnable")
	if DEBUG:
		add_to_group("DEBUG")
	
	poison_damage = max_health * 0.01
	
	# stamina regen setup
	stamina_regen.wait_time = stamina_regen_time
	
	collision_layer = 1
	collision_mask = 8
	target = get_nearest_ally()
	hitSFX.volume_db = -16

func get_nearest_ally():
	var allies = get_tree().get_nodes_in_group("Ally")
	var nearest = null
	var nearest_dist = INF
	
	for a in allies:
		if not is_instance_valid(a):
			continue
		var d = global_position.distance_to(a.global_position)
		nearest_dist = d
		nearest = a
	return nearest

func take_damage(amount): # Take damage method
	health -= amount
	if amount > 0: # Dont play noise if damage dealt = 0
		hitSFX.pitch_scale = (randf_range(0.9, 1.0) * 4)
		hitSFX.play()
	healthbar.health = health

func apply_poison(): # Poison Logic
	if is_poisoned and poision_timer.is_stopped() and is_in_group("Poisonable"): # Case 1 : Poisoned and not Poisioned Already?
		poision_timer.start() # Start poison timer
		poision_tick.start() # start poison damage
	elif is_poisoned: # Case 2 : Poisoned, Poisoned already?
		poision_timer.start() # Restart Poison timer

func die(): # Death Logic
	queue_free()


func _physics_process(delta: float) -> void:
	if health <= poison_damage: # Nonlethal Poison Logic
		poison_damage = 0
	
	target_timer -= delta
	if target_timer <= 0:
		target = get_nearest_ally()
		target_timer = 0.35
	
	if target != null:
		distance_to_target = global_position.distance_to(target.global_position)  
		nav2d.target_position = target.global_position
	
	
	if health <= 0:
		die()
	
	
	if stamina < stamina_max and stamina_regen.is_stopped() == true: # if stamina is below max and timer hasnt already started
		stamina_regen.start() # start regen timer

func _on_poision_timeout() -> void:
	is_poisoned = false # Stop poison effect
	poision_tick.stop() # Stop poison damage

func _on_poision_tick_timeout() -> void:
	take_damage(poison_damage) # take poison damage

func _on_stamina_regen_timeout() -> void:
	stamina += stamina_regen_amount # increase stamina
	if stamina >= stamina_max:
		stamina_regen.stop() # stop if stamina is at max

func _on_mark_applied():
	if marked == true:
		marked = false
