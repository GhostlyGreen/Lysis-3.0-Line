# --- This script handles colision detection for player projectiles, including deleting the projectile --- #
class_name PHitbox
extends Area2D

@export var damage = 1
@export var pierce_count = 0
@export var pierce_cap = 2
@export var damage_type = Enums.enemy_damage_type.projectile

var enemies_hit = []


func _ready() -> void:
	#area_entered.connect(_on_area_entered) # Connects signal
	add_to_group("Marking")
	collision_mask = 1 # Enemy Layer
	collision_layer = 7 # Projectile Layer
	monitorable = true
	monitoring = true
