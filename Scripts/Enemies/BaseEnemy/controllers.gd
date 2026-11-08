class_name Controller
extends Node2D

@onready var player = get_node("/root/Game/Player")
@onready var target_timer = $TargetTimer
@onready var shootingPoint = %ShootingPoint

var target = null
var distance_to_target: float 
var direction = Vector2.ZERO


func get_nearest_ally():
	var allies = get_tree().get_nodes_in_group("Ally")
	var nearest = null
	var nearest_dist = INF
	
	for a in allies:
		if not is_instance_valid(a):
			continue
		
		var d = global_position.distance_to(a.global_position)
		
		if d < nearest_dist:
			nearest_dist = d
			nearest = a
	
	return nearest


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	target = get_nearest_ally()
	target_timer.start()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(_delta: float) -> void:
	if target != null:
		distance_to_target = global_position.distance_to(target.global_position)
		shootingPoint.rotation = get_angle_to(target.global_position)

func _on_target_timer_timeout() -> void:
	target = get_nearest_ally()
