extends ItemEffect
class_name ProcItem

@export_group("Configuration")
@export_range(0.0, 1.0) var proc_chance       : float
@export_range(0.0, 1.0) var proc_per_stack    : float
@export                 var number_of_effects : float = 1

@export                 var scene             : PackedScene
@export                 var value             : float
@export                 var value_per_stack   : float

var proc_value


func get_proc_chance(stacks: int) -> float:
	return clampf(
		proc_chance + proc_per_stack * (stacks - 1),
		0.0,
		1.0
	)

func get_value(stacks: int):
	var new_value = value + value_per_stack * (stacks - 1)
	return new_value

func activate(player: Node, stacks: int, damage :float) -> void: # Not sure im going to use this
	for i in range(number_of_effects):
		player.spawn_proc_projectile(scene, get_value(stacks), damage)
