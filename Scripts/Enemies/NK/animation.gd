extends Node2D

@onready var controller = %Controllers
@onready var sprite = $Sprite
@onready var movement = %Movement_Rotation

@onready var particles = $Sprite/GPUParticles2D
@onready var particles2 = $Sprite/GPUParticles2D2

func _ready() -> void:
	play_animation("Idle")

func play_animation(animation):
	sprite.play(animation)

func play_particles():
	particles.emitting = true

func play_particles2():
	particles2.emitting = true

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if movement.movement_locked == false and controller.target != null:
		sprite.rotation = get_angle_to(controller.target.global_position)
