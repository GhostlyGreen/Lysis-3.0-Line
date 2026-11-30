extends Node

@onready var stats = %Stats

var items : Dictionary[Item, int] = {}
# You may also need base item class here, not sure

signal items_changed

func _ready():
	items_changed.connect(_on_items_changed)
func add_item(item: Item):
	if item == null:
		return

	items[item] = items.get(item, 0) + 1
	items_changed.emit()
func _on_items_changed():
	# Reset modifiers
	stats.speed_multiplier = 1.0
	stats.speed_additive = 0.0

	stats.dash_multiplier = 1.0
	stats.dash_additive = 0.0

	stats.dash_duration_multiplier = 1.0
	stats.dash_duration_additive = 0.0

	stats.health_multiplier = 1.0
	stats.health_additive = 0.0

	stats.health_regen_multiplier = 1.0
	stats.health_regen_additive = 0.0

	stats.base_attack_cooldown_multiplier = 1.0
	stats.M2_cooldown_multiplier = 1.0
	stats.stamina_cooldown_multiplier = 1.0
	stats.R_cooldown_multiplier = 1.0
	stats.M_cooldown_multiplier = 1.0
	stats.global_cooldown_multiplier = 1.0

	stats.M2_charges_additive = 0
	stats.R_charges_additive = 0
	stats.stamina_additive = 0
	stats.M_charges_additive = 0

	# Recalculate item effects
	for item in items:

		for i in items[item]:

			# Multiplicative effects
			if not item.effector1.is_empty():
				stats.set(
					item.effector1,
					stats.get(item.effector1) * item.float_value1
				)

			if not item.effector2.is_empty():
				stats.set(
					item.effector2,
					stats.get(item.effector2) * item.float_value2
				)

			if not item.effector3.is_empty():
				stats.set(
					item.effector3,
					stats.get(item.effector3) * item.float_value3
				)

			# Additive effects
			if not item.effector4.is_empty():
				stats.set(
					item.effector4,
					stats.get(item.effector4) + item.int_value
				)

			# Boolean effects
			if not item.effector5.is_empty():
				stats.set(item.effector5, item.bool_value)

	stats.update_cooldowns()
