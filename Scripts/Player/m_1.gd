extends Node2D

@onready var stats = %Stats

func M1():
	const MOUSE1                   = preload("res://Scenes/Projectiles/Player/M1/M1Projectile.tscn")  # File location of M1 scene
	var new_bullet                 = MOUSE1.instantiate()                                             # Start new instance
	
	new_bullet                     .set("Player", self)                                               # set owner as player
	get_tree()                     .current_scene.add_child(new_bullet)                               # make the new bullet a child of the player
	#M1SFX.pitch_scale             = randf_range(0.95, 1.05)
	#M1SFX                         .play()
	var M1_offset                  = Vector2(40, 0).rotated($Hitboxes/ShootingPoint.global_rotation)  # shooting point slightly outside player
	new_bullet.global_position     = $Hitboxes/ShootingPoint.global_position + M1_offset              # Spawn bullet at shooting point
	new_bullet.global_rotation     = $Hitboxes/ShootingPoint.global_rotation                          # set rotation to rotation of setting point
	stats.can_attack               = false 
	await get_tree()               .create_timer(stats.attack_cooldown).timeout                       # M1 cooldown
	stats.can_attack               = true

func AutonM1():
	if stats.can_attack: 
		const MOUSE1               = preload("res://Scenes/Projectiles/Player/M1/M1Projectile.tscn") 
		var new_bullet             = MOUSE1.instantiate() 
		new_bullet                 .set("Player", self) 
		new_bullet.speed          *= 1.65
		get_tree()                 .current_scene.add_child(new_bullet) 
		#M1SFX.pitch_scale         = randf_range(0.95, 1.05)
		#M1SFX                     .play()
		var M1_offset              = Vector2(40, 0).rotated($Hitboxes/ShootingPoint.global_rotation) 
		new_bullet.global_position = $Hitboxes/ShootingPoint.global_position + M1_offset 
		new_bullet.global_rotation = $Hitboxes/ShootingPoint.global_rotation 
		stats.can_attack           = false 
		await get_tree()           .create_timer(stats.attack_cooldown * randf_range(0.9, 1.1)).timeout 
		stats                      .can_attack = true
