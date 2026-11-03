extends Node2D

@onready var stats = %Stats
@onready var shooting_point = %ShootingPoint

func M1():
	const MOUSE1                   = preload("res://Scenes/Projectiles/Player/M1/M1Projectile.tscn")  # File location of M1 scene
	var new_bullet                 = MOUSE1.instantiate()                                             # Start new instance
	
	new_bullet                     .set("Player", self)                                               # set owner as player
	get_tree()                     .current_scene.add_child(new_bullet)                               # make the new bullet a child of the player
	#M1SFX.pitch_scale             = randf_range(0.95, 1.05)
	#M1SFX                         .play()
	var M1_offset                  = Vector2(40, 0).rotated(shooting_point.global_rotation)  # shooting point slightly outside player
	new_bullet.global_position     = shooting_point.global_position + M1_offset              # Spawn bullet at shooting point
	new_bullet.global_rotation     = shooting_point.global_rotation                          # set rotation to rotation of setting point
	stats.can_attack               = false 
	stats.attack_cooldown_timer.start()                                                               # M1 cooldown

func AutonM1():
	if stats.can_attack: 
		const MOUSE1               = preload("res://Scenes/Projectiles/Player/M1/M1Projectile.tscn") 
		var new_bullet             = MOUSE1.instantiate() 
		new_bullet                 .set("Player", self) 
		new_bullet.speed          *= 1.65
		get_tree()                 .current_scene.add_child(new_bullet) 
		#M1SFX.pitch_scale         = randf_range(0.95, 1.05)
		#M1SFX                     .play()
		var M1_offset              = Vector2(40, 0).rotated(shooting_point.global_rotation) 
		new_bullet.global_position = shooting_point.global_position + M1_offset 
		new_bullet.global_rotation = shooting_point.global_rotation 
		stats.can_attack           = false 
		stats.attack_cooldown_timer.start()     
