extends Node2D
@onready var music = $AudioStreamPlayer
func spawn_3():
	#var new_mob = preload("res://Scenes/Enemies/WBC/WhiteBloodCell.tscn").instantiate()
	#var new_mob2 = preload("res://Scenes/Enemies/NK/nk_cell.tscn").instantiate()
	var new_mob3 = preload("res://Scenes/Enemies/Mast/mast_cell.tscn").instantiate()
	#add_child(new_mob)
	#add_child(new_mob2)
	add_child(new_mob3)
	#new_mob.global_position = Vector2.ZERO
	#new_mob2.global_position = Vector2.ZERO
	new_mob3.global_position = Vector2.ZERO

func _ready() -> void:
	music.play()

func _physics_process(_delta: float) -> void:
	if Input.is_action_just_pressed("Debug"):
		spawn_3()
		
# 1 - Enemy Layer
# 2 - Projectile Layer
# 8 - Ally Layer
