extends PanelContainer

@onready var player = $"../../../../../../../.."
@onready var R_cooldown = player.get_node("Logic/RCooldown")

@onready var label =  $MarginContainer/R/Label
@onready var image = $MarginContainer/R/TextureRect

@onready var cooldown_visual = $MarginContainer/R/TextureRect/ProgressBar
@onready var cooldown_label = $MarginContainer/R/TextureRect/ProgressBar/Label


func _ready():
	cooldown_visual.visible = false
	player.rOut.connect(_on_r_out)
	R_cooldown.connect("timeout", on_r_timer_timeout)

func _physics_process(_delta: float) -> void:
	if cooldown_visual.visible == true:
		var percentage = (R_cooldown.time_left / R_cooldown.wait_time) * 100
		cooldown_visual.value = percentage
		var time_left = snapped(R_cooldown.time_left, 0.1) 
		cooldown_label.text = str(time_left)

func _on_r_out():
	cooldown_visual.visible = true
	image.self_modulate = Color(0.652, 0.652, 0.652, 1.0)
	label.self_modulate = Color(0.652, 0.652, 0.652, 1.0)

func on_r_timer_timeout():
	cooldown_visual.visible = false
	image.self_modulate = Color(1.0, 1.0, 1.0, 1.0)
	label.self_modulate = Color(1.0, 1.0, 1.0, 1.0)
