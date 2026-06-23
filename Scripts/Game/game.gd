extends Node2D
@onready var music = $AudioStreamPlayer
func spawn_3():
	var new_mob = preload("res://Scenes/Enemies/RogueMast/RogueMast.tscn").instantiate()
	add_child(new_mob)
	new_mob.global_position = Vector2.ZERO

func _ready() -> void:
	music.play()

func _physics_process(_delta: float) -> void:
	if Input.is_action_just_pressed("Debug"):
		spawn_3()
		
# 1 - Enemy Layer
# 2 - Projectile Layer
# 8 - Ally Layer
