extends Node2D

@onready var stats = %Stats

func R():
	const r                      = preload                               ("res://Scenes/Projectiles/Player/R/r_projectile.tscn")
	var new_bullet               = r                                     .instantiate()
	new_bullet                  .set                                     ("Player", self)
	get_tree()                  .current_scene                           .add_child(new_bullet)
	#RSFX.pitch_scale            = randf_range                           (0.95, 1.05)
	#RSFX                        .play()
	new_bullet.global_position   = $Hitboxes/ShootingPoint              .global_position
	new_bullet.global_rotation   = $Hitboxes/ShootingPoint              .global_rotation
	stats.can_attack             = false
	#rOut                        .emit()
	await get_tree()             .create_timer(stats.attack_cooldown)   .timeout
	stats.can_attack             = true
