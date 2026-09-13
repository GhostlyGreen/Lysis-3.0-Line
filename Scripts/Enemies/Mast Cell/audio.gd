extends audio

@onready var fx = $AudioStreamPlayer2D
@onready var indicator = $MastIndicator
@onready var laser = $Laser

@onready var dash = $Dash
@onready var dash_indicator = $DashIndicator

var wind = preload("res://Assets/Sounds/EnemySFX/Mast/wind.mp3")

func play_wind():
	fx.stream = wind
	fx.pitch_scale = get_pitch_modifier()
	fx.play()
