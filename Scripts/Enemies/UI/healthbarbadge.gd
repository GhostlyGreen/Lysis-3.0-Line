extends Healthbar

@onready var text = $"../StatusCombo/Label"

var damage: float

func _set_health(new_health):
	if not is_node_ready():
		call_deferred("_set_health", new_health)
		return
	
	var prev_health = health
	health = clamp(new_health, 0, max_value)
	value = health

	if health < prev_health:
		timer.stop()     # reset delay
		timer.start()
		damage = -(damagebar.value - value)
		text.text = str(damage) 
		text.visible = true
	elif health > prev_health:
		# Healing should immediately sync
		damagebar.value = health

func _on_timer_timeout() -> void:
	damagebar.value = health
	damage = 0
	text.visible = false
