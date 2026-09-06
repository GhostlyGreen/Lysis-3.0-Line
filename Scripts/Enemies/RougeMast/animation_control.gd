extends Node2D

@onready var RMC = $"../.."
@onready var control = %Controllers
@onready var sprite = $AnimatedSprite2D
@onready var Dash_indicator = %DashIndicator
@onready var Scatter_indicator = %ScatterIndicator
@onready var Sweep_indicator = %SweepIndicator
@onready var Sustain_indicator = $SustainIndicator

@onready var hitbox = $"../../Combat/Hitboxes/Hitbox/CollisionShape2D"
@onready var firing_hitbox = $"../../Combat/Hitboxes/FiringHitbox/CollisionShape2D"

enum animation_status 
{IDLE, 
OPEN, 
CLOSE, 
DASH_INDICATE, 
SCATTER_INDICATE, 
SWEEP_INDICATE, 
SUSTAIN_INDICATE, 
DASH}

var animation_state: animation_status = animation_status.IDLE
func _physics_process(_delta: float) -> void:
	global_position = RMC.global_position
	global_rotation = RMC.global_rotation
	
	Sustain_indicator.global_position = control.target.global_position
	Sustain_indicator.global_rotation = 0.0
	
	match animation_state:
		animation_status.IDLE:
			sprite.play("Idle")
			firing_hitbox.disabled = true
			hitbox.disabled = false
		animation_status.DASH_INDICATE:
			Dash_indicator.visible = true
			Dash_indicator.play("default")
		animation_status.DASH:
			Dash_indicator.visible = false
			Dash_indicator.frame = 0
		animation_status.SWEEP_INDICATE:
			Sweep_indicator.visible = true
		animation_status.SCATTER_INDICATE:
			Scatter_indicator.visible = true
		animation_status.SUSTAIN_INDICATE:
			Sustain_indicator.visible = true
		animation_status.OPEN:
			Sweep_indicator.visible = false
			Scatter_indicator.visible = false
			firing_hitbox.disabled = false
			hitbox.disabled = true
			if sprite.animation != "Open":
				sprite.play("Open")
		animation_status.CLOSE:
			if sprite.animation != "Close":
				sprite.play("Close")
			firing_hitbox.disabled = true
			hitbox.disabled = false


func _on_animated_sprite_2d_animation_finished() -> void:
	if sprite.animation == "Close":
		Sustain_indicator.visible = false
