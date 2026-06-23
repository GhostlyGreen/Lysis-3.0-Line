# --- Defines properties of enemy projectile hitboxes --- #
class_name EProjectileHitbox
extends Area2D

@export var damage = 20

var damage_type = Enums.enemy_damage_type.projectile

func _init() -> void:
	monitoring = true
	monitorable = true
	collision_layer = 1
	collision_mask = 2

func _ready() -> void:
	add_to_group("Enemy")
