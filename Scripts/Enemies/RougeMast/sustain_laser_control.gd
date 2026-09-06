class_name SustainLaser
extends Node2D

@onready var warmup_timer = $SustainLaserWarmup
@onready var duration_timer = $SustainLaserTimer
@onready var cooldown_timer = $SustainLaserCooldown

@onready var control = %Controllers

@onready var sustain_laser = %SustainLaser

@onready var shooting_point = %ShootingPoint

@onready var movement_control = %MovementControl
@onready var animation_control = %AnimationControl
@onready var audio = %Audio
signal sustain_laser_started
signal sustain_laser_finished

@export var warmup = 4.0
@export var duration = 6.0
@export var cooldown = 20.0

var is_ready = true
@onready var boss = $"../../.."
var firing = false
var active = false
var recoil_velocity = 0
var unlocked = false

signal animation_step

func initialize(owner_boss):
	boss = owner_boss

func start_laser():
	if active or is_ready == false:
		return
	
	movement_control.base_speed_multiplier = 0.25
	
	is_ready = false
	active = true
	animation_control.animation_state = animation_control.animation_status.SUSTAIN_INDICATE
	audio.play_sustain_indicator()
	warmup_timer.start(warmup)

func track_target(delta):
	var rotation_rate = PI/3.5
	var angle = boss.get_angle_to(control.target.global_position)
	if angle > 0:
		movement_control.sustain_rotation = rotation_rate
	else:
		movement_control.sustain_rotation = -rotation_rate
	recoil(1*delta)

func _physics_process(delta: float) -> void:
	if not active:
		return
	
	track_target(delta)

func recoil(amount: float):
	var backward = -Vector2.RIGHT.rotated(shooting_point.global_rotation)
	recoil_velocity = backward * amount
	movement_control.recoil_velocity = recoil_velocity

func _on_sustain_laser_timer_timeout() -> void:
	animation_control.animation_state = animation_control.animation_status.CLOSE
	await animation_step
	movement_control.movement_locked = false
	sustain_laser.is_casting = false
	firing = false
	active = false
	animation_control.animation_state = animation_control.animation_status.IDLE
	movement_control.base_speed_multiplier = 1.0
	sustain_laser_finished.emit()
	cooldown_timer.start(cooldown)

func _on_sustain_laser_cooldown_timeout() -> void:
	is_ready = true


func _on_animated_sprite_2d_animation_finished() -> void:
	animation_step.emit()


func _on_sustain_laser_warmup_timeout() -> void:
	animation_control.animation_state = animation_control.animation_status.OPEN
	await animation_step
	firing = true
	sustain_laser.is_casting = true
	duration_timer.start(duration)
	audio.play_sustain_laser()
	sustain_laser_started.emit()
	movement_control.movement_locked = true
