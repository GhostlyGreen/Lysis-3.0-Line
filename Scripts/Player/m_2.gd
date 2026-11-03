extends Node2D

@onready var stats = %Stats
@onready var control = %Controllers
@onready var shooting_point = %ShootingPoint

#TODO I don't think cooldowns work; set that up in stats
# Also some of the M2 and autonM2 code seems jumbled, fix that at some point

func M2():
	const MOUSE2                   = preload                            ("res://Scenes/Projectiles/Player/M2/M2Projectile.tscn")
	var new_bullet                 = MOUSE2                             .instantiate()
	new_bullet                     .set                                 ("Player", self)
	get_tree()                     .current_scene                       .add_child(new_bullet)
	#M2SFX.pitch_scale             = randf_range                        (0.95, 1.05)
	#M2SFX                         .play()
	new_bullet.global_position     = shooting_point            .global_position
	new_bullet.global_rotation     = shooting_point            .global_rotation
	stats.can_attack               = false
	control.m2Out                  .emit()
	stats.attack_cooldown_timer    .start()
	stats                          .spend_M2_charges(1)


func AutonM2():
	if stats.can_attack and stats.M2_Charges > 0:
		shooting_point    .look_at                             (GameManager.mark_target.global_position)
		const MOUSE2               = preload                            ("res://Scenes/Projectiles/Player/M2/M2Projectile.tscn")
		var new_bullet             = MOUSE2                             .instantiate()
		new_bullet                 .set                                 ("Player", self)
		new_bullet                 .speed                              *= 1.25
		get_tree()                 .current_scene                       .add_child(new_bullet)
		#M2SFX.pitch_scale         = randf_range                        (0.95, 1.05)
		#M2SFX                     .play()
		new_bullet.global_position = shooting_point            .global_position
		new_bullet.global_rotation = shooting_point            .global_rotation
		stats.can_attack           = false
		control.m2Out              .emit()
		stats.attack_cooldown_timer    .start()
		stats                     .spend_M2_charges(1)
