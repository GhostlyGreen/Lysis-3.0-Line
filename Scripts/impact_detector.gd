extends PHitbox

@onready var colision_shape =  $Colision

func _ready():
	add_to_group("Poisoning")
	collision_layer = 7
	collision_mask = 1
func set_disabled(is_disabled: bool) -> void:
	colision_shape.set_deferred("disabled", is_disabled)
