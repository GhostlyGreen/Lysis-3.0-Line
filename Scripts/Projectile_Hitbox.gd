# --- This script handles colision detection for player projectiles, including deleting the projectile --- #
class_name PHitbox
extends Area2D

@export var damage = 1
@export var pierce_count = 0
@export var pierce_cap = 2
@export var damage_type = Enums.enemy_damage_type.projectile

var enemies_hit = []


func _ready() -> void:
	area_entered.connect(_on_area_entered) # Connects signal
	add_to_group("Marking")
	collision_mask = 1 # Enemy Layer
	collision_layer = 7 # Projectile Layer
	monitorable = true
	monitoring = true

func _on_area_entered(area):
	print("1")
	if area is EHitbox and area not in enemies_hit:
	# Can the object colide with projectile, and has it not already done so?
		enemies_hit.append(area)
		print("2")
		# add to enemies hit

		if enemies_hit.size() >= pierce_cap:
		# if number of enemies hit is greater than pierce caps
			get_parent().queue_free()
			# delete projectile
