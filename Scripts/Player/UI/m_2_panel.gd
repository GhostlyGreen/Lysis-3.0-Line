extends PanelContainer

@onready var player = $"../../../../../../../.."
@onready var M2Cooldown = player.get_node("Logic/M2Cooldown")

@onready var label =  $MarginContainer/M2/Label
@onready var image = $MarginContainer/M2/TextureRect

@onready var cooldown_visual = $MarginContainer/M2/TextureRect/ProgressBar
@onready var cooldown_label = $MarginContainer/M2/TextureRect/ProgressBar/Label


func _ready():
	cooldown_visual.visible = false
	player.m2Out.connect(_on_m2_out)
	M2Cooldown.connect("timeout", on_M2_timer_timeout)

func _physics_process(_delta: float) -> void:
	if cooldown_visual.visible == true:
		var percentage = (M2Cooldown.time_left / M2Cooldown.wait_time) * 100
		cooldown_visual.value = percentage
		var time_left = snapped(M2Cooldown.time_left, 0.1) 
		cooldown_label.text = str(time_left)

func _on_m2_out():
	cooldown_visual.visible = true
	image.self_modulate = Color(0.652, 0.652, 0.652, 1.0)
	label.self_modulate = Color(0.652, 0.652, 0.652, 1.0)

func on_M2_timer_timeout():
	cooldown_visual.visible = false
	image.self_modulate = Color(1.0, 1.0, 1.0, 1.0)
	label.self_modulate = Color(1.0, 1.0, 1.0, 1.0)
