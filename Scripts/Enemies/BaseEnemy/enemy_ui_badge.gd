extends Control

@export var label_settings:LabelSettings
@export var fade_color:Color
const LABEL_START_SIZE = 25

var tween:Tween

func add_floating_label(text:String, spawn_position:Vector2):
	
	# Create and setup the label
	var label = Label.new()
	label.text = text
	label.label_settings = label_settings
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.z_index = 10
	label.top_level = true
	label.global_position = (spawn_position + Vector2(0,-120))
	label.global_position.x -= label.size.x/2.0
	label.global_position.y -= label.size.y
	add_child(label)
	
	# speed up the previous animation (if any)
	if tween and tween.is_running():
		tween.set_speed_scale(3.0)
	
	tween = create_tween()
	tween.set_parallel(true) # all parallel by default now
	
	# Move the label up and on a random side
	var x = randf_range(-200, 200)
	var y = -400.0
	
	tween.tween_property(label,"position:x", x, 1.0).as_relative()

	tween.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	tween.tween_property(label,"position:y", y, 1.0).as_relative()

	# Change the label color and fade it out
	tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	
	tween.tween_property(label, "modulate", fade_color, 0.5).set_delay(0.25)
	tween.tween_property(label, "self_modulate:a", 0.0, 0.4).set_delay(0.25)
	
	# chain() is the opposite of parallel()
	tween.chain().tween_callback(label.queue_free) # delete label
