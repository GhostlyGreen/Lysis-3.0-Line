extends Node2D

@onready var stats = %Stats
@onready var control = %Controllers
@onready var shooting_point = %ShootingPoint

func R():
	const r                      = preload                               ("res://Scenes/Projectiles/Player/R/r_projectile.tscn")
	var new_bullet               = r                                     .instantiate()
	new_bullet                  .set                                     ("Player", self)
	get_tree()                  .current_scene                           .add_child(new_bullet)
	#RSFX.pitch_scale            = randf_range                           (0.95, 1.05)
	#RSFX                        .play()
	new_bullet.global_position   = shooting_point              .global_position
	new_bullet.global_rotation   = shooting_point              .global_rotation
	stats.can_attack             = false
	control.rOut                 .emit()
	stats.attack_cooldown_timer  .start()
	stats.spend_R_charges(1)
