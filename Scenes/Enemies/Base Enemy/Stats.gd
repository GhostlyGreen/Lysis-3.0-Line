extends Node
class_name Stats

@onready var MstaminaRegen = $MstaminaRegen
@onready var RstaminaRegen = $RstaminaRegen
@onready var audioplayer = %Audio
@onready var healthbar = $"../Visuals/EnemyUiBadge/Panel/OuterMargin/StatusHealth/Healthbar"
@onready var hurt = %FXAnim

@export_category("Health")
@export var max_health: int = 100
var _health: int = 100
@export var health: int = 100:
	get:
		return _health
	set(value):
		_health = clamp(value, 0, max_health)
		HealthChanged.emit(_health)
		call_deferred("_sync_healthbar")
func _sync_healthbar():
	if healthbar:
		healthbar.health = _health

@export_category("Movement")
@export var speed := 400.0

@export_category("Melee Stamina")
@export var Mstamina_max = 6 
var _mstamina := 3
@export var Mstamina := 3:
	get:
		return _mstamina
	set(value):
		value = clamp(value, 0, Mstamina_max)

		if value == _mstamina:
			return
		_mstamina = value
		MstaminaChanged.emit(_mstamina)
@export var Mstamina_regen_amount = 3
@export var Mstamina_regen_time = 5

@export_category("Ranged Stamina")
@export var _rstamina := 3
@export var Rstamina := 3:
	get:
		return _rstamina
	set(value):
		value = clamp(value, 0, Rstamina_max)

		if value == _rstamina:
			return

		_rstamina = value
		RstaminaChanged.emit(_rstamina)
@export var Rstamina_max = 12
@export var Rstamina_regen_amount = 1
@export var Rstamina_regen_time = 1

@export_category("Groups")
@export var poisonable := true
@export var enemy := true


@export_category("Attack Related")
@export var attack_cooldown = 0.1
@export var m1_cooldown = 4.0
@export var m2_cooldown = 4.0

var firing = false
var can_fire = false

enum AttackModes { MELEE, RANGED, IDLE }
var attack_mode: AttackModes = AttackModes.IDLE

var is_actionable = true
var can_attack = true

signal took_damage(amount)
signal healed(amount)

signal Died

signal MstaminaChanged(New_Mstamina)
signal RstaminaChanged(New_Rstamina)
signal HealthChanged(New_Health)

const SCALE = 0.0005
const MIN_FREEZE = 0.005
const MAX_FREEZE = 0.15

func _ready():
	MstaminaChanged.connect(_on_Mstamina_changed)
	RstaminaChanged.connect(_on_Rstamina_changed)
	healthbar.init_health(health)
	if Mstamina < Mstamina_max:
		MstaminaRegen.start(Mstamina_regen_time)
	if Rstamina < Rstamina_max:
		RstaminaRegen.start(Rstamina_regen_time)

func get_hitstop_time(damage:float) -> float:
	var t = clamp(sqrt(damage) * SCALE, MIN_FREEZE, MAX_FREEZE)
	return t 

func take_damage(amount):
	health -= amount
	if amount > 0:
			took_damage.emit(amount)
			Engine.time_scale = 0.02
			audioplayer.play_sound(audioplayer.hitsound)
			hurt.play("Base/TakeDamage")
			await get_tree().create_timer(get_hitstop_time(amount), true, false, true).timeout # ignore_time_scale = true
			Engine.time_scale = 1.0
			print("took damage: ", amount)

			
	if health <= 0:
		Died.emit()
func heal(amount):
	health += amount
	healed.emit(amount)

func spend_Mstamina(amount):
	Mstamina -= amount
func spend_Rstamina(amount):
	Rstamina -= amount

func _on_Mstamina_changed(_new_value):
	if Mstamina < Mstamina_max and MstaminaRegen.is_stopped() == true:
		MstaminaRegen.start(Mstamina_regen_time)
func _on_Rstamina_changed(_new_value):
	if Rstamina < Rstamina_max and RstaminaRegen.is_stopped() == true:
		RstaminaRegen.start(Rstamina_regen_time)

func _on_mstamina_regen_timeout() -> void:
	Mstamina += Mstamina_regen_amount

func _on_rstamina_regen_timeout() -> void:
	Rstamina += Rstamina_regen_amount

func attack_reset():
	await get_tree().create_timer(attack_cooldown).timeout
	can_attack = true
