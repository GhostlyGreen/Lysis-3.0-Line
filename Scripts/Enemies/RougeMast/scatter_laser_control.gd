class_name ScatterLaser
extends Node2D

@onready var warmup_timer = $ScatterLaserWarmup
@onready var duration_timer = $ScatterLaserTimer
@onready var cooldown_timer = $ScatterLaserCooldown

@onready var control = %Controllers

@onready var scatter_laser = %ScatterLaser
@onready var scatter_indicator = %ScatterIndicator
@onready var shooting_point = %ShootingPoint

@onready var movement_control = %MovementControl
@onready var animation_control = %AnimationControl
@onready var audio = %Audio

signal scatter_laser_started
signal scatter_laser_finished

@export var warmup = 2.0
@export var duration = 6.0
@export var cooldown = 20.0

var is_ready = true
var boss 
var active = false
var recoil_velocity = 0

const TIME_BETWEEN_SCATTERS = 0.075

signal animation_step
func initialize(owner_boss):
	boss = owner_boss

func start_laser():
	if active or not is_ready:
		return
	
	movement_control.base_speed_multiplier = 0.75
	active = true
	is_ready = false
	warmup_timer.start(warmup)
	animation_control.animation_state = animation_control.animation_status.SCATTER_INDICATE
	audio.play_scatter_indicator()

func spawn_laser(spread_degrees):
	var laser_instance = scatter_laser.duplicate()
	laser_instance.position = Vector2.ZERO
	laser_instance.rotation = spread_degrees
	shooting_point.add_child(laser_instance) # parented to shooting point
	
	laser_instance.is_casting = true
	audio.play_burst_laser()
	await get_tree().create_timer(0.5).timeout
	laser_instance.call_deferred("queue_free")

func recoil(amount: float):
	var backward = -Vector2.RIGHT.rotated(shooting_point.global_rotation)
	recoil_velocity = backward * amount
	movement_control.recoil_velocity = recoil_velocity

func _on_scatter_laser_warmup_timeout() -> void:
	movement_control.rotation_locked = true
	animation_control.animation_state = animation_control.animation_status.OPEN
	await animation_step
	scatter_laser_started.emit()
	
	
	scatter_indicator.visible = false
	var center_angle = 0
	spawn_laser(center_angle)
	spawn_laser((center_angle) - deg_to_rad(randf_range(0, 1)))
	recoil(500)
	await get_tree().create_timer(TIME_BETWEEN_SCATTERS).timeout
	spawn_laser((center_angle) + deg_to_rad(randf_range(0, 1)))
	recoil(500)
	await get_tree().create_timer(TIME_BETWEEN_SCATTERS).timeout
	spawn_laser((center_angle) + deg_to_rad(randf_range(1, 2.5)))
	recoil(500)
	await get_tree().create_timer(TIME_BETWEEN_SCATTERS).timeout
	spawn_laser((center_angle) - deg_to_rad(randf_range(1, 2.5)))
	recoil(500)
	recoil(2250)
	

	active = false
	cooldown_timer.start()
	movement_control.base_speed_multiplier = 1.0 
	scatter_laser_finished.emit()
	await get_tree().create_timer(0.55).timeout
	animation_control.animation_state = animation_control.animation_status.CLOSE
	movement_control.rotation_locked = false

func _on_scatter_laser_cooldown_timeout() -> void:
	is_ready = true

func _on_animated_sprite_2d_animation_finished() -> void:
	animation_step.emit()


func _on_scatter_laser_timer_timeout() -> void:
	pass # Replace with function body.
