extends Node2D

@onready var stats   = %Stats
@onready var cam = %Camera2D
@onready var control = %Controllers
@onready var movement = %MovementRotation
@onready var hitbox = $"../../Hitboxes/Hitbox/Colision"

func Mitosis():

	var new_mob = preload("res://Scenes/Player.tscn").instantiate()
	var cam: Camera2D = stats.get_parent().Camera

	stats.decay = true
	get_tree().current_scene.add_child(new_mob)

	new_mob.global_position = global_position

	control.control_mode = control.ControlMode.FOLLOW

	# Transfer camera
	new_mob.get_node("Visuals/Camera2D").queue_free()

	cam.reparent(new_mob)
	cam.make_current()

	new_mob.Camera = cam
	new_mob.movement.Camera = cam

	new_mob.stats.take_damage_no_Iframes(stats.max_health/2)
	stats.take_damage_no_Iframes(stats.max_health/2)

	new_mob.movement.start_dash()
	new_mob.stats.spend_M_charges(1)
	stats.clone = true

	control.follow_target = new_mob
	new_mob.hitbox.disabled = true

	stats.speed *= 1.35
	stats.attack_cooldown *= 0.9
	stats.miotic_decay()
