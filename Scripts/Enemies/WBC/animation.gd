extends Node2D

@onready var sprite = $Sprite
@onready var movement = %Movement_Rotation
@onready var dash_particles = $Sprite/GPUParticles2D
@onready var charge_particles = $Sprite/GPUParticles2D2
# Called when the node enters the scene tree for the first time.

func _ready() -> void:
	play_animation("Idle")

func play_animation(animation):
	sprite.play(animation)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	if movement.movement_locked == false:
		sprite.rotation = owner.velocity.angle()

func show_dash_particles():
	dash_particles.emitting = true
func hide_dash_particles():
	dash_particles.emitting = false

func play_charge_particles():
	charge_particles.emitting = true
