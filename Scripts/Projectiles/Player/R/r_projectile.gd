extends PlayerDropProjectile


func _physics_process(_delta: float) -> void:
	var multiplier = 0.95
	var Rotation = (PI/16)
	
	Rotation *= multiplier 
	projectile_sprite.rotate(Rotation)
