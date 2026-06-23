extends PHitbox

func _ready() -> void:
	collision_mask = 8 # Player Layer
	collision_layer = 2 # Projectile Layer
	monitorable = true
	monitoring = true
