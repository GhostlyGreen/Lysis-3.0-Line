class_name AttackController
extends Node

@onready var RogueMast = $"../.."

@onready var RstaminaTimer = $RStaminaRegen
@onready var MstaminaTimer = $MStaminaRegen
@onready var attackReset = $AttackReset

@onready var sustain_attack: SustainLaser = $SustainLaser
@onready var sweep_attack: SweepLaser = $SweepLaser
@onready var scatter_attack: ScatterLaser = $ScatterLaser
@onready var dash = $Dash

enum attack_status {PATROL, MELEE, RANGED}
var attack_state: attack_status = attack_status.PATROL

# Melee Stamina
@export var Mstamina_max = 6 #6 Max number of dashes / 3
@export var Mstamina = 3: #3
	get: return Mstamina
	set(value):
		value = clamp(value, 0, Mstamina_max)
		if value == Mstamina:
			return
		
		Mstamina = value
		MstaminaChanged.emit(Mstamina)
@export var Mstamina_regen_amount = 3
@export var Mstamina_regen_time = 5

# Ranged Stamina
@export var Rstamina = 3:
	get: return Rstamina
	set(value):
		value = clamp(value, 0, Rstamina_max)
		if value == Rstamina:
			return
		
		Rstamina = value
		RstaminaChanged.emit(Rstamina)
@export var Rstamina_max = 12 # Max number of ranged attcks
@export var Rstamina_regen_amount = 1
@export var Rstamina_regen_time = 1

var can_attack = true
var attacking = false

const dash_Mstamina_cost = 3
const RSTAMINACOST = 3

signal MstaminaChanged(New_Mstamina)
signal RstaminaChanged(New_Rstamina)
signal dash_indicator_step

func behavior_select():
	if RogueMast.distance_to_target <= 800:
		attack_state = attack_status.MELEE
	if RogueMast.distance_to_target > 800 and RogueMast.distance_to_target <= 2000:
		attack_state = attack_status.RANGED
	if RogueMast.distance_to_target > 2400:
		attack_state = attack_status.PATROL

func attack_select():
	can_attack = false
	match attack_state:
		attack_status.MELEE:
			if (Mstamina >= dash_Mstamina_cost) and (dash.is_ready): #and (can_attack)
				
				attacking = true
				
				dash.start_dash()
				Mstamina -= dash_Mstamina_cost
				
			else:
				attack_state = attack_status.RANGED
				can_attack = true
				return
		
		attack_status.RANGED:

			if (Rstamina >= RSTAMINACOST):
				
				attacking = true
				
				var available_lasers = get_available_lasers()
				print(available_lasers)
				if available_lasers.is_empty():
					can_attack = true
					return
				var choice = available_lasers[randi() % available_lasers.size()] # Weight this later
				print(choice)
				if choice.is_ready == true:
					choice.start_laser()
					Rstamina -= RSTAMINACOST
				else:
					can_attack = true
			else:
				can_attack = true
				attack_state = attack_status.MELEE
				return
		attack_status.PATROL:
			can_attack = true
			return

func _ready() -> void:
	MstaminaChanged.connect(on_Mstamina_changed)
	RstaminaChanged.connect(on_Rstamina_changed)
	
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
	if attack_state == attack_status.PATROL:
		behavior_select()
	if can_attack and attack_state != attack_status.PATROL:
		attack_select()


func on_Mstamina_changed(New_Mstamina):
	if New_Mstamina < Mstamina_max:
		MstaminaTimer.start(Mstamina_regen_time)

func on_Rstamina_changed(New_Rstamina):
	if New_Rstamina < Rstamina_max:
		RstaminaTimer.start(Rstamina_regen_time)

func on_attack_started():
	pass

func on_attack_ended():
	attackReset.start()
	attack_state = attack_status.PATROL


func _on_m_stamina_regen_timeout() -> void:
	Mstamina += Mstamina_regen_amount

func _on_r_stamina_regen_timeout() -> void:
	Rstamina += Rstamina_regen_amount

func _on_attack_reset_timeout() -> void:
	can_attack = true
	attack_state = attack_status.PATROL

func _on_dash_indicator_animation_finished() -> void:
	dash_indicator_step.emit()
