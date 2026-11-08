extends Node2D

@onready var M1   = $M1
@onready var M2   = $M2
@onready var R    = $Rrelease
@onready var dash = $Dash

var M1sfx   = preload("res://Assets/Sounds/Player SFX/M1.wav")
var M2sfx   = preload("res://Assets/Sounds/Player SFX/M2.wav")
var Rsfx    = preload("res://Assets/Sounds/Player SFX/Rrelease.wav")
var dashsfx = preload("res://Assets/Sounds/Player SFX/Dash.mp3")

func play_sound(source, stream):
	source.pitch_scale = randf_range(0.95, 1.05)
	source.stream = stream
	source.play()
