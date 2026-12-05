extends Resource
class_name ItemEffect

enum EffectType {
	ADDITIVE,
	MULTIPLICATIVE,
	BOOLEAN
}

@export_group("Configuration")
@export var stat_name: String

@export_enum("Additive", "Multiplicative", "Boolean", "Other")
var effect_type: int = EffectType.MULTIPLICATIVE

@export_group("Initial Effect")
@export var initial_value: float = 0.0
@export var initial_bool: bool = true

@export_group("Stacking Effect")
@export var stack_value: float = 0.0
@export var stack_bool: bool = true


func apply(stats: Object, stacks: int) -> void:

	if stacks <= 0:
		return

	match effect_type:

		EffectType.ADDITIVE:
			var current = stats.get(stat_name)
			var result = current + initial_value
			result += stack_value * (stacks - 1)
			stats.set(stat_name, result)

		EffectType.MULTIPLICATIVE:
			var current = stats.get(stat_name)
			var result = current * initial_value
			result *= pow(stack_value, stacks - 1)
			stats.set(stat_name, result)

		EffectType.BOOLEAN:
			stats.set(stat_name, initial_bool)
