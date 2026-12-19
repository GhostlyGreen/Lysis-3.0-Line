class_name Projectile
extends Area2D

@export_category("Core Values")
@export var player_projectile = false
@export var proc_coefficient: float = 1.0
@export var pierce_cap = 2
@export var damage      = 10.0
@export var damage_mult = 1.0
@export var speed = 2000
@export var max_speed = 3000
@export var max_range = 1250

var travelled_distance = 0
var pierce_count = 0

func _ready() -> void:
	add_to_group("Marking")
	set_collision_layer_value(2, true)
	set_collision_layer_value(7, true)
	set_collision_mask_value(1, true)

func _on_hitbox_remove_mother_projectile() -> void:
	queue_free()
	# When something triggers the remover mother projectile signal (I.E Pierce cap, delete projectile)
