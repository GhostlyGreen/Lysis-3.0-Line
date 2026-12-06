extends Node

@onready var flight = $flight
@onready var start  = $Start_End

var hover = preload("res://Assets/Sounds/ItemSFX/Rare/axeHover.wav")
var throw = preload("res://Assets/Sounds/ItemSFX/Rare/axethrow.wav")
var hit   = preload("res://Assets/Sounds/ItemSFX/Rare/axeHit.wav")

func play_sound(source, stream):
	source.pitch_scale = randf_range(0.95, 1.05)
	source.stream = stream
	source.play()
