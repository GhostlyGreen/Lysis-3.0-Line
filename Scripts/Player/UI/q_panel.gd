extends PanelContainer

@onready var player = $"../../../../../../../.."
@onready var qCooldown = player.get_node("Logic/MitosisCooldown")

@onready var label =  $MarginContainer/Q/Label
@onready var image = $MarginContainer/Q/TextureRect

@onready var cooldown_visual = $MarginContainer/Q/TextureRect/ProgressBar
@onready var cooldown_label = $MarginContainer/Q/TextureRect/ProgressBar/Label


func _ready():
	#if not player.MOut.is_connected(_on_q_out):
		#player.MOut.connect(_on_q_out)
	#if not qCooldown.is_connected("timeout", on_q_timer_timeout):
		#qCooldown.connect("timeout", on_q_timer_timeout)
	cooldown_visual.visible = false


func _physics_process(_delta: float) -> void:
	var on_cooldown = qCooldown.time_left > 0.0

	cooldown_visual.visible = on_cooldown
	cooldown_label.visible = on_cooldown

	if on_cooldown:
		var time_left
		var percentage = (qCooldown.time_left / qCooldown.wait_time) * 100.0
		cooldown_visual.value = percentage

		if qCooldown.time_left > 10.0:
			time_left = snapped(qCooldown.time_left, 1)
		else:
			time_left = snapped(qCooldown.time_left, 0.1)

		cooldown_label.text = str(time_left)

		image.self_modulate = Color(0.652, 0.652, 0.652)
		label.self_modulate = Color(0.652, 0.652, 0.652)
	else:
		image.self_modulate = Color.WHITE
		label.self_modulate = Color.WHITE
