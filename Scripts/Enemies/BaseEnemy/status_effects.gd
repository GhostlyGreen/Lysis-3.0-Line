class_name status_effects
extends Node


@onready var stats = %Stats


### ------------------------ POISON START ------------------------ ###
@onready var poisonTick = $PoisonTick
@onready var poisonTimer = $Poison
var is_poisoned := false

func apply_poison(duration: float = 8.0):
	if not stats.poisonable:
		return

	if not is_poisoned:
		is_poisoned = true
		poisonTick.start()

	poisonTimer.start(duration)

func _on_poison_timeout() -> void:
	is_poisoned = false # Stop poison effect
	poisonTick.stop() # Stop poison damage

func _on_poison_tick_timeout() -> void:
	var poison_damage = stats.max_health * 0.01
	if stats.health <= 0.01 * stats.max_health:
		poison_damage = 0.0
	stats.take_damage(poison_damage) # take poison damage

### ------------------------ MARK START ------------------------ ###
var marked = false

func _on_mark_applied():
	if marked == true:
		marked = false

func apply_mark():
	marked = true
func remove_mark():
	marked = false


# Called every frame. 'delta' is the elapsed time since the previous frame.
#func _process(delta: float) -> void:
	#pass
