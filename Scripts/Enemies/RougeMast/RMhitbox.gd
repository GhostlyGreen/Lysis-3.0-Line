extends EHitbox


func _ready():
	super()
	collision_layer = 1
	collision_mask = 8 | 7
	add_to_group("Poisonable")
	contact_damage = 0
