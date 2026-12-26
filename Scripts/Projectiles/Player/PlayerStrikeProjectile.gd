extends Projectile
class_name player_strike_projectile

@export var collision : CollisionShape2D

@export var size      : float
@export var color     : Color

var min_size          : float = 5.0

var target            : CharacterBody2D
var explosion_tween   : Tween

func _physics_process(_delta: float) -> void:
	if is_instance_valid(target):
		global_position      = target.global_position
func explode():
	pass
