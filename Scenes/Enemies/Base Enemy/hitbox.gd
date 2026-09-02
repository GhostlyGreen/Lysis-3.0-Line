extends EHitbox


func _ready():
	super()
	global_position = owner.global_position
	collision_layer = 1
	collision_mask = 8 | 7
	add_to_group("Poisonable")
