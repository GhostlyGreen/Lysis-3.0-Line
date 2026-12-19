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

	stats.number_of_m1_projectiles = 1

	for item: Item in items:
		var stacks: int = items[item]

		for effect: ItemEffect in item.effects:

			if effect == null:
				continue

			# Skip proc-based effects
			if effect is ProcItem:
				continue

			# Skip effects without a configured stat
			if effect.stat_name.is_empty():
				continue

			effect.apply(stats, stacks)

	stats.update_cooldowns()
