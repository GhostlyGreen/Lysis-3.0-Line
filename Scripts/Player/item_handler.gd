extends Node

@onready var shooting_point = %ShootingPoint
@onready var stats          = %Stats
@onready var items          = %ItemInventory
@onready var item_handler   = self

func spawn_proc_projectile(scene, multiplier, damage) -> void:
	var projectile = scene.instantiate()
	projectile.player_projectile = true
	projectile.damage = multiplier * damage
	projectile.player = self

	get_tree().current_scene.add_child(projectile)
	projectile.global_transform = shooting_point.global_transform

	projectile.global_position = shooting_point.global_position
	projectile.global_rotation = shooting_point.global_rotation
