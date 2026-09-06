class_name AttackController
extends Node

@onready var RogueMast = $"../.."

@onready var RstaminaTimer = $"../../Stats/RstaminaRegen"
@onready var MstaminaTimer = $"../../Stats/MstaminaRegen"
@onready var attackReset = $"../../Combat/Attacks/AttackReset"

@onready var stats = %Stats
@onready var control = %Controllers

@onready var sustain_attack: SustainLaser = $SustainLaser
@onready var sweep_attack: SweepLaser = $SweepLaser
@onready var scatter_attack: ScatterLaser = $ScatterLaser
@onready var dash = $Dash

enum attack_status {PATROL, MELEE, RANGED}
var attack_state: attack_status = attack_status.PATROL


var attacking = false

const dash_Mstamina_cost = 3
const RSTAMINACOST = 3

signal dash_indicator_step

func behavior_select():
	if control.distance_to_target <= 800:
		attack_state = attack_status.MELEE
	if control.distance_to_target > 800 and control.distance_to_target <= 2000:
		attack_state = attack_status.RANGED
	if control.distance_to_target > 2400:
		attack_state = attack_status.PATROL

func attack_select():
	stats.can_attack = false
	match attack_state:
		attack_status.MELEE:
			if (stats.Mstamina >= dash_Mstamina_cost) and (dash.is_ready): #and (stats.can_attack)
				
				attacking = true
				
				dash.start_dash()
				stats.Mstamina -= dash_Mstamina_cost
				
			else:
				attack_state = attack_status.RANGED
				stats.can_attack = true
				return
		
		attack_status.RANGED:

			if (stats.Rstamina >= RSTAMINACOST):
				
				attacking = true
				
				var available_lasers = get_available_lasers()
				if available_lasers.is_empty():
					stats.can_attack = true
					return
				var choice = available_lasers[randi() % available_lasers.size()] # Weight this later
				if choice.is_ready == true:
					choice.start_laser()
					stats.Rstamina -= RSTAMINACOST
				else:
					stats.can_attack = true
			else:
				stats.can_attack = true
				attack_state = attack_status.MELEE
				return
		attack_status.PATROL:
			stats.can_attack = true
			return

func _ready() -> void:
	
	dash.dash_started.connect(on_attack_started)
	scatter_attack.scatter_laser_started.connect(on_attack_started)
	sustain_attack.sustain_laser_started.connect(on_attack_started)
	sweep_attack.sweep_laser_started.connect(on_attack_started)
	
	dash.dash_ended.connect(on_attack_ended)
	scatter_attack.scatter_laser_finished.connect(on_attack_ended)
	sustain_attack.sustain_laser_finished.connect(on_attack_ended)
	sweep_attack.sweep_laser_finished.connect(on_attack_ended)

func get_available_lasers():
	var available = []
	
	for laser in get_children():
		if laser.is_in_group("Laser") and laser.is_ready == true:
			available.append(laser)
	return available

func _physics_process(_delta: float) -> void:
	#print("attack state: ", attack_state, " | can attack: ", stats.can_attack)
	if attack_state == attack_status.PATROL:
		behavior_select()
	if stats.can_attack and attack_state != attack_status.PATROL:
		attack_select()


func on_attack_started():
	pass

func on_attack_ended():
	stats.attack_reset()
	attack_state = attack_status.PATROL

func _on_attack_reset_timeout() -> void:
	attack_state = attack_status.PATROL

func _on_dash_indicator_animation_finished() -> void:
	dash_indicator_step.emit()
