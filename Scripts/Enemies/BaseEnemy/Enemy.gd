class_name Enemy
extends CharacterBody2D

@onready var stats = %Stats
@onready var movement = %Movement_Rotation
func _ready() -> void: # Enemy Inital setup 
	stats.Died.connect(_on_death)

func _on_death(): # Death Logic
	queue_free()
