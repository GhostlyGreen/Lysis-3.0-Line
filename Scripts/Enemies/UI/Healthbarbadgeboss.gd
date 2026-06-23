extends Healthbar

@onready var text = $"../../StatusCombo/Combo"
@onready var HpDisplay = $Label
var damage: float
var combo: int
func _set_health(new_health):
	var prev_health = health
	health = clamp(new_health, 0, max_value)
	value = health
	HpDisplay.text = str(health) + " / " + str(max_value)

	if health < prev_health:
		combo += 1
		timer.stop()     # reset delay
		timer.start()
		damage = -(damagebar.value - value)
		text.text = "x" + str(combo) + " | " + str(damage)
		text.visible = true
	elif health > prev_health:
		damagebar.value = health

func _on_timer_timeout() -> void:
	damagebar.value = health
	damage = 0
	combo = 0
	text.visible = false
