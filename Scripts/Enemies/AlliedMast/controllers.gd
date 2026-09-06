class_name AllyController
extends Node2D

@onready var player = get_node("/root/Game/Player")
@onready var target_timer = $TargetTimer
@onready var shootingPoint = %ShootingPoint

var target: Node2D = null:
	set(new_target):
		# disconnect from the old target, if it's still valid
		if is_instance_valid(target) and target.tree_exiting.is_connected(_on_target_freed):
			target.tree_exiting.disconnect(_on_target_freed)

		target = new_target

		# connect to the new target so we're notified if it's freed
		if is_instance_valid(target):
			target.tree_exiting.connect(_on_target_freed)

var distance_to_target: float
var direction = Vector2.ZERO

func get_nearest_ally() -> Node2D:
	var allies = get_tree().get_nodes_in_group("Enemy")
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

func _ready() -> void:
	target = get_nearest_ally()
	target_timer.start()

func _physics_process(delta: float) -> void:
	if is_instance_valid(target):
		distance_to_target = global_position.distance_to(target.global_position)
		shootingPoint.rotation = get_angle_to(target.global_position)
	else:
		target = player  # clean up dangling ref just in case

func _on_target_timer_timeout() -> void:
	target = get_nearest_ally()

func _on_target_freed() -> void:
	target = player
