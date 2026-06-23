extends PanelContainer

@onready var player = $"../../../../../../../.."
@onready var Shift_cooldown = player.get_node("Logic/StaminaRegen")

@onready var label =  $MarginContainer/Shift/Label
@onready var image = $MarginContainer/Shift/TextureRect

@onready var cooldown_visual = $MarginContainer/Shift/TextureRect/ProgressBar
@onready var cooldown_label = $MarginContainer/Shift/TextureRect/ProgressBar/Label


func _ready():
	cooldown_visual.visible = false
	player.shiftOut.connect(_on_shift_out)
	Shift_cooldown.connect("timeout", on_shift_timer_timeout)

func _physics_process(_delta: float) -> void:
	if cooldown_visual.visible == true:
		var percentage = (Shift_cooldown.time_left / Shift_cooldown.wait_time) * 100
		cooldown_visual.value = percentage
		var time_left = snapped(Shift_cooldown.time_left, 0.1) 
		cooldown_label.text = str(time_left)

func _on_shift_out():
	cooldown_visual.visible = true
	image.self_modulate = Color(0.652, 0.652, 0.652, 1.0)
	label.self_modulate = Color(0.652, 0.652, 0.652, 1.0)

func on_shift_timer_timeout():
	cooldown_visual.visible = false
	image.self_modulate = Color(1.0, 1.0, 1.0, 1.0)
	label.self_modulate = Color(1.0, 1.0, 1.0, 1.0)
