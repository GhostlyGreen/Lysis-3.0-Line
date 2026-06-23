class_name SweepLaser
extends Node2D

@onready var warmup_timer = $SweepLaserWarmup
@onready var duration_timer = $SweepLaserTimer
@onready var cooldown_timer = $SweepLaserCooldown

@onready var sweep_laser = %SweepLaser
@onready var sweep_indicator = %SweepIndicator
@onready var shooting_point = %ShootingPoint

@onready var movement_control = %MovementControl
@onready var animation_control = %AnimationControl
@onready var audio = %Audio

signal sweep_laser_started
signal sweep_laser_finished

@export var warmup = 0.65
@export var duration = 0.8
@export var cooldown = 10.0

var sweep_rotation_speed = deg_to_rad(80)

var is_ready = true
var boss 
var active = false
var firing = false
var direction
var recoil_velocity = 0
var rotating = false

const TIME_BEFORE_ROTATE = 0.25

signal animation_step

func initialize(owner_boss):
	boss = owner_boss

func start_laser():
	if active or not is_ready:
		return
	
	active = true
	is_ready = false
	var random = randf()
	if random >= 0.5:
		direction = Vector2.RIGHT
		sweep_indicator.flip_v = true
	else:
		direction = Vector2.LEFT
		sweep_indicator.flip_v = false
	warmup_timer.start(warmup)
	animation_control.animation_state = animation_control.animation_status.SWEEP_INDICATE
	audio.play_sweep_indicator()

func recoil(amount: float):
	var backward = -Vector2.RIGHT.rotated(shooting_point.global_rotation)
	recoil_velocity = backward * amount
	movement_control.recoil_velocity = recoil_velocity

func _on_sweep_laser_warmup_timeout() -> void:
	animation_control.animation_state = animation_control.animation_status.OPEN
	await animation_step
	sweep_laser_started.emit()
	audio.play_sweep_laser()
	sweep_indicator.visible = false
	if sweep_laser.is_casting != true:
		movement_control.movement_locked = true
		sweep_laser.is_casting = true
		duration_timer.start(duration)
		firing = true
		await get_tree().create_timer(TIME_BEFORE_ROTATE).timeout
		rotating = true

func _physics_process(_delta: float) -> void:
	if rotating:
		movement_control.sweep_rotation = sweep_rotation_speed * direction.x

func _on_sweep_laser_timer_timeout() -> void:
	active = false
	firing = false
	rotating = false
	animation_control.animation_state = animation_control.animation_status.IDLE
	movement_control.movement_locked = false
	movement_control.sweep_rotation = 0.0
	sweep_laser.is_casting = false
	sweep_laser_finished.emit()
	cooldown_timer.start(cooldown)

func _on_sweep_laser_cooldown_timeout() -> void:
	is_ready = true

func _on_animated_sprite_2d_animation_finished() -> void:
	animation_step.emit()
