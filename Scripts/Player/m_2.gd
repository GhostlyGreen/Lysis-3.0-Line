extends Node2D

@onready var stats = %Stats

#TODO I don't think cooldowns work; set that up in stats
# Also some of the M2 and autonM2 code seems jumbled, fix that at some point

func M2():
	const MOUSE2                   = preload                            ("res://Scenes/Projectiles/Player/M2/M2Projectile.tscn")
	var new_bullet                 = MOUSE2                             .instantiate()
	new_bullet                     .set                                 ("Player", self)
	get_tree()                     .current_scene                       .add_child(new_bullet)
	#M2SFX.pitch_scale             = randf_range                        (0.95, 1.05)
	#M2SFX                         .play()
	new_bullet.global_position     = $Hitboxes/ShootingPoint            .global_position
	new_bullet.global_rotation     = $Hitboxes/ShootingPoint            .global_rotation
	stats.can_attack               = false
	#m2Out                         .emit()
	#stats                         .M2_Cooldown                         .start(autonM2_CD * randf_range(0.9, 1.1))
	await get_tree()               .create_timer                         (stats.attack_cooldown * randf_range(0.9, 1.1)).timeout
	stats.can_attack               = true
	stats                          .spend_M2_charges(1)


func AutonM2():
	if stats.can_attack and stats.M2_Charges > 0:
		$Hitboxes/ShootingPoint    .look_at                             (GameManager.mark_target.global_position)
		const MOUSE2               = preload                            ("res://Scenes/Projectiles/Player/M2/M2Projectile.tscn")
		var new_bullet             = MOUSE2                             .instantiate()
		new_bullet                 .set                                 ("Player", self)
		new_bullet                 .speed                              *= 1.25
		get_tree()                 .current_scene                       .add_child(new_bullet)
		#M2SFX.pitch_scale         = randf_range                        (0.95, 1.05)
		#M2SFX                     .play()
		new_bullet.global_position = $Hitboxes/ShootingPoint            .global_position
		new_bullet.global_rotation = $Hitboxes/ShootingPoint            .global_rotation
		stats.can_attack           = false
		await get_tree()           .create_timer(stats.attack_cooldown) .timeout
		stats.can_attack           = true
		stats                     .spend_M2_charges(1)
		#M2_Cooldown              .start() 
