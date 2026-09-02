extends ProgressBar
class_name  Healthbar
@onready var damagebar = $Damagebar
@onready var restrict = $Restrictivebar
@onready var timer = $Timer

var health := 0.0 : set = _set_health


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
	elif health > prev_health:
		# Healing should immediately sync
		damagebar.value = health

func init_health(_health):
	if not is_node_ready():
		call_deferred("init_health", _health)
		return
	max_value = _health
	health = _health
	value = health
	damagebar.max_value = max_value
	damagebar.value = health
	restrict.value = 0

func _on_timer_timeout() -> void:
	damagebar.value = health


func _on_player_cleaved(amount) -> void:
	if restrict:
		restrict.max_value = max_value
		restrict.value = (max_value/amount)


func _on_miotic_debuff_timeout() -> void:
	restrict.value = 0
