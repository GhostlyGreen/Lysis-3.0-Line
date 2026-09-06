extends Healthbar

var tween3: Tween
@onready var main = $"../../../../.."
@onready var text = $"../../StatusCombo/Combo"
@onready var HpDisplay = $Label
var damage: float
var combo: int
func _set_health(new_health):
	var prev_health = health
	health = clamp(new_health, 0, max_value)

	HpDisplay.text = str(health) + " / " + str(max_value)

	value = health
	main.add_floating_label(str(damage), main.boss.global_position)
	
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
	if tween and tween.is_valid():
		tween.kill()
	tween = create_tween()
	tween.set_trans(Tween.TRANS_SINE)
	tween.set_ease(Tween.EASE_OUT)
	tween.tween_property(damagebar, "value", health, .25)
	damage = 0
	combo = 0
	text.visible = false
