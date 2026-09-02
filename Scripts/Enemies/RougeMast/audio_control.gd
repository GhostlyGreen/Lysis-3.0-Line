extends Node2D

@onready var dash_indicator = $DashIndicator
@onready var scatter_indicator = $RmcScatterIndicator
@onready var sweep_indicator = $RmcSweepIndicator
@onready var sustain_indicator = $RmcSustainIndicator

@onready var hitsound = $Hitsound

@onready var Dash = $RmcDash
@onready var Burst = $BurstLaser
@onready var Sweep = $SweepLaser
@onready var Sustain = $SustainLaser

func play_sound(sound):
	sound.pitch_scale = get_modifier()
	sound.play()

func play_dash_indicator():
	dash_indicator.play()
func play_scatter_indicator():
	scatter_indicator.play()
func play_sweep_indicator():
	sweep_indicator.play()
func play_sustain_indicator():
	sustain_indicator.play()

func get_modifier():
	var modifier
	modifier = randf_range(.95, 1.05)
	return modifier

func play_dash():
	Dash.pitch_scale = get_modifier()
	Dash.play()
func play_burst_laser():
	Burst.pitch_scale = get_modifier()
	Burst.play()
func play_sweep_laser():
	Sweep.pitch_scale = get_modifier()
	Sweep.play()
func play_sustain_laser():
	Sustain.pitch_scale = get_modifier()
	Sustain.play()
