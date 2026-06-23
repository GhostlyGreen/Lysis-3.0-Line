# --- Defines properties of enemy hitboxes, including recieving damage --- #
class_name EHitbox
extends Area2D

@export var damage = 20
@export var contact_damage = 15

var damage_type = Enums.enemy_damage_type.contact





func _ready() -> void:
	area_entered.connect(on_area_entered)
	add_to_group("Enemy")
	monitoring = true
	monitorable = true
	collision_layer = 1
	collision_mask = 8 | 7

func on_area_entered(area: Area2D) -> void:
	if area is PHitbox and not area.is_in_group("Enemy"):
		owner.take_damage(area.damage)
		if area.is_in_group("Poisoning"):
			owner.is_poisoned = true
			owner.apply_poison()
		
		if area.is_in_group("Marking"):
			if owner.has_method("apply_mark"):
				GameManager.apply_mark(owner)
