extends Node

@onready var hitsound = $Hitsound

func get_pitch_modifier():
	var modifer = randf_range(0.95, 1.05)
	return modifer

func play_hitsound():
	hitsound.pitch_scale = get_pitch_modifier()
	hitsound.play()
