extends Node

@onready var audio = %Audio

@export_category("Health")
@export var max_health: int = 100
var _health: int = 100
@export var health: int = 100:
	get:
		return _health
	set(value):
		_health = clamp(value, 0, max_health)

@export_category("Movement")
@export var speed := 400.0

@export_category("Stamina")
# Melee Stamina
@export var Mstamina_max = 6 
@export var Mstamina = 3: 
	get: return Mstamina
	set(value):
		value = clamp(value, 0, Mstamina_max)
		if value == Mstamina:
			return
		
		Mstamina = value
		#MstaminaChanged.emit(Mstamina)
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
		#RstaminaChanged.emit(Rstamina)
@export var Rstamina_max = 12
@export var Rstamina_regen_amount = 1
@export var Rstamina_regen_time = 1

func take_damage(amount): # Take damage method
	health -= amount
	if amount > 0: # Dont play noise if damage dealt = 0
			audio.play_hitsound()
		#healthbar.health = health
