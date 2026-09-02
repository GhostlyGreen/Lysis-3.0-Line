class_name audio
extends Node

@onready var hitsound = $Hitsound

func get_pitch_modifier():
	var modifer = randf_range(0.95, 1.05)
	return modifer

func play_sound(sound):
	sound.pitch_scale = get_pitch_modifier()
	sound.play()

func play_raw_sound(sound):
	sound.play()
