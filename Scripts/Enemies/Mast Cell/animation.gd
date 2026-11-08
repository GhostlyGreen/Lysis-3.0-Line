extends Node2D

@onready var sprite = $Sprite
@onready var dash_indicator = $"../../Combat/Hitboxes/ShootingPoint/Dash Indicator"

@onready var controller = %Controllers
@onready var movement = %Movement_Rotation
@onready var audioplayer = %Audio

@onready var shootingPoint = %ShootingPoint
@onready var hitbox = $"../../Combat/Hitboxes/Hitbox/CollisionShape2D"
@onready var firing_hitbox = $"../../Combat/Hitboxes/FiringHitbox/CollisionShape2D"

@onready var animation = %Animation1

signal indicator_step
signal step

enum AnimationStates {IDLE, OPEN, CLOSE, INDICATE, DASH, COOLDOWN, CHARGE}
var animation_state: AnimationStates = AnimationStates.IDLE:
	set(value):
		if animation_state == value:
			return
		animation_state = value
		_on_animation_state_changed(value)

func _on_animation_state_changed(state: AnimationStates) -> void:
	match state:
		AnimationStates.IDLE:
			animation.play("Mast/Idle")
		AnimationStates.OPEN:
			animation.play("Mast/Open")
			hitbox.disabled = true
			firing_hitbox.disabled = false
		AnimationStates.CLOSE:
			animation.play("Mast/Close")
			hitbox.disabled = false
			firing_hitbox.disabled = true
		AnimationStates.INDICATE:
			dash_indicator.visible = true
			dash_indicator.play("default")
			animation.play("Mast/Idle")
		AnimationStates.DASH:
			dash_indicator.visible = false
			dash_indicator.pause()
			animation.play("Mast/Dash")

func _process(_delta: float) -> void:
	if movement.movement_locked == false and movement.rotation_locked == false:
		sprite.rotation = get_angle_to(controller.target.global_position)
		shootingPoint.rotation = get_angle_to(controller.target.global_position)

func _on_dash_indicator_animation_finished() -> void:
	indicator_step.emit()


func _on_sprite_animation_finished() -> void:
	step.emit()


func _on_dash_indicator_frame_changed() -> void:
	audioplayer.play_raw_sound(audioplayer.dash_indicator)
