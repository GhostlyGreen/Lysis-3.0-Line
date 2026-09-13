class_name Enemy
extends CharacterBody2D

@onready var stats = %Stats
@onready var movement = %Movement_Rotation
func _ready() -> void: # Enemy Inital setup 
	stats.Died.connect(_on_death)

func _on_death(): # Death Logic
	var tween = create_tween()
	tween.set_trans(Tween.TRANS_SINE)
	tween.set_ease(Tween.EASE_OUT)
	tween.set_parallel(true)
	
	tween.tween_property(self, "modulate:a", 0, 0.5)
	tween.tween_property(self, "scale", 0.15, 0.5)
	await tween.finished
	queue_free()
