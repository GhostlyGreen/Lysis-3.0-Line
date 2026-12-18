extends PlayerDropProjectile


func _physics_process(_delta: float) -> void:
	# Variables
	var multiplier = 0.95
	var Rotation = (PI/32)
	
	# Rotation
	Rotation *= multiplier 
	projectile_sprite.rotate(Rotation)
