extends Node2D
### DASH ###
@onready var RogueMast = $"../../.."
@onready var attack_control = %AttackControl
@onready var movement_control = %MovementControl
@onready var animation_control = %AnimationControl
@onready var audio = %Audio
@onready var cooldown = $Cooldown

@onready var control = %Controllers

@export var dash_speed = 7500
@export var dash_velocity = 7500
var dash_count = 0
var preparing_dash = false
var dash_start_position = Vector2.ZERO
var dash_target = Vector2.ZERO
var direction = Vector2.ZERO
var is_dashing = false
var dash_time_elapsed = 0.0
var dash_duration = 0.5
var dash_decay = 0.9

var is_ready = true

signal dash_started
signal dash_ended

const COOLDOWN = 2.0

func start_dash():
	if preparing_dash:
		return
	dash_started.emit()
	preparing_dash = true
	is_ready = false
	
	animation_control.animation_state = animation_control.animation_status.DASH_INDICATE
	
	dash_start_position = RogueMast.global_position
	dash_target = control.target.global_position
	direction = (dash_target - dash_start_position).normalized()
	
	
	movement_control.rotation_locked = true
	movement_control.rotation_amount = direction.angle()
	
	dash_count += 1
	
	movement_control.rotation_amount = direction.angle()
	
	await attack_control.dash_indicator_step
	
	animation_control.animation_state = animation_control.animation_status.DASH
	preparing_dash = false
	is_dashing = true
	
	dash_velocity = dash_speed # Sets the dash varsiable speed to the initial speed
	audio.play_dash()
	dash_time_elapsed = 0.0 # Reset dash time

func update_dash(delta):
	RogueMast.hitbox_script.contact_damage = 50
	dash_time_elapsed += delta
	dash_velocity *= dash_decay
	movement_control.dash_velocity = direction * dash_velocity
	if dash_velocity < (250 + 400) or dash_time_elapsed > dash_duration: # terminates dash
		is_dashing = false
		movement_control.rotation_locked = false
		animation_control.animation_state = animation_control.animation_status.IDLE
		
		if dash_count < 5:
			movement_control.rotation_locked = false
			await get_tree().create_timer(0.025).timeout
			start_dash()
		
		else:
			dash_count = 0
			RogueMast.hitbox_script.contact_damage = 0
			dash_ended.emit()
			cooldown.start(COOLDOWN)
			animation_control.animation_state = animation_control.animation_status.IDLE

func _physics_process(delta: float) -> void:
	if is_dashing:
		update_dash(delta)


func _on_cooldown_timeout() -> void:
	is_ready = true


func _on_dash_indicator_frame_changed() -> void:
	audio.dash_indicator.play()
